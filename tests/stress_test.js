// Stress test Grafana k6 - Reservasi Ruang Rapat & Studio
//
// Dijalankan lewat kontainer grafana/k6 di jaringan app-net (lihat scripts/benchmark.sh):
//   docker run --rm --network app-net -v "$PWD/tests:/scripts" -e REPLICAS=2 \
//     grafana/k6:1.0.0 run /scripts/stress_test.js
//
// Skenario per iterasi (meniru pengguna nyata, mayoritas hanya melihat jadwal):
//   GET /rooms -> GET /reservations
//   + dengan peluang WRITE_RATIO (default 10%): POST /reservations -> DELETE reservasi tersebut
// DELETE menjaga ukuran database tetap stabil sehingga hasil 1 vs N replika adil.
// Rasio tulis dibatasi karena SQLite hanya mengizinkan satu penulis dalam satu waktu.
import http from 'k6/http';
import { check, sleep } from 'k6';
import { Counter } from 'k6/metrics';
import { textSummary } from 'https://jslib.k6.io/k6-summary/0.1.0/index.js';

const BASE_URL = __ENV.BASE_URL || 'http://nginx/api';
const REPLICAS = __ENV.REPLICAS || 'x';
const PEAK_VU = parseInt(__ENV.PEAK_VU || '60', 10);
const WRITE_RATIO = parseFloat(__ENV.WRITE_RATIO || '0.1');

const conflicts = new Counter('reservation_conflicts');

// 409 (jadwal bentrok) adalah perilaku yang benar, bukan error
http.setResponseCallback(http.expectedStatuses(200, 201, 409));

export const options = {
  scenarios: {
    ramp_up: {
      executor: 'ramping-vus',
      startVUs: 0,
      stages: [
        { duration: '20s', target: Math.round(PEAK_VU / 2) }, // ramp-up tahap 1
        { duration: '20s', target: PEAK_VU },                 // ramp-up tahap 2
        { duration: '30s', target: PEAK_VU },                 // beban puncak
        { duration: '10s', target: 0 },                       // ramp-down
      ],
      gracefulRampDown: '5s',
    },
  },
  thresholds: {
    http_req_duration: ['p(95)<300'], // target p(95) < 300ms
    http_req_failed: ['rate<0.01'],   // error rate < 1%
  },
  summaryTrendStats: ['avg', 'min', 'med', 'max', 'p(90)', 'p(95)'],
};

const pad = (n) => String(n).padStart(2, '0');

export default function () {
  const rooms = http.get(`${BASE_URL}/rooms`, { tags: { name: 'GET /rooms' } });
  check(rooms, { 'GET /rooms 200': (r) => r.status === 200 });

  const list = http.get(`${BASE_URL}/reservations`, { tags: { name: 'GET /reservations' } });
  check(list, { 'GET /reservations 200': (r) => r.status === 200 });

  if (Math.random() >= WRITE_RATIO) {
    sleep(0.1);
    return;
  }

  // Jadwal acak di tahun 2099 agar tidak mengganggu data demo
  const month = 1 + Math.floor(Math.random() * 12);
  const day = 1 + Math.floor(Math.random() * 28);
  const hour = 7 + Math.floor(Math.random() * 12);
  const payload = JSON.stringify({
    room_id: 1 + Math.floor(Math.random() * 4),
    booker_name: `k6-vu-${__VU}`,
    date: `2099-${pad(month)}-${pad(day)}`,
    start_time: `${pad(hour)}:00`,
    end_time: `${pad(hour + 1)}:00`,
    purpose: 'stress test k6',
  });
  const created = http.post(`${BASE_URL}/reservations`, payload, {
    headers: { 'Content-Type': 'application/json' },
    tags: { name: 'POST /reservations' },
  });
  check(created, { 'POST 201/409': (r) => r.status === 201 || r.status === 409 });

  if (created.status === 201) {
    let id = null;
    try {
      const body = created.json();
      id = body.data ? body.data.id : body.id;
    } catch (e) { /* respons bukan JSON */ }
    if (id !== null && id !== undefined) {
      const del = http.del(`${BASE_URL}/reservations/${id}`, null, {
        tags: { name: 'DELETE /reservations/{id}' },
      });
      check(del, { 'DELETE 200': (r) => r.status === 200 });
    }
  } else if (created.status === 409) {
    conflicts.add(1);
  }

  sleep(0.1);
}

export function handleSummary(data) {
  return {
    stdout: textSummary(data, { indent: ' ', enableColors: true }),
    [`/results/k6_${REPLICAS}_replika.json`]: JSON.stringify(data, null, 2),
  };
}

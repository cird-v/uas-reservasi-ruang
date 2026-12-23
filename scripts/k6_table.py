"""Bangun tabel perbandingan k6 (1 vs N replika) dari results/k6_<N>_replika.json."""
import glob
import json
import os
import re
import sys

sys.stdout.reconfigure(encoding="utf-8")

results_dir = sys.argv[1] if len(sys.argv) > 1 else "results"
rows = []
for path in glob.glob(os.path.join(results_dir, "k6_*_replika.json")):
    match = re.search(r"k6_(\d+)_replika\.json$", path)
    if not match:
        continue
    with open(path, encoding="utf-8") as f:
        metrics = json.load(f)["metrics"]
    dur = metrics["http_req_duration"]["values"]
    reqs = metrics["http_reqs"]["values"]
    failed = metrics["http_req_failed"]["values"]["rate"]
    vus = metrics.get("vus_max", {}).get("values", {}).get("max", "-")
    rows.append({
        "n": int(match.group(1)),
        "reqs": int(reqs["count"]),
        "rps": reqs["rate"],
        "avg": dur["avg"],
        "med": dur["med"],
        "p95": dur["p(95)"],
        "err": failed * 100,
        "vus": vus,
    })

if not rows:
    sys.exit(f"Tidak ada hasil k6 di {results_dir}/")

rows.sort(key=lambda r: r["n"])
base = rows[0]
lines = [
    "| Replika | Peak VU | Total Request | Throughput (RPS) | Avg (ms) | Median (ms) | p(95) (ms) | Error Rate | p(95) < 300ms | Error < 1% |",
    "|---:|---:|---:|---:|---:|---:|---:|---:|:---:|:---:|",
]
for r in rows:
    lines.append(
        f"| {r['n']} | {r['vus']} | {r['reqs']:,} | {r['rps']:.1f} | {r['avg']:.1f} | {r['med']:.1f} | "
        f"{r['p95']:.1f} | {r['err']:.2f}% | {'✅' if r['p95'] < 300 else '❌'} | {'✅' if r['err'] < 1 else '❌'} |"
    )
lines.append("")
for r in rows[1:]:
    lines.append(
        f"- {r['n']} replika vs {base['n']} replika: throughput "
        f"{(r['rps'] / base['rps'] - 1) * 100:+.1f}%, p(95) {(r['p95'] / base['p95'] - 1) * 100:+.1f}%"
    )

table = "\n".join(lines)
print(table)
with open(os.path.join(results_dir, "benchmark.md"), "w", encoding="utf-8") as f:
    f.write(table + "\n")

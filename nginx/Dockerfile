# Image Nginx = Load Balancer + Frontend statis.
# Frontend di-COPY ke dalam image (bukan bind mount) supaya deploy dari Jenkins
# tidak bergantung pada path folder di host.
FROM nginx:1.28-alpine

RUN rm -f /etc/nginx/conf.d/default.conf
COPY nginx/nginx.conf /etc/nginx/nginx.conf
COPY frontend/ /usr/share/nginx/html/

EXPOSE 80

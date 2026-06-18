FROM nginx:alpine AS builder
RUN printf '<!DOCTYPE html>\n<html><body><h1>DevSecOps Platform</h1></body></html>\n' \
    > /usr/share/nginx/html/index.html

FROM nginxinc/nginx-unprivileged:alpine

USER root
RUN apk update && apk upgrade --no-cache \
    && printf 'server {\n    listen 8080;\n    server_name localhost;\n    location / {\n        root /usr/share/nginx/html;\n        index index.html;\n    }\n    location /healthz {\n        return 200 "ok";\n        add_header Content-Type text/plain;\n    }\n}\n' \
       > /etc/nginx/conf.d/default.conf

COPY --from=builder /usr/share/nginx/html/index.html /usr/share/nginx/html/index.html

USER nginx
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]

# Serve o site com o nginx, na porta 8080.
FROM nginxinc/nginx-unprivileged:1.29-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
WORKDIR /usr/share/nginx/html
COPY *.html favicon.svg ./
COPY css ./css
COPY js ./js
EXPOSE 8080

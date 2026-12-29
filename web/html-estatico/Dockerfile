# Copia as bibliotecas com o Node.js e serve o site com o nginx, na porta 8080.
FROM node:26-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY copy-assets.js ./
RUN node copy-assets.js

FROM nginxinc/nginx-unprivileged:1.29-alpine
WORKDIR /usr/share/nginx/html
COPY *.html ./
COPY css ./css
COPY js ./js
COPY --from=build /app/src ./src
EXPOSE 8080

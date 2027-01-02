# Gera o site com o Astro e serve o resultado com o nginx, na porta 8080.
# Com domínio próprio (base '/'), tire o /REPO daqui e do nginx.conf.

FROM node:26-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM nginxinc/nginx-unprivileged:1.29-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html/REPO
EXPOSE 8080

# Serve o site com PHP e Apache. O banco sobe junto pelo compose.yaml:
#   docker compose up --build
FROM php:8.4-apache
RUN docker-php-ext-install pdo_mysql
COPY . .

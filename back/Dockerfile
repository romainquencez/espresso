FROM php:8.3-fpm-alpine

WORKDIR /var/www

# installation de Composer
# https://getcomposer.org/doc/00-intro.md#docker-image
COPY --from=composer/composer:latest-bin /composer /usr/bin/composer

COPY . .

# installation des dépendances et Composer
RUN apk update && \
    apk add --no-cache libpq-dev && \
    docker-php-ext-install pdo pgsql pdo_pgsql && \
    composer install

ENV PATH="${PATH}:/var/www/vendor/bin"

EXPOSE 8000

# commande du serveur dev
CMD ["php", "-S", "0.0.0.0:8000", "-t", "public"]

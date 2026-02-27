FROM php:8.3-alpine

WORKDIR /var/www

# installation de Composer
# https://getcomposer.org/doc/00-intro.md#docker-image
COPY --from=composer/composer:latest-bin /composer /usr/bin/composer

COPY . .

# installation des dépendances de Composer
RUN composer install

ENV PATH="${PATH}:/var/www/vendor/bin"

EXPOSE 8000

# commande du serveur dev
CMD ["php", "-S", "0.0.0.0:8000", "-t", "public"]

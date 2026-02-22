FROM php:8

WORKDIR /var/www

# installation de Composer
# https://getcomposer.org/doc/00-intro.md#docker-image
COPY --from=composer/composer:latest-bin /composer /usr/bin/composer

COPY . .

# mises à jour apt et installation des dépendances de Composer
RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get install zip unzip -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*  && \
    composer install

ENV PATH="${PATH}:/var/www/vendor/bin"

# commande du serveur dev
CMD ["php", "-S", "0.0.0.0:8080", "-t", "public"]

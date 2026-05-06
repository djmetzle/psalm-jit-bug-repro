ARG PHP_VERSION=8.4.20
FROM php:${PHP_VERSION}-cli

RUN apt-get update && apt-get install -y --no-install-recommends git unzip \
    && rm -rf /var/lib/apt/lists/*

RUN docker-php-ext-install opcache

COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

WORKDIR /repro
COPY composer.json psalm.xml repro.php ./

RUN composer install --no-interaction --no-progress --prefer-dist

CMD ["./vendor/bin/psalm", "--no-cache", "--no-progress", "repro.php"]

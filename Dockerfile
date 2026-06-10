FROM composer:2 AS vendor

WORKDIR /var/www/html
COPY . .
ENV COMPOSER_ALLOW_SUPERUSER=1
RUN composer install \
    --no-dev \
    --no-interaction \
    --prefer-dist \
    --optimize-autoloader

FROM php:8.2-fpm-bookworm AS app

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash \
        curl \
        default-mysql-client \
        libcurl4-openssl-dev \
        libonig-dev \
        libzip-dev \
        netcat-openbsd \
        unzip \
        zip \
    && docker-php-ext-install -j"$(nproc)" \
        bcmath \
        curl \
        mbstring \
        opcache \
        pcntl \
        pdo_mysql \
        zip \
    && pecl install redis \
    && docker-php-ext-enable redis \
    && rm -rf /tmp/pear /var/lib/apt/lists/*

WORKDIR /var/www/html
COPY --from=vendor /var/www/html /var/www/html
COPY docker/php/php.ini /usr/local/etc/php/conf.d/zz-v2board.ini
COPY docker/entrypoint.sh /usr/local/bin/v2board-entrypoint

RUN chmod +x /usr/local/bin/v2board-entrypoint \
    && mkdir -p \
        /runtime \
        /var/www/html/storage/app/public \
        /var/www/html/storage/framework/cache/data \
        /var/www/html/storage/framework/sessions \
        /var/www/html/storage/framework/views \
        /var/www/html/storage/logs/queue \
        /var/www/html/bootstrap/cache \
    && chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache /runtime

ENTRYPOINT ["/usr/local/bin/v2board-entrypoint"]
CMD ["php-fpm", "-F"]

FROM nginx:1.27-alpine AS nginx

WORKDIR /var/www/html
COPY public /var/www/html/public
COPY docker/nginx/default.conf /etc/nginx/conf.d/default.conf

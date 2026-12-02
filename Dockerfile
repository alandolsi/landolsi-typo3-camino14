# camino14 – TYPO3 14 für Coolify (Vorlage: typo3-starter)
FROM php:8.5-apache-trixie

RUN apt-get update && apt-get install -y --no-install-recommends \
        imagemagick ghostscript \
        libzip-dev libxml2-dev libicu-dev libfreetype6-dev libjpeg62-turbo-dev libpng-dev libwebp-dev \
        git unzip mariadb-client locales \
    && rm -rf /var/lib/apt/lists/*

RUN sed -i '/de_DE.UTF-8/s/^# //g' /etc/locale.gen && locale-gen
ENV LANG=de_DE.UTF-8 LC_ALL=de_DE.UTF-8

RUN docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j"$(nproc)" gd zip intl mysqli pdo_mysql soap exif \
    && (php -m | grep -qi opcache || docker-php-ext-install opcache)

ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf \
    && sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf \
    && a2enmod rewrite headers expires deflate remoteip
COPY docker/apache-typo3.conf /etc/apache2/conf-available/typo3.conf
RUN a2enconf typo3

RUN mv "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"
COPY docker/php-typo3.ini $PHP_INI_DIR/conf.d/typo3.ini

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html
COPY --chown=www-data:www-data . .
# Als www-data bauen: so gehört alles gleich dem richtigen Benutzer und es
# braucht kein "chown -R" über den ganzen Baum (das hat den Build um Minuten verlängert).
USER www-data
RUN COMPOSER_HOME=/tmp/composer composer install --no-dev --optimize-autoloader --no-interaction --no-progress \
    && rm -rf /tmp/composer \
    && mkdir -p var/cache var/lock var/log var/session var/labels public/typo3temp public/fileadmin
USER root

# Docker-spezifische Overrides (DB aus Env, Reverse Proxy, Bildverarbeitung)
COPY --chown=www-data:www-data docker/additional.php config/system/additional.php

COPY docker/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENV IS_DOCKER_ENV=true
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=5s --start-period=40s --retries=3 \
    CMD curl -fsS -o /dev/null -H "Host: ${HEALTHCHECK_HOST:-localhost}" -H "X-Forwarded-Proto: https" http://127.0.0.1/ || exit 1
ENTRYPOINT ["entrypoint.sh"]

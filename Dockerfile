# md2epub (Obsidian2Kindle)
# Updated 2026-12-18: PHP 8.4 Apache, only the extensions that are needed.
# Build from the repository root: docker build -t simeonstanek/md2epub .
FROM composer:2 AS vendor
WORKDIR /app
RUN composer require phpmailer/phpmailer --no-interaction --no-progress --ignore-platform-reqs

FROM php:8.4-apache
RUN apt-get update \
 && apt-get install -y --no-install-recommends libpng-dev libjpeg62-turbo-dev libfreetype6-dev libzip-dev \
 && docker-php-ext-configure gd --with-freetype --with-jpeg \
 && docker-php-ext-install -j"$(nproc)" gd zip opcache \
 && a2enmod rewrite \
 && rm -rf /var/lib/apt/lists/*
RUN { \
      echo "memory_limit = 1024M"; \
      echo "max_execution_time = 30"; \
      echo "upload_max_filesize = 512M"; \
      echo "post_max_size = 512M"; \
      echo "expose_php = Off"; \
    } > /usr/local/etc/php/conf.d/md2epub.ini
COPY . /var/www/html/
COPY --from=vendor /app/vendor /var/www/html/vendor
RUN rm -rf /var/www/html/.git /var/www/html/.DS_Store /var/www/html/Dockerfile /var/www/html/.dockerignore \
 && mkdir -p /var/www/html/epubs /var/www/html/temp_folder /var/www/html/uploads \
 && chown -R www-data:www-data /var/www/html \
 && find /var/www/html -type d -exec chmod 755 {} + \
 && find /var/www/html -type f -exec chmod 644 {} + \
 && chmod 775 /var/www/html/epubs /var/www/html/temp_folder /var/www/html/uploads

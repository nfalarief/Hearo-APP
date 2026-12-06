# syntax=docker/dockerfile:1

# ============================================================
# Hearo Backend (Laravel 12) - image production
# ============================================================
FROM php:8.2-fpm

# Ekstensi yang dibutuhkan Laravel + Termwind (dom) + MySQL + performa (opcache)
# - ForceIPv4 + retry: server yang DNS/IPv6-nya bermasalah sering gagal di apt.
# - Jika masih gagal, lihat error lengkap dengan:
#     docker compose build --no-cache --progress=plain app
RUN set -eux; \
    for attempt in 1 2 3; do \
        apt-get update -o Acquire::ForceIPv4=true && break; \
        echo "apt-get update gagal (percobaan ${attempt}), ulangi..."; \
        sleep 5; \
    done; \
    apt-get install -y --no-install-recommends -o Acquire::ForceIPv4=true \
        git unzip libzip-dev libonig-dev libxml2-dev; \
    docker-php-ext-install -j"$(nproc)" pdo_mysql mbstring dom bcmath zip opcache; \
    rm -rf /var/lib/apt/lists/*

# Konfigurasi PHP produksi:
# - clear_env=no  -> variabel dari env_file/.env Docker terbaca oleh PHP-FPM
# - batas upload 12M (aplikasi saat ini membatasi materi 2 MB; ceiling ini
#   sengaja lebih longgar agar mudah dinaikkan nanti)
# - opcache aktif
RUN printf '[www]\nclear_env = no\n' > /usr/local/etc/php-fpm.d/zz-hearo-env.conf \
    && printf 'upload_max_filesize = 12M\npost_max_size = 12M\nmemory_limit = 256M\n' \
        > /usr/local/etc/php/conf.d/zz-hearo-upload.ini \
    && printf 'opcache.enable = 1\nopcache.memory_consumption = 128\nopcache.max_accelerated_files = 10000\nopcache.validate_timestamps = 1\n' \
        > /usr/local/etc/php/conf.d/zz-hearo-opcache.ini

# Ambil binary composer dari image resmi
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

# 1) Install dependency dulu (layer cache)
COPY composer.json composer.lock ./
RUN composer install \
        --no-dev --no-interaction --prefer-dist \
        --optimize-autoloader --no-scripts

# 2) Copy kode aplikasi (.env, storage, vendor dikecualikan via .dockerignore)
COPY . .

# 3) Siapkan folder wajib + permission
RUN mkdir -p \
        storage/app/public \
        storage/app/private/materi \
        storage/framework/cache/data \
        storage/framework/sessions \
        storage/framework/views \
        storage/logs \
        bootstrap/cache \
    && chown -R www-data:www-data storage bootstrap/cache

COPY docker-entrypoint.sh /usr/local/bin/hearo-entrypoint
RUN chmod +x /usr/local/bin/hearo-entrypoint

EXPOSE 9000
ENTRYPOINT ["hearo-entrypoint"]

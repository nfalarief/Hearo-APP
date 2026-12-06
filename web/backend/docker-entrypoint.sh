#!/bin/sh
set -e

cd /var/www/html

# Pastikan struktur storage ada (volume bisa kosong saat pertama kali)
mkdir -p \
    storage/app/public \
    storage/app/private/materi \
    storage/framework/cache/data \
    storage/framework/sessions \
    storage/framework/views \
    storage/logs \
    bootstrap/cache

chown -R www-data:www-data storage bootstrap/cache
chmod -R ug+rwX storage bootstrap/cache

# Jalankan migrasi (idempoten: hanya migrasi yang belum jalan)
if [ "${RUN_MIGRATIONS:-true}" = "true" ]; then
    echo "[entrypoint] Menjalankan migrasi..."
    php artisan migrate --force || echo "[entrypoint] Migrasi gagal/dilewati (cek storage/logs/laravel.log)."
fi

# Bersihkan cache agar perubahan kode/.env terbaca
php artisan config:clear || true
php artisan route:clear  || true
php artisan view:clear   || true

# File yang dibuat saat perintah di atas (berjalan sebagai root) -> milik www-data
chown -R www-data:www-data storage bootstrap/cache

echo "[entrypoint] Mulai php-fpm..."
exec php-fpm

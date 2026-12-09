# API web Hearo AI

API Laravel dengan Sanctum dan MySQL untuk akun murid, guru, dan orang tua, serta data kelas, kamus, materi, dan kuis.

- [routes/api.php](routes/api.php) mendefinisikan rute API.
- [database/migrations](database/migrations/) dan [database/seeders](database/seeders/) memuat skema dan data awal.
- [Dockerfile](Dockerfile) menyiapkan PHP-FPM untuk deployment.

Ikuti [panduan setup web](../../SETUP_GUIDE.md#1-mysql-dan-api-laravel) untuk menjalankan API lokal. Dari root repositori, jalankan `cd web/backend` sebelum menjalankan perintah Composer atau Artisan.

## Gmail untuk reset kata sandi

Atur `MAIL_MAILER=smtp`, `MAIL_HOST=smtp.gmail.com`, dan `MAIL_PORT=587` di `web/backend/.env`. Isi alamat Gmail untuk `MAIL_USERNAME` dan `MAIL_FROM_ADDRESS`. Gunakan Google App Password untuk `MAIL_PASSWORD`.

Setelah mengubah konfigurasi, jalankan `php artisan config:clear` dari `web/backend`. Pengiriman OTP reset kata sandi memerlukan akun SMTP yang berfungsi.

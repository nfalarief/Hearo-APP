# Hearo AI

<p align="center">
  <strong>Platform pembelajaran bahasa isyarat SIBI &amp; BISINDO untuk siswa Tuli dan Hard-of-Hearing.</strong>
</p>

<p align="center">
  <sub>✦ Watermark Tim <strong>DEMIKIAN</strong> ✦</sub>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/React-19-61DAFB?logo=react&logoColor=white" alt="React" />
  <img src="https://img.shields.io/badge/Vite-6-646CFF?logo=vite&logoColor=white" alt="Vite" />
  <img src="https://img.shields.io/badge/Tailwind_CSS-3-06B6D4?logo=tailwindcss&logoColor=white" alt="Tailwind CSS" />
  <img src="https://img.shields.io/badge/Laravel-12-FF2D20?logo=laravel&logoColor=white" alt="Laravel" />
  <img src="https://img.shields.io/badge/MySQL-8-4479A1?logo=mysql&logoColor=white" alt="MySQL" />
</p>

---

## Tentang Hearo

**Hearo AI** adalah aplikasi web pembelajaran bahasa isyarat yang membantu
siswa Tuli dan Hard-of-Hearing belajar **SIBI** dan **BISINDO**, memahami
struktur kalimat **SPOK**, serta memantau perkembangan belajar secara
terintegrasi antara **murid, guru, dan orang tua**.

Aplikasi ini menggabungkan kamus isyarat visual, materi pembelajaran, kuis,
latihan perbaikan kalimat, dan dashboard pemantauan dalam satu platform.

---

## Fitur Utama

### Untuk Murid
- Registrasi dan login akun murid.
- Bergabung ke kelas menggunakan kode dari guru.
- Kamus isyarat **SIBI & BISINDO** dengan panduan visual.
- Mengakses materi pembelajaran dan mengerjakan kuis dari guru.
- **Hearo Refine** untuk memperbaiki susunan kalimat isyarat menjadi pola SPOK.
- Melihat riwayat belajar, nilai kuis, persentase penguasaan, dan progres.
- Mengelola profil serta preferensi aksesibilitas.

### Untuk Guru
- Membuat dan mengelola kelas, serta membagikan kode kelas.
- Menambahkan guru lain ke dalam kelas.
- Mengelola materi pembelajaran (PDF, PPT/PPTX, JPG/PNG).
- Membuat dan menghapus kuis evaluasi.
- Memantau hasil kuis siswa, rata-rata nilai per kelas, dan siswa yang perlu pendampingan.
- Menyetujui atau menolak permintaan tautan akun orang tua.
- Menggunakan kamus isyarat dan Hearo Refine.

### Untuk Orang Tua
- Menghubungkan akun anak melalui persetujuan guru.
- Memantau riwayat belajar, nilai kuis, dan persentase penguasaan anak.
- Melihat ringkasan perkembangan anak dalam satu dashboard.
- Mengelola data profil dan password akun.

### Fitur Umum
- Landing page dengan penjelasan fitur dan preview kamus isyarat.
- Autentikasi multi-role: murid, guru, dan orang tua.
- Reset password melalui OTP email.
- Antarmuka responsif untuk desktop dan mobile.
- API terpusat dengan autentikasi token Laravel Sanctum.

---

## Teknologi yang Digunakan

| Bagian | Teknologi |
|---|---|
| Frontend | React 19, Vite 6, Tailwind CSS 3, Iconify, Lucide |
| Backend | Laravel 12, Laravel Sanctum, PHP 8.2+ |
| Database | MySQL 8 |
| Deployment | Docker (PHP-FPM + Caddy), cPanel, atau Nginx |

---

## Struktur Proyek

```text
.
├── frontend/          # React + Vite (antarmuka pengguna)
│   ├── src/
│   │   ├── components/
│   │   ├── pages/
│   │   ├── services/
│   │   └── assets/
│   └── package.json
│
└── backend/           # Laravel 12 (REST API)
    ├── app/
    │   ├── Http/Controllers/Api/
    │   └── Models/
    ├── routes/
    │   └── api.php
    ├── database/
    │   ├── migrations/
    │   └── seeders/
    └── composer.json
```

---

## Menjalankan Secara Lokal

### Prasyarat
- Node.js 20+
- PHP 8.2+
- Composer
- MySQL 8 (atau MariaDB)

Jalankan setiap bagian dari root repo di terminal terpisah.

### 1. Backend Laravel

```bash
cd web/backend

composer install
mkdir -p storage/app/public storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs
test -f .env || cp .env.example .env
php artisan key:generate
```

Sesuaikan konfigurasi database di `backend/.env`:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=hearo_ai_db
DB_USERNAME=root
DB_PASSWORD=
```

Lalu jalankan migrasi dan server:

```bash
php artisan migrate --seed
php artisan storage:link
php artisan serve
```

API berjalan di `http://127.0.0.1:8000/api`.

### 2. Frontend React

```bash
cd web/frontend

npm ci
test -f .env || cp .env.example .env
```

Isi `frontend/.env`:

```env
VITE_API_BASE_URL=http://127.0.0.1:8000/api
```

Jalankan aplikasi:

```bash
npm run dev
```

Frontend berjalan di `http://localhost:5173`.

---

## Build Production

Frontend:

```bash
cd frontend
npm run build
```

Hasil build berada di folder `frontend/dist/` dan dapat disajikan oleh
web server seperti Nginx, Apache, atau Caddy.

Backend:

```bash
cd backend
composer install --no-dev --optimize-autoloader
php artisan migrate --force
php artisan config:cache
```

---

## Deployment

Repositori ini menyertakan `Dockerfile` pada masing-masing folder:

- `backend/Dockerfile` — PHP 8.2-FPM + ekstensi + Composer.
- `frontend/Dockerfile` — build Vite menjadi file statis siap saji.

Aplikasi dapat di-deploy menggunakan:

- **Docker Compose** (MySQL + PHP-FPM + Caddy/Nginx).
- **cPanel** dengan PHP 8.2/8.3 dan MySQL.
- **VPS Ubuntu** dengan Nginx + PHP-FPM + MySQL.

> Pastikan `.env`, `vendor/`, `node_modules/`, `dist/`, dan file database
> tidak ikut di-commit ke repositori publik.

---

## Catatan Pengembangan

- API menggunakan autentikasi Bearer Token dari Laravel Sanctum.
- Frontend memanggil API melalui `VITE_API_BASE_URL`.
- Hak akses dibedakan berdasarkan role: `MURID`, `GURU`, dan `ORANG TUA`.
- Data kelas, materi, kuis, dan riwayat belajar saling terhubung.
- Batas upload materi saat ini **2 MB** dan dapat disesuaikan di frontend
  maupun backend.

---

<div align="center">

### ✦ DEMIKIAN ✦

**Hearo AI — Dibuat oleh Tim DEMIKIAN**

<sub>Watermark Tim DEMIKIAN · © 2026</sub>

</div>

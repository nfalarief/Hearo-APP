# Panduan menjalankan Hearo AI

Pasang Git dan klon repositori. Mulai setiap blok yang diawali `cd` dari root `Hearo-APP` di terminal baru. Contoh memakai shell macOS/Linux. Untuk PowerShell, salin file dengan `Copy-Item .env.example .env` jika `.env` belum ada dan gunakan `curl.exe` untuk pemeriksaan HTTP.

```sh
git clone https://github.com/nfalarief/Hearo-APP.git
cd Hearo-APP
```

Gunakan Node.js 22.12+ pada seri 22.x dan npm untuk Next.js, Prisma, serta Vite. Simpan nilai asli kredensial di file lingkungan lokal. Contoh di bawah harus disesuaikan dengan database dan penyedia layanan milik tim.

Android dan web memakai API serta database masing-masing, sehingga keduanya dapat dijalankan terpisah. Skrip eksperimen di [mobile/ai/python](mobile/ai/python/) memakai data dan model relatif terhadap folder kerja itu sendiri. Skrip tersebut berada di luar alur setup layanan aplikasi.

## Android

Siapkan Flutter SDK dengan Dart yang memenuhi `^3.12.1`, JDK 17, Android SDK dan `adb`. Gunakan `flutter doctor` untuk memeriksa toolchain. Urutannya adalah PostgreSQL, API mobile, layanan BISINDO dan chatbot sesuai fitur yang akan dicoba, lalu Flutter.

### 1. PostgreSQL dan API mobile

Nyalakan PostgreSQL di port `5432`. Buat database lokal kosong bernama `hearo_mobile` dan siapkan pengguna basis data yang dapat membuat tabel di sana. Buat `mobile/backend/.env` sebelum memasang dependensi karena `npm ci` menjalankan generator Prisma.

```dotenv
DATABASE_URL=postgresql://hearo_dev:contoh-password-lokal@127.0.0.1:5432/hearo_mobile
JWT_SECRET=ganti-dengan-secret-acak-untuk-access-token
JWT_REFRESH_SECRET=ganti-dengan-secret-acak-lain-untuk-refresh-token
```

Gunakan dua nilai acak yang berbeda untuk JWT. Jika sudah ada `.env.local`, periksa URL database di file itu karena konfigurasi Prisma membacanya lebih dahulu. Jalankan sinkronisasi skema dan seed hanya pada database pengembangan lokal.

```sh
cd mobile/backend
npm ci
npm run db:push
npm run db:seed
npm run dev
```

Dari terminal lain, jalankan `curl -fsS http://127.0.0.1:3000/api/v1/learn/levels` dan periksa bahwa respons JSON berisi daftar level. Akun demo lokal dari seed adalah `hearo` dengan kata sandi `password123`.

### 2. Layanan pengenalan BISINDO

Gunakan Python 3.10 atau 3.11 dan virtual environment terpisah untuk setiap layanan Python. Di PowerShell, aktifkan masing-masing environment dengan `.\.venv\Scripts\Activate.ps1` setelah membuatnya.

```sh
cd mobile/ai/bisindo-service
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python app.py
```

Jalankan `curl -fsS http://127.0.0.1:5000/api/status` dan periksa bahwa `bisindo_ready` bernilai `true`. Bobot model berada di `models/`. Untuk uji inferensi, gunakan kamera dari Hearo Sign atau buka demo Flask di `http://127.0.0.1:5000/`.

### 3. Layanan AI Assistant

Buat `mobile/ai/MyChatBot/.env` dengan kredensial penyedia model. `OPENAI_BASE_URL` bersifat opsional untuk endpoint yang kompatibel dengan OpenAI. `OPENAI_MODEL` memakai `gpt-4o-mini` secara default.

```dotenv
OPENAI_API_KEY=ganti-dengan-api-key-penyedia
OPENAI_MODEL=gpt-4o-mini
```

```sh
cd mobile/ai/MyChatBot
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

Jalankan `curl -fsS http://127.0.0.1:8000/api/health` untuk memeriksa server. Buka prototipe chat di `http://127.0.0.1:8000/` atau gunakan `/docs` untuk mencoba `POST /api/chat`. Kirim pesan teks untuk memeriksa bahwa penyedia model bisa memberi balasan.

### 4. Aplikasi Flutter

Aktifkan USB debugging di perangkat Android, sambungkan perangkat, lalu setujui permintaan izin debugging. Periksa perangkat dengan `adb devices` dan `flutter devices`. Jika beberapa perangkat terhubung, pilih serial yang sama melalui `adb -s SERIAL` dan `flutter run -d SERIAL`.

```sh
cd mobile/frontend
adb reverse tcp:3000 tcp:3000
adb reverse tcp:5000 tcp:5000
adb reverse tcp:8000 tcp:8000
flutter pub get
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1 --dart-define=AI_BASE_URL=http://127.0.0.1:5000 --dart-define=CHATBOT_BASE_URL=http://127.0.0.1:8000
```

Nilai `--dart-define` mengarahkan aplikasi ke layanan lokal melalui USB. Masuk dengan akun demo lokal dan buka Hearo Learn untuk memeriksa koneksi API. Berikan izin kamera untuk Hearo Sign dan mikrofon untuk pengenalan ucapan di Hearo Voice.

Untuk APK yang akan dipakai tanpa USB, gunakan `flutter build apk --release` dari `mobile/frontend` dengan ketiga `--dart-define` yang mengarah ke layanan HTTPS yang dapat dijangkau perangkat. APK tersedia di `mobile/frontend/build/app/outputs/flutter-apk/app-release.apk`.

## Web

Siapkan PHP 8.2 atau lebih baru dengan ekstensi Laravel dan `pdo_mysql`, Composer, serta MySQL 8. Urutannya adalah MySQL, API Laravel, lalu Vite. Untuk menjalankan web bersama chatbot Android, gunakan port `8001` untuk Laravel dan ubah `VITE_API_BASE_URL` ke `http://127.0.0.1:8001/api` sebelum memulai Vite.

### 1. MySQL dan API Laravel

Nyalakan MySQL di port `3306`. Buat database lokal kosong bernama `hearo_web` dan siapkan pengguna yang berhak menjalankan migrasi. Salin `.env.example` jika `.env` belum ada.

```sh
cd web/backend
test -f .env || cp .env.example .env
mkdir -p storage/app/public storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs
composer install
```

Atur database di `web/backend/.env`. Edit nilai `APP_URL` jika Laravel memakai port `8001`.

```dotenv
APP_URL=http://127.0.0.1:8000
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=hearo_web
DB_USERNAME=hearo_web_dev
DB_PASSWORD=contoh-password-lokal
```

Jalankan `php artisan key:generate` jika `APP_KEY` masih kosong. Jalankan `storage:link` sekali untuk menyajikan file publik. Gunakan `php artisan serve --port=8001` jika port `8000` dipakai chatbot.

```sh
php artisan migrate --seed
php artisan storage:link
php artisan serve
```

Periksa `/up` dengan `curl -fsS http://127.0.0.1:8000/up`. Untuk menguji data dan autentikasi, lanjutkan dari frontend dan buka kamus setelah masuk. Pengiriman OTP reset kata sandi memerlukan transport email yang berfungsi.

### 2. Frontend React

```sh
cd web/frontend
npm ci
test -f .env || cp .env.example .env
```

Atur `web/frontend/.env` agar mengarah ke API Laravel.

```dotenv
VITE_API_BASE_URL=http://127.0.0.1:8000/api
```

```sh
npm run dev
```

Buka alamat yang dicetak Vite, biasanya `http://localhost:5173/`. Dari halaman pengenalan, daftar dan masuk sebagai murid lalu buka kamus untuk memeriksa koneksi Laravel dan isi database. Untuk mencoba materi dan kuis, buat kelas dari akun guru dan gunakan kode kelas di akun murid. Jalankan `npm run build` dari `web/frontend` untuk menghasilkan `web/frontend/dist/`.

Lihat [dokumentasi web](web/README.md) untuk rincian peran dan catatan deployment.

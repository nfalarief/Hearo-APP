# Hearo AI — Panduan Instalasi & Menjalankan Project

Dokumen ini menjelaskan alur lengkap menjalankan seluruh komponen **Hearo AI** dari nol hingga dapat digunakan di perangkat mobile maupun dibagikan ke orang lain.

---

## 1. Ringkasan Layanan & Port

| Layanan | Folder | Teknologi | Port Default |
| :--- | :--- | :--- | :--- |
| Database | — | MySQL (Laragon / XAMPP) | `3306` |
| Backend API | `mobile/backend/` | Next.js + Prisma + JWT | `3000` |
| AI Deteksi Isyarat | `mobile/Artifical Intellegence/bisindo-service/` | Python Flask + YOLOv8 | `5000` |
| AI Chatbot | `mobile/Artifical Intellegence/MyChatBot/` | Python FastAPI + OpenAI | `8000` |
| Aplikasi Mobile | `mobile/frontend/` | Flutter (Android) | — |

---

## 2. Prasyarat

Pastikan perangkat Anda sudah terpasang:
- **Git**
- **Node.js** v18+ (disarankan v20/v22)
- **Python** 3.10 atau 3.11
- **Laragon** atau **XAMPP** (untuk MySQL)
- **Flutter SDK**, **JDK 17**, dan **Android SDK** (`platform-tools` / `adb`)

---

## 3. Alur Menjalankan Secara Lokal

### Langkah 1 — Clone Repository
```powershell
git clone https://github.com/nfalarief/Hearo-APP.git
cd Hearo-APP
```

### Langkah 2 — Siapkan Database MySQL (Laragon / XAMPP)
1. Jalankan modul **MySQL** di Laragon/XAMPP (port `3306`).
2. Buat database baru bernama `hearo_db`:
   ```sql
   CREATE DATABASE IF NOT EXISTS hearo_db;
   ```

### Langkah 3 — Jalankan Backend API (`mobile/backend/`)
```powershell
cd mobile/backend
npm install
```
Buat file `.env` di dalam `mobile/backend/` dengan isi:
```env
DATABASE_URL="mysql://root:@localhost:3306/hearo_db"
JWT_SECRET="hearo_secret_access_token_key_change_in_production_2026"
JWT_REFRESH_SECRET="hearo_secret_refresh_token_key_change_in_production_2026"
PORT=3000
```
*(Sesuaikan user/password MySQL jika Laragon/XAMPP Anda menggunakan password.)*

Lalu sinkronkan schema, isi data awal, dan jalankan server:
```powershell
npm run db:push
npm run db:seed
npm run dev
```
Backend aktif di `http://localhost:3000`.
> **Akun Demo:** Username `hearo` (atau email `hearo@hearo.ai`) · Password `password123`

### Langkah 4 — Jalankan Layanan AI BISINDO (`mobile/Artifical Intellegence/bisindo-service/`)
Buka terminal baru:
```powershell
cd "mobile/Artifical Intellegence/bisindo-service"
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python app.py
```
Layanan AI aktif di `http://127.0.0.1:5000` (cek status di `http://127.0.0.1:5000/api/status`).

### Langkah 5 — Jalankan Layanan AI Chatbot (`mobile/Artifical Intellegence/MyChatBot/`)
Buka terminal baru:
```powershell
cd "mobile/Artifical Intellegence/MyChatBot"
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```
Salin `.env.example` menjadi `.env`, lalu isi `OPENAI_API_KEY` dengan API key yang valid:
```powershell
copy .env.example .env
```
Jalankan server chatbot:
```powershell
uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```
Chatbot aktif di `http://127.0.0.1:8000` (Swagger docs: `http://127.0.0.1:8000/docs`).

### Langkah 6 — Jalankan Aplikasi Mobile Flutter (`mobile/frontend/`)
1. Aktifkan **Developer Options** dan **USB Debugging** di HP Android, lalu sambungkan kabel USB dan tekan **Allow** pada pop-up izin debugging di layar HP.
2. Buka terminal baru dan aktifkan port forwarding USB (`adb reverse`):
   ```powershell
   adb reverse tcp:3000 tcp:3000
   adb reverse tcp:5000 tcp:5000
   adb reverse tcp:8000 tcp:8000
   ```
3. Install dependensi Flutter dan jalankan ke HP:
   ```powershell
   cd mobile\hearo_app
   flutter pub get
   flutter run
   ```
   Atau build & install APK debug:
   ```powershell
   flutter build apk --debug
   adb install -r build\app\outputs\flutter-apk\app-debug.apk
   ```

---

## 4. Agar Bisa Digunakan Oleh Orang Lain (Tanpa Kabel USB / Publik)

Secara default, aplikasi mobile memakai `localhost` dengan bantuan `adb reverse`. Jika APK ingin dibagikan dan dipakai orang lain tanpa kabel USB:

1. **Dalam Satu Jaringan Wi-Fi (Testing Bersama):**
   - Cek IP lokal laptop Anda (misalnya `192.168.1.15` lewat perintah `ipconfig`).
   - Ubah `baseUrl`, `aiBaseUrl`, dan `chatbotBaseUrl` di `mobile/frontend/lib/services/api_service.dart` dari `localhost` ke IP laptop tersebut:
     ```dart
     static const String baseUrl = 'http://192.168.1.15:3000/api/v1';
     static const String aiBaseUrl = 'http://192.168.1.15:5000';
     static const String chatbotBaseUrl = 'http://192.168.1.15:8000';
     ```
   - Jalankan service agar menerima koneksi jaringan:
     - `mobile/Artifical Intellegence/bisindo-service/app.py`: ubah `host="127.0.0.1"` menjadi `host="0.0.0.0"`.
     - `mobile/Artifical Intellegence/MyChatBot`: jalankan `uvicorn app.main:app --host 0.0.0.0 --port 8000`.
     - Pastikan Windows Firewall mengizinkan port `3000`, `5000`, dan `8000`.
2. **Untuk Penggunaan Publik / Produksi (Internet):**
   - Deploy `mobile/backend/`, `mobile/Artifical Intellegence/bisindo-service/`, `mobile/Artifical Intellegence/MyChatBot/`, dan database MySQL ke server/VPS/cloud (gunakan domain HTTPS dan reverse proxy seperti Nginx).
   - Arahkan `baseUrl`, `aiBaseUrl`, dan `chatbotBaseUrl` di `api_service.dart` ke URL server publik tersebut.
3. **Build APK Rilis untuk Dibagikan:**
   ```powershell
   cd mobile\hearo_app
   flutter build apk --release
   ```
   Bagikan file hasil build di `mobile/frontend/build/app/outputs/flutter-apk/app-release.apk`.

# Hearo AI — Backend API (Next.js + MySQL + JWT)

Backend RESTful API untuk aplikasi mobile **Hearo AI** dibangun menggunakan **Next.js (App Router)**, **TypeScript**, **Prisma ORM**, dan **MySQL (XAMPP)** dengan keamanan autentikasi **JSON Web Token (JWT)**.

---

## 🚀 Panduan Menjalankan Backend

### 1. Prasyarat
* **XAMPP**: Pastikan modul **Apache** dan **MySQL** berstatus **Running** (Port `3306`).
* **Node.js**: Versi 18+ (Telah diuji pada Node.js v22).

### 2. Konfigurasi Lingkungan (`.env`)
File `.env` sudah terkonfigurasi otomatis untuk XAMPP default:
```env
DATABASE_URL="mysql://root:@localhost:3306/hearo_db"
JWT_SECRET="hearo_secret_access_token_key_change_in_production_2026"
JWT_REFRESH_SECRET="hearo_secret_refresh_token_key_change_in_production_2026"
PORT=3000
```

### 3. Perintah CLI
Masuk ke folder backend:
```bash
cd "Hearo-APP/backend"
```

* **Sinkronisasi Database**:
  ```bash
  npm run db:push
  ```
* **Seeding Data Awal (Level, Abjad, Angka, Game & Quick Phrases)**:
  ```bash
  npm run db:seed
  ```
* **Menjalankan Server Pengembangan (Dev)**:
  ```bash
  npm run dev
  ```
  API akan aktif di: `http://localhost:3000`
* **Menjalankan Pengujian API (Health Check)**:
  ```bash
  npm run test:api
  ```

---

## 📱 Catatan Koneksi dari Mobile (Flutter)

* **Android Emulator**: Gunakan base URL `http://10.0.2.2:3000` (karena `localhost` di emulator merujuk ke device itu sendiri).
* **HP Fisik (USB Debugging / Wi-Fi)**: Gunakan IP lokal laptop Anda (contoh: `http://192.168.1.15:3000`).
* **iOS Simulator**: Gunakan `http://localhost:3000`.

---

## 📖 Dokumentasi Endpoint API

Semua respons menggunakan format standar:
```json
{
  "success": true,
  "message": "Deskripsi respons",
  "data": { ... }
}
```

### 1. Autentikasi & Akun
| Endpoint | Method | Header | Keterangan |
| :--- | :--- | :--- | :--- |
| `/api/v1/auth/register` | `POST` | - | Registrasi akun baru (email, username, password, fullName). |
| `/api/v1/auth/login` | `POST` | - | Login menggunakan `usernameOrEmail` dan `password`. Mengembalikan `accessToken` & `refreshToken`. |
| `/api/v1/auth/me` | `GET` | `Bearer <token>` | Mendapatkan profil akun yang sedang login dan statistik belajarnya. |
| `/api/v1/auth/refresh` | `POST` | - | Rotasi refresh token untuk mendapatkan access token baru. |
| `/api/v1/profile` | `PUT` | `Bearer <token>` | Update nama lengkap, email, avatar URL, bio, dan status pendengaran (`DEAF`, `HARD_OF_HEARING`, `HEARING`). |

### 2. Hearo Learn (Edukasi Isyarat & Kuis Interaktif Sesuai Alur Aktivitas)
| Endpoint | Method | Header | Keterangan |
| :--- | :--- | :--- | :--- |
| `/api/v1/learn/levels` | `GET` | - | Daftar level (`Beginner`, `Intermediate`, `Advanced`) dan kategorinya. |
| `/api/v1/learn/lessons` | `GET` | Opsional `Bearer` | Mengambil materi/kuis sesuai level atau kategori (`?levelCode=beginner` / `intermediate` / `advanced`). Menyertakan animasi, opsi jawaban (Intermediate), dan kata acak S-P-O (Advanced). |
| `/api/v1/learn/progress` | `POST` | `Bearer <token>` | **Level Beginner:** Menandai materi isyarat statis (Alfabet/Angka) telah selesai dipelajari (`lessonId`, `isCompleted`). |
| `/api/v1/learn/progress` | `GET` | `Bearer <token>` | Mengambil statistik persentase dan daftar materi/kuis yang sudah diselesaikan user. |
| `/api/v1/learn/quiz/submit` | `POST` | `Bearer <token>` | **Level Intermediate & Advanced:** Mengirim jawaban kuis tebak kata atau susunan kalimat S-P-O (`lessonId`, `userAnswer`). Sistem otomatis memeriksa jawaban, mengembalikan skor & penjelasan, serta menyimpan progres pembelajaran. |

### 3. Hearo Voice (Komunikasi 2 Arah)
| Endpoint | Method | Header | Keterangan |
| :--- | :--- | :--- | :--- |
| `/api/v1/voice/quick-phrases` | `GET` | Opsional `Bearer` | Mengambil daftar frasa cepat balasan suara (preset sistem + kustom user). |
| `/api/v1/voice/quick-phrases` | `POST` | `Bearer <token>` | Menambahkan frasa cepat baru kustom user (`phraseText`). |

### 4. NOPlay Gamifikasi
| Endpoint | Method | Header | Keterangan |
| :--- | :--- | :--- | :--- |
| `/api/v1/games` | `GET` | - | Mengambil daftar game (`mirror_practice`, `memory_practice`) dan leaderboard skor tertinggi. |
| `/api/v1/games/score` | `POST` | `Bearer <token>` | Mengirim skor hasil latihan game (`gameCode`, `score`, `accuracyPercentage`). |

### 5. Komunitas (Add Gesture)
| Endpoint | Method | Header | Keterangan |
| :--- | :--- | :--- | :--- |
| `/api/v1/gestures` | `POST` | `Bearer <token>` | Mengajukan gestur baru untuk dataset AI (`gestureName`, `description`, `mediaUrl`). |
| `/api/v1/gestures` | `GET` | `Bearer <token>` | Melihat daftar pengajuan gestur milik user beserta status peninjauannya. |

### 6. AI Assistant (Chat AI)
| Endpoint | Method | Header | Keterangan |
| :--- | :--- | :--- | :--- |
| `/api/v1/chat` | `POST` | `Bearer <token>` | Mengirim pesan interaktif ke asisten AI Hearo (`message`, `sessionId?`). |
| `/api/v1/chat` | `GET` | `Bearer <token>` | Mengambil daftar sesi percakapan atau riwayat pesan (`?sessionId=<id>`). |

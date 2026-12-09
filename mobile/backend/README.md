# API Android Hearo AI

API Next.js untuk autentikasi, profil, pembelajaran, permainan, dan data percakapan aplikasi Flutter. Prisma terhubung ke PostgreSQL dan autentikasi menggunakan JWT.

## Menjalankan secara lokal

Ikuti [panduan API mobile](../../SETUP_GUIDE.md#1-postgresql-dan-api-mobile) untuk mengatur PostgreSQL dan menjalankan server. Dari root repositori, masuk ke `mobile/backend` sebelum menjalankan perintah npm untuk API.

`npm run test:api` menjalankan skrip pemeriksaan level, registrasi, dan login. Gunakan database pengembangan karena skrip membuat akun. Untuk menghubungkan perangkat Android, ikuti [langkah Flutter dan USB](../../SETUP_GUIDE.md#4-aplikasi-flutter).

## Dokumentasi Endpoint API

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

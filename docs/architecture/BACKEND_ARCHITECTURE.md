# Struktur Arsitektur Backend — Hearo App

Dokumen ini menjelaskan struktur arsitektur backend aplikasi mobile **Hearo App** (aplikasi bantu komunikasi dan pembelajaran Bahasa Isyarat Indonesia / BISINDO). Arsitektur backend dirancang dengan pendekatan **modular layered REST API** di atas **Vercel Serverless** dan **Neon PostgreSQL**, serta dipisahkan dari layanan **AI Computer Vision** di **Railway** agar inferensi model tetap stabil tanpa membebani serverless function.

---

## 1. Gambaran Umum & Topologi Cloud

```mermaid
flowchart TD
    Client["Aplikasi Mobile Flutter\n(Android APK — ApiService HTTPS)"]

    subgraph Vercel["Core Backend — Vercel Serverless (hearo-backend.vercel.app)"]
        API["1. API Routes Layer\nNext.js 16.4.6 App Router (/api/v1/*)"]
        SEC["2. Security & Validation Layer\nJWT Auth Middleware, Zod Schema, CORS"]
        BIZ["3. Domain & Integration Layer\nAuth, Learn, Voice, Games, Gestures, Chat AI"]
        ORM["4. Data Access Layer\nPrisma ORM v7.10.1 (@prisma/adapter-pg + pg Pool)"]
    end

    subgraph AI["AI & Layanan Eksternal"]
        Gemini["Google Gemini REST API\n(gemini-3.5-flash-lite)"]
        Railway["BISINDO Vision Microservice — Railway Docker\n(bisindo-service-production.up.railway.app)\nPython 3.11 + Flask + Gunicorn + YOLOv8n (CPU)"]
    end

    DB[("5. Database Layer\nNeon PostgreSQL Cloud (13 Tabel)")]

    Client -->|"HTTPS JSON + Bearer JWT"| API
    Client -->|"POST multipart/form-data\n(/api/detect?mode=bisindo)"| Railway
    API --> SEC --> BIZ
    BIZ -->|"REST /generateContent"| Gemini
    BIZ --> ORM --> DB
```

| Komponen | Teknologi Utama | Platform Hosting | Base URL Produksi |
| :--- | :--- | :--- | :--- |
| **Core Backend API** | Next.js 16.4.6 (TypeScript), Node.js 22.x | Vercel Serverless | `https://hearo-backend.vercel.app/api/v1` |
| **Database Relasional** | PostgreSQL + Prisma ORM v7.10.1 | Neon Cloud | Dikelola via `DATABASE_URL` |
| **Chat AI (LLM)** | Google Gemini API (`gemini-3.5-flash-lite`) | Google AI Studio | Dipanggil server-side dari `/api/v1/chat` |
| **AI Kamera BISINDO** | Python 3.11, Flask, Gunicorn, YOLOv8n (`PyTorch CPU`) | Railway (Docker) | `https://bisindo-service-production.up.railway.app` |

---

## 2. Pembagian Layer Arsitektur (`mobile/backend`)

### 2.1 API Routes Layer (`src/app/api/v1/*`)
Bertindak sebagai gerbang REST API berbasis App Router Route Handlers. Seluruh endpoint mengembalikan respons JSON terstandarisasi (`{ success, message, data, error }`) dan mendukung preflight `OPTIONS` untuk CORS.

### 2.2 Security, Validation & Response Layer (`src/lib/*`)
- **`jwt.ts` (`jsonwebtoken`):** Menerbitkan dan memverifikasi dual-token JWT, yaitu **Access Token** (`1h`) dan **Refresh Token** (`30d`).
- **`auth-middleware.ts`:** Menyediakan `getAuthUser` (autentikasi opsional) dan `requireAuth` (autentikasi wajib header `Authorization: Bearer <token>`, mengembalikan `401` jika tidak valid).
- **`bcryptjs`:** Melakukan *hashing* kata sandi saat registrasi maupun pembaruan kata sandi.
- **`zod`:** Memvalidasi struktur dan tipe data body JSON sebelum diproses ke database (`422` jika tidak valid).
- **`response.ts`:** Menyediakan helper `successResponse`, `errorResponse`, dan `handleCors` dengan method `GET, POST, PUT, PATCH, DELETE, OPTIONS`.

### 2.3 Data Access Layer (`src/lib/prisma.ts`, `prisma/schema.prisma`)
- Menggunakan **Prisma Client v7.10.1** dengan driver adapter `@prisma/adapter-pg` dan `pg.Pool`.
- Memakai `attachDatabasePool(pool)` dari `@vercel/functions` agar manajemen koneksi PostgreSQL tetap aman dan efisien pada lingkungan serverless.
- Konfigurasi CLI migrasi/push (`prisma7.config.ts`) memprioritaskan koneksi unpooled (`DATABASE_URL_UNPOOLED`) saat build Vercel (`prisma generate && prisma db push && npm run db:seed && next build`).

### 2.4 Database Layer (Neon PostgreSQL — 13 Tabel)
Database relasional terdiri dari **13 tabel**:
1. **Autentikasi & Profil:** `users`, `user_profiles`, `refresh_tokens`
2. **Hearo Learn & Kuis:** `learning_levels`, `learning_categories`, `lessons`, `user_progress`
3. **Hearo Voice:** `quick_phrases`
4. **NOPlay & Leaderboard:** `games`, `game_scores`
5. **Chat AI:** `chat_sessions`, `chat_messages`
6. **Add Gesture:** `custom_gestures`

### 2.5 AI Integration & Vision Microservice (`mobile/ai/bisindo-service`)
- **Integrasi Chat AI (`/api/v1/chat`):** Mengambil hingga 12 riwayat pesan sesi dari PostgreSQL lalu memanggil Google Gemini API dengan instruksi sistem *Hearo Assistant* (dilengkapi fallback ke OpenAI-compatible / Neon AI Gateway / respons kontekstual).
- **Layanan Deteksi Kamera (`/api/detect`):** Dijalankan terpisah di container Docker Railway menggunakan `bisindo_alphabet_10000_best.pt` (`YOLOv8n`) dengan `PyTorch CPU-only` dan `opencv-python-headless`. Mode `?mode=bisindo` hanya menjalankan model isyarat BISINDO A–Z agar hemat memori dan respons lebih cepat.

---

## 3. Struktur Direktori Backend

```text
mobile/
├── backend/                               # Core REST API (Next.js + Prisma di Vercel)
│   ├── prisma/
│   │   └── schema.prisma                  # Definisi 13 tabel & enum PostgreSQL
│   ├── prisma7.config.ts                  # Konfigurasi Prisma CLI
│   ├── next.config.ts                     # Konfigurasi Next.js 16
│   ├── package.json                       # Dependensi & script build/seed
│   └── src/
│       ├── lib/
│       │   ├── prisma.ts                  # Singleton PrismaClient + PG Pool + attachDatabasePool
│       │   ├── jwt.ts                     # Pembuatan & verifikasi Access/Refresh Token JWT
│       │   ├── auth-middleware.ts         # Proteksi endpoint Bearer JWT (requireAuth/getAuthUser)
│       │   ├── response.ts                # Format respons JSON standar & header CORS
│       │   └── seed.ts                    # Seeder awal level, materi, game, dan akun demo
│       └── app/
│           └── api/v1/
│               ├── health/route.ts        # GET status kesehatan API & koneksi PostgreSQL
│               ├── auth/
│               │   ├── register/route.ts  # POST registrasi akun baru
│               │   ├── login/route.ts     # POST login & terbit token JWT
│               │   ├── refresh/route.ts   # POST rotasi refresh token
│               │   └── me/route.ts        # GET profil user aktif + statistik progres
│               ├── profile/route.ts       # PUT perbarui data diri & kata sandi
│               ├── learn/
│               │   ├── levels/route.ts    # GET daftar level & kategori belajar
│               │   ├── lessons/route.ts   # GET materi belajar, kuis Intermediate & Advanced S-P-O
│               │   ├── progress/route.ts  # GET/POST progres belajar Beginner
│               │   └── quiz/submit/route.ts # POST evaluasi jawaban kuis & simpan skor
│               ├── voice/
│               │   └── quick-phrases/route.ts # GET/POST/DELETE frasa cepat suara
│               ├── games/
│               │   ├── route.ts           # GET daftar game NOPlay & leaderboard
│               │   └── score/route.ts     # POST simpan skor permainan
│               ├── chat/route.ts          # GET/POST sesi & pesan Chat AI (Gemini LLM)
│               └── gestures/route.ts      # GET/POST kontribusi gerakan isyarat kustom
│
└── ai/
    └── bisindo-service/                   # AI Vision Microservice (Docker di Railway)
        ├── app.py                         # Server Flask (/health, /api/status, /api/detect)
        ├── models/
        │   └── bisindo_alphabet_10000_best.pt # Bobot model YOLOv8n BISINDO A-Z
        ├── Dockerfile                     # Image Python 3.11 + PyTorch CPU + Gunicorn
        ├── railway.json                   # Konfigurasi deploy & healthcheck Railway
        └── requirements.txt               # Dependensi Python (ultralytics, flask, opencv)
```

---

## 4. Daftar Endpoint API Backend

### A. Core Backend (`/api/v1`)
| Modul | Endpoint | Method | Autentikasi | Fungsi |
| :--- | :--- | :--- | :--- | :--- |
| **System** | `/api/v1/health` | `GET` | Publik | Memeriksa status API dan koneksi PostgreSQL. |
| **Auth** | `/api/v1/auth/register` | `POST` | Publik | Mendaftarkan akun pengguna baru. |
| **Auth** | `/api/v1/auth/login` | `POST` | Publik | Verifikasi kredensial & mengembalikan JWT + Refresh Token. |
| **Auth** | `/api/v1/auth/refresh` | `POST` | Publik | Memperbarui `accessToken` menggunakan `refreshToken`. |
| **Auth** | `/api/v1/auth/me` | `GET` | Bearer JWT | Mengambil profil akun aktif dan ringkasan progres. |
| **Profile** | `/api/v1/profile` | `PUT` | Bearer JWT | Mengubah nama, email, bio, avatar, status pendengaran, atau password. |
| **Learn** | `/api/v1/learn/levels` | `GET` | Publik | Mengambil level belajar (`Beginner`, `Intermediate`, `Advanced`). |
| **Learn** | `/api/v1/learn/lessons` | `GET` | Opsional JWT | Mengambil materi dan soal kuis berdasarkan level/kategori. |
| **Learn** | `/api/v1/learn/progress` | `GET`, `POST` | Bearer JWT | Membaca dan mencatat penyelesaian materi `STUDY`. |
| **Learn** | `/api/v1/learn/quiz/submit` | `POST` | Bearer JWT | Memeriksa jawaban kuis (`QUIZ_WORD` / `QUIZ_SPO`) dan menyimpan skor. |
| **Voice** | `/api/v1/voice/quick-phrases` | `GET`, `POST`, `DELETE` | Opsional / Bearer | Mengambil frasa default + kustom, menambah, dan menghapus frasa kustom. |
| **Games** | `/api/v1/games` | `GET` | Publik | Mengambil daftar game NOPlay dan leaderboard. |
| **Games** | `/api/v1/games/score` | `POST` | Bearer JWT | Menyimpan skor dan persentase akurasi game. |
| **Chat AI** | `/api/v1/chat` | `GET`, `POST` | Bearer JWT | Mengambil riwayat sesi dan mengirim pesan ke asisten AI Gemini. |
| **Gesture** | `/api/v1/gestures` | `GET`, `POST` | Bearer JWT | Melihat daftar dan menambah kontribusi gestur kustom. |

### B. AI Vision Service (`bisindo-service`)
| Endpoint | Method | Fungsi |
| :--- | :--- | :--- |
| `/health` | `GET` | Healthcheck status service, kesiapan bobot model BISINDO, dan device (`CPU`). |
| `/api/status` | `GET` | Status kesiapan model BISINDO dan konfigurasi deteksi objek. |
| `/api/detect?mode=bisindo` | `POST` | Menerima file gambar `frame` (`multipart/form-data`) dan mengembalikan hasil deteksi huruf BISINDO beserta `confidence` dan koordinat `box`. |

---

## 5. Alur Permintaan (*Request Lifecycle*)

1. **Autentikasi & Request API:** Pengguna login lewat `/api/v1/auth/login`, lalu aplikasi Flutter menyimpan `accessToken` & `refreshToken` secara lokal dan mengirimkannya di setiap permintaan terproteksi.
2. **Validasi & Otorisasi:** Route handler Next.js memeriksa JWT melalui `requireAuth(req)` dan memvalidasi payload input menggunakan `zod`.
3. **Eksekusi Logika & Database:** Data dibaca/ditulis ke Neon PostgreSQL melalui Prisma Client dengan koneksi pool serverless. Khusus `/api/v1/chat`, riwayat sesi dimuat terlebih dahulu lalu dikirim ke Google Gemini API sebelum respons disimpan kembali ke tabel `chat_messages`.
4. **Inferensi Kamera BISINDO:** Fitur kamera **Sign To Speech** mengirim frame JPEG langsung ke Railway `POST /api/detect?mode=bisindo` agar latensi deteksi tetap optimal tanpa melewati serverless timeout Vercel.

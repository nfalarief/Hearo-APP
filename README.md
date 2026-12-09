# Hearo AI

Hearo AI membantu Teman Tuli dan teman dengar berkomunikasi lewat isyarat, teks, dan suara di Android serta belajar SIBI dan BISINDO di web.

Proyek PJBL Tim DEMIKIAN · Program Studi Teknologi Rekayasa Perangkat Lunak · Politeknik Negeri Lampung

[Rilis Android](https://github.com/nfalarief/Hearo-APP/releases) · [Desain Figma](https://www.figma.com/design/NJjAoekc5g2P1dMD6Z9AEq/HEARO-PROJECT?node-id=367-6217) · [Dokumentasi PJBL](https://drive.google.com/drive/folders/1uLsggy05urTlG-LnqIip6CIcDbZKTlvq?usp=drive_link) · [Panduan Setup](SETUP_GUIDE.md)

## Pratinjau Desain

### Web — Kamus Isyarat

![Mockup kamus web Hearo AI dengan kartu alfabet dan pilihan SIBI atau BISINDO](docs/design/assets/web-dictionary-mockup.jpeg)

Kartu alfabet bergambar dan pilihan SIBI atau BISINDO membantu pengguna mencari bentuk tangan untuk tiap huruf.

### Android — Dasbor Hearo

<img src="docs/design/assets/android-dashboard.png" width="280" alt="Desain dasbor Android Hearo AI dengan kartu Hearo Sign dan pintasan papan ketik, chat AI, serta tambah gestur">

Dari dasbor, pengguna bisa membuka Hearo Sign lewat tombol **Buka**.

## Fitur

**Belum terverifikasi** berarti hasil uji fitur dari antarmuka belum dapat dikonfirmasi. Repositori menyediakan [skrip API](mobile/backend/src/test-api.ts) untuk autentikasi dan level, [skrip kuis](mobile/backend/src/test-quiz.ts), serta [koleksi Postman](web/backend/postman/collections/) dengan contoh registrasi orang tua.

| Fitur | Android | Web | Cara mencoba |
| --- | --- | --- | --- |
| Hearo Sign | Implementasi tersedia · Belum terverifikasi. Kamera mengirim gambar ke layanan Flask untuk mengenali alfabet BISINDO. | Belum terverifikasi. Deteksi gestur tampil di mockup. Kamus visual SIBI dan BISINDO tersedia dalam alur belajar web. | Di Android, buka Hearo Sign, izinkan kamera, lalu peragakan satu huruf BISINDO dengan layanan deteksi aktif. |
| Hearo Voice | Implementasi tersedia · Belum terverifikasi. Pengenalan ucapan membutuhkan mikrofon dan layanan pengenalan suara Android. Pembacaan teks memakai mesin suara perangkat. Frasa tersimpan memakai API mobile. | Belum terverifikasi. | Di Android, buka Hearo Voice, izinkan mikrofon, ucapkan kalimat pendek, lalu coba putar teks dan simpan frasa. |
| Hearo Learn | Implementasi tersedia · Belum terverifikasi. Materi, kuis, permainan, serta penyimpanan progres dan skor memakai API mobile. | Implementasi pembelajaran web tersedia · Belum terverifikasi. Kamus, materi kelas, kuis dan riwayat belajar memakai Laravel dan MySQL. | Di Android, masuk lalu pilih level dan kerjakan kuis. Di web, masuk sebagai murid, buka kamus, lalu gunakan kode kelas dari guru untuk mencoba materi dan kuis. |
| AI Assistant | Antarmuka chat dan integrasi tersedia · Belum terverifikasi. Balasan bergantung pada FastAPI dan kredensial penyedia model di server. | Belum terverifikasi. Demo chat mandiri pada layanan FastAPI berstatus prototipe. | Di Android, buka AI Assistant dan kirim pesan teks setelah layanan chatbot siap. Prototipe dapat dibuka langsung melalui peramban dari alamat lokal chatbot di panduan. |

Di web, guru dapat mengelola kelas, materi dan kuis. Orang tua dapat memantau perkembangan murid setelah guru menyetujui tautan akun. Hearo Refine menyediakan latihan susunan kalimat SPOK. Ringkasan alur tiap peran ada di [dokumentasi web](web/README.md).

## Menjalankan Proyek

```sh
git clone https://github.com/nfalarief/Hearo-APP.git
cd Hearo-APP
```

Untuk Android, jalankan PostgreSQL dan API mobile, siapkan layanan AI sesuai fitur yang ingin dicoba, lalu jalankan Flutter. Untuk web, jalankan MySQL dan Laravel sebelum Vite. Ikuti [Panduan Setup](SETUP_GUIDE.md) untuk prasyarat, konfigurasi, dan pemeriksaan tiap layanan.

## Struktur Repository

| Folder | Isi |
| --- | --- |
| [mobile/frontend](mobile/frontend/) | Aplikasi Android berbasis Flutter. |
| [mobile/backend](mobile/backend/) | API Next.js untuk akun dan data belajar Android dengan Prisma dan PostgreSQL. |
| [mobile/ai/bisindo-service](mobile/ai/bisindo-service/) | Layanan Flask dan bobot YOLO untuk pengenalan alfabet BISINDO. |
| [mobile/ai/MyChatBot](mobile/ai/MyChatBot/) | Layanan FastAPI yang menghubungkan AI Assistant ke penyedia model. |
| [mobile/ai/python](mobile/ai/python/) | Skrip eksperimen terpisah untuk pengumpulan sampel, penyiapan dataset, pelatihan, dan inferensi isyarat. |
| [web/frontend](web/frontend/) | Aplikasi React dan Vite, termasuk halaman pengenalan serta dasbor murid, guru, dan orang tua. |
| [web/backend](web/backend/) | API Laravel dengan autentikasi Sanctum dan penyimpanan MySQL. |
| [docs/design](docs/design/) | Aset desain, catatan riset, dan referensi prototipe mobile. |

## Tim DEMIKIAN

<details>
<summary>Mobile 2024</summary>

| Nama | NPM | Peran | Kontribusi |
| --- | --- | --- | --- |
| Naufal Arief Rahman | 24783091 | Project Lead / UI/UX Designer | Mengarahkan proyek dan koordinasi tim, melakukan riset UI/UX, menyusun alur dan arsitektur informasi, merancang antarmuka mobile, wireframe dan prototipe interaktif Figma, serta mendukung evaluasi kegunaan dan aksesibilitas. |
| Dede Aprizal | 24783075 | Documentation & Research | Referensi riset, dokumentasi teknis, dan arsip proyek. |
| Muhammad Kelvin Azzufar | 24783088 | AI Developer | Visi komputer, model pengenalan isyarat, dan integrasi inferensi. |
| Muhammad Adji Saputra | 24783120 | Frontend Developer | Layar Flutter, navigasi, dan komponen interaktif. |
| Saddam Rexa Yaumi Arfah | 24783098 | Backend Developer | Layanan backend mobile, integrasi API, dan pemrosesan data. |

</details>

<details>
<summary>Web 2025</summary>

| Nama | NPM | Peran | Kontribusi |
| --- | --- | --- | --- |
| Yudhas Agali Arya Cogati | 25783068 | Backend Developer | API web, logika server, dan integrasi basis data. |
| Chayara Alima | 25783109 | Data Developer | Penyiapan, pengorganisasian, dan pemrosesan dataset untuk fitur web. |
| Diva Vi Baiti NurJanah | 25783113 | UX Researcher | Riset pengguna, analisis kebutuhan, dan evaluasi kegunaan web. |
| Evo Ramadha Thoriq | 25783114 | Frontend Developer | Tata letak responsif, implementasi antarmuka, dan fungsi frontend. |
| Fauz Mulya Vaifriel | 25783116 | UI Designer | Desain visual, komponen yang dapat digunakan ulang, dan konsistensi antarmuka. |
| Javier Farid Fatin | 25783120 | UX Designer | Alur pengguna, wireframe, dan desain interaksi. |

</details>

<details>
<summary>Analisis dan Desain 2026</summary>

| Nama | NPM | Peran | Kontribusi |
| --- | --- | --- | --- |
| Ameli Hista Silya | 26783040 | Analisis dan Desain | Persyaratan produk dan kebutuhan pengguna. |
| Bunga Hairun Nisa | 26783044 | Analisis dan Desain | Analisis fitur dan perencanaan desain. |
| Davi Alfarizki | 26783045 | Analisis dan Desain | Analisis sistem dan persyaratan produk. |
| Lefi Lista Taryana | 26783054 | Analisis dan Desain | Analisis antarmuka dan pengalaman pengguna. |
| Reta Emanda Putri | 26783065 | Analisis dan Desain | Riset produk dan dokumentasi desain. |

</details>

## Desain dan riset

Tim DEMIKIAN menggunakan Design Thinking untuk mempelajari hambatan komunikasi, merancang prototipe interaksi yang aksesibel, dan mengevaluasi kegunaan. Riset terkait berjudul *A Design Thinking Approach to Developing an AI-Driven Mobile Experience for Deaf Inclusivity*. Lihat [catatan desain mobile](docs/design/README.md).

[FigJam mobile](https://www.figma.com/board/9yFDS9SbCjgKNGObVWWJEO/HEARO-FIGJAM?node-id=0-1) · [FigJam web](https://www.figma.com/board/jSI5GLjkrXEnKXushCgfY9/HearoAi-Web?node-id=0-1) · [Repositori GitHub](https://github.com/nfalarief/Hearo-APP)

## Keamanan

Laporkan kerentanan secara privat melalui petunjuk di [SECURITY.md](SECURITY.md).

## Lisensi

Proyek ini dikembangkan untuk pendidikan, riset, dan portofolio. Seluruh hak cipta dimiliki Tim DEMIKIAN.

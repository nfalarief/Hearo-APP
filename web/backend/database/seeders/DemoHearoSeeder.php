<?php

namespace Database\Seeders;

use App\Models\Guru;
use App\Models\KataSoal;
use App\Models\Kuis;
use App\Models\Materi;
use App\Models\OrangTua;
use App\Models\ParentLinkRequest;
use App\Models\RiwayatBelajar;
use App\Models\Siswa;
use App\Models\Soal;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

/**
 * Seeder data demo Hearo AI — siap untuk presentasi.
 * Jalankan: php artisan db:seed --class=DemoHearoSeeder
 */
class DemoHearoSeeder extends Seeder
{
    public function run(): void
    {
        // ============ 1. GURU ============
        $guru = Guru::firstOrCreate(
            ['email' => 'guru@hearo.com'],
            [
                'nama'       => 'Pak Budi',
                'nip'        => '19700101',
                'no_telepon' => '081200000001',
                'password'   => Hash::make('password123'),
                'role'       => 'guru',
            ]
        );

        // ============ 2. SISWA DEMO ============
        $siswaAgus = Siswa::firstOrCreate(
            ['email' => 'agus@hearo.com'],
            [
                'nama'       => 'Agus',
                'nisn'       => '1234567890',
                'kelas'      => 'SMPLB - Kelas 8',
                'no_telepon' => '081234567890',
                'password'   => Hash::make('password123'),
                'role'       => 'siswa',
            ]
        );

        $siswaDimas = Siswa::firstOrCreate(
            ['email' => 'dimas@hearo.com'],
            [
                'nama'       => 'Dimas Prasetyo',
                'nisn'       => '1029384756',
                'kelas'      => 'SMPLB - Kelas 7',
                'no_telepon' => '081234567891',
                'password'   => Hash::make('password123'),
                'role'       => 'siswa',
            ]
        );

        $siswaSinta = Siswa::firstOrCreate(
            ['email' => 'sinta@hearo.com'],
            [
                'nama'       => 'Sinta Maharani',
                'nisn'       => '5647382910',
                'kelas'      => 'SMALB - Kelas 10',
                'no_telepon' => '081234567892',
                'password'   => Hash::make('password123'),
                'role'       => 'siswa',
            ]
        );

        // ============ 3. ORANG TUA TERHUBUNG (sudah disetujui guru) ============
        $ortuAgus = OrangTua::firstOrCreate(
            ['email' => 'sari.ortu@hearo.com'],
            [
                'nama'       => 'Sari Wulandari',
                'no_telepon' => '081233334444',
                'password'   => Hash::make('password123'),
                'role'       => 'orang tua',
            ]
        );

        // Hubungkan Sari sebagai orang tua Agus (disetujui)
        $siswaAgus->update(['id_orang_tua' => $ortuAgus->id_orang_tua]);
        ParentLinkRequest::updateOrCreate(
            [
                'id_orang_tua' => $ortuAgus->id_orang_tua,
                'id_siswa'     => $siswaAgus->id_siswa,
            ],
            ['status' => 'approved']
        );

        // ============ 4. MATERI PEMBELAJARAN ============
        $materiData = [
            [
                'judul'     => 'Latihan Kalimat Tanya (5W1H Visual)',
                'deskripsi' => 'Eksplorasi penggunaan kata tanya apa, siapa, di mana dengan ekspresi wajah dan struktur kalimat tanya baku. Materi interaktif dengan latihan isyarat 5W1H.',
            ],
            [
                'judul'     => 'Struktur Subjek & Predikat Sehari-hari',
                'deskripsi' => 'Pola dasar pembentukan kalimat bahasa Indonesia baku untuk murid (Subjek - Predikat - Objek) dengan contoh percakapan sehari-hari.',
            ],
            [
                'judul'     => 'Pengenalan Abjad Jari BISINDO A-Z',
                'deskripsi' => 'Pelajari artikulasi visual gestur jari dari huruf A hingga Z dengan panduan posisi tangan dua arah.',
            ],
            [
                'judul'     => 'Kata Kerja Dasar: Makan, Minum, Tidur',
                'deskripsi' => 'Membedakan gerakan tangan searah dan bolak-balik pada kata kerja aktivitas sehari-hari.',
            ],
            [
                'judul'     => 'SPOK Lanjutan: Keterangan Waktu & Tempat',
                'deskripsi' => 'Integrasi kata keterangan (pagi ini, di sekolah) dalam pola SPOK tulisan formal.',
            ],
            [
                'judul'     => 'Modul Kosakata Anggota Keluarga',
                'deskripsi' => 'Panduan lengkap kosakata ayah, ibu, adik, kakak dengan ilustrasi arah gerakan isyarat.',
            ],
        ];

        $materiByJudul = [];
        foreach ($materiData as $m) {
            $materi = Materi::firstOrCreate(
                ['judul' => $m['judul']],
                [
                    'id_guru'   => $guru->id_guru,
                    'deskripsi' => $m['deskripsi'],
                ]
            );
            $materiByJudul[$m['judul']] = $materi;
        }

        // ============ 5. KUIS + SOAL + KATA SOAL ============

        // --- Kuis 1: SPOK Dasar (materi: Struktur Subjek & Predikat) ---
        $kuis1 = Kuis::firstOrCreate(
            ['judul' => 'Kuis SPOK Dasar: Subjek & Predikat'],
            [
                'id_materi'  => $materiByJudul['Struktur Subjek & Predikat Sehari-hari']->id_materi,
                'skor_lulus' => 70,
            ]
        );

        if ($kuis1->soal()->count() === 0) {
            $soal1 = Soal::create([
                'id_kuis'       => $kuis1->id_kuis,
                'instruksi'     => 'Susun kata berikut menjadi kalimat S-P-O yang benar.',
                'kalimat_benar' => 'Kakak menulis surat.',
                'urutan_soal'   => 1,
            ]);
            foreach (['Kakak', 'menulis', 'surat.'] as $i => $kata) {
                KataSoal::create(['id_soal' => $soal1->id_soal, 'kata' => $kata, 'urutan_benar' => $i + 1]);
            }

            $soal2 = Soal::create([
                'id_kuis'       => $kuis1->id_kuis,
                'instruksi'     => 'Susun kata berikut menjadi kalimat S-P-O-K yang benar.',
                'kalimat_benar' => 'Ibu memasak nasi di dapur.',
                'urutan_soal'   => 2,
            ]);
            foreach (['di', 'nasi', 'Ibu', 'dapur', 'memasak'] as $i => $kata) {
                KataSoal::create(['id_soal' => $soal2->id_soal, 'kata' => $kata, 'urutan_benar' => $i + 1]);
            }

            $soal3 = Soal::create([
                'id_kuis'       => $kuis1->id_kuis,
                'instruksi'     => 'Susun kata menjadi kalimat baku dengan pola S-P-K.',
                'kalimat_benar' => 'Adik bermain di taman.',
                'urutan_soal'   => 3,
            ]);
            foreach (['taman', 'Adik', 'bermain', 'di'] as $i => $kata) {
                KataSoal::create(['id_soal' => $soal3->id_soal, 'kata' => $kata, 'urutan_benar' => $i + 1]);
            }
        }

        // --- Kuis 2: Kata Tanya 5W1H (materi: Kalimat Tanya) ---
        $kuis2 = Kuis::firstOrCreate(
            ['judul' => 'Kuis Kata Tanya: Apa, Siapa, Di Mana'],
            [
                'id_materi'  => $materiByJudul['Latihan Kalimat Tanya (5W1H Visual)']->id_materi,
                'skor_lulus' => 75,
            ]
        );

        if ($kuis2->soal()->count() === 0) {
            $soal4 = Soal::create([
                'id_kuis'       => $kuis2->id_kuis,
                'instruksi'     => 'Susun menjadi kalimat tanya yang benar.',
                'kalimat_benar' => 'Siapa nama gurumu?',
                'urutan_soal'   => 1,
            ]);
            foreach (['nama', 'Siapa', 'gurumu?'] as $i => $kata) {
                KataSoal::create(['id_soal' => $soal4->id_soal, 'kata' => $kata, 'urutan_benar' => $i + 1]);
            }

            $soal5 = Soal::create([
                'id_kuis'       => $kuis2->id_kuis,
                'instruksi'     => 'Susun menjadi kalimat tanya keterangan tempat.',
                'kalimat_benar' => 'Di mana kamu belajar hari ini?',
                'urutan_soal'   => 2,
            ]);
            foreach (['kamu', 'Di mana', 'belajar', 'hari ini?'] as $i => $kata) {
                KataSoal::create(['id_soal' => $soal5->id_soal, 'kata' => $kata, 'urutan_benar' => $i + 1]);
            }
        }

        // --- Kuis 3: Kata Kerja (materi: Kata Kerja Dasar) ---
        $kuis3 = Kuis::firstOrCreate(
            ['judul' => 'Kuis Kata Kerja Sehari-hari'],
            [
                'id_materi'  => $materiByJudul['Kata Kerja Dasar: Makan, Minum, Tidur']->id_materi,
                'skor_lulus' => 70,
            ]
        );

        if ($kuis3->soal()->count() === 0) {
            $soal6 = Soal::create([
                'id_kuis'       => $kuis3->id_kuis,
                'instruksi'     => 'Susun kata menjadi kalimat yang benar.',
                'kalimat_benar' => 'Bapak makan pagi di rumah.',
                'urutan_soal'   => 1,
            ]);
            foreach (['pagi', 'Bapak', 'rumah', 'di', 'makan'] as $i => $kata) {
                KataSoal::create(['id_soal' => $soal6->id_soal, 'kata' => $kata, 'urutan_benar' => $i + 1]);
            }

            $soal7 = Soal::create([
                'id_kuis'       => $kuis3->id_kuis,
                'instruksi'     => 'Susun kata menjadi kalimat S-P-O yang baku.',
                'kalimat_benar' => 'Sinta minum susu.',
                'urutan_soal'   => 2,
            ]);
            foreach (['susu', 'Sinta', 'minum'] as $i => $kata) {
                KataSoal::create(['id_soal' => $soal7->id_soal, 'kata' => $kata, 'urutan_benar' => $i + 1]);
            }
        }

        // ============ 6. RIWAYAT BELAJAR (HASIL KUIS DEMO) ============
        $kuisSPOK = $kuis1;
        $kuisTanya = $kuis2;
        $kuisKerja = $kuis3;

        $riwayatDemo = [
            // Agus: progres naik
            [$siswaAgus, $kuisSPOK, 45, now()->subDays(9)],
            [$siswaAgus, $kuisTanya, 50, now()->subDays(7)],
            [$siswaAgus, $kuisKerja, 50, now()->subDays(5)],
            [$siswaAgus, $kuisSPOK, 100, now()->subDays(3)],
            [$siswaAgus, $kuisTanya, 100, now()->subDays(1)],
            // Dimas
            [$siswaDimas, $kuisSPOK, 100, now()->subDays(6)],
            [$siswaDimas, $kuisKerja, 50, now()->subDays(4)],
            // Sinta
            [$siswaSinta, $kuisSPOK, 45, now()->subDays(8)],
            [$siswaSinta, $kuisTanya, 50, now()->subDays(2)],
        ];

        foreach ($riwayatDemo as [$siswa, $kuis, $skor, $tanggal]) {
            RiwayatBelajar::firstOrCreate(
                [
                    'id_siswa'            => $siswa->id_siswa,
                    'id_kuis'             => $kuis->id_kuis,
                    'tanggal_pengerjaan'  => $tanggal,
                ],
                ['skor' => $skor]
            );
        }

        $this->command->info('Data demo berhasil dibuat!');
        $this->command->info('- Guru: guru@hearo.com / password123');
        $this->command->info('- Siswa: agus@hearo.com / password123');
        $this->command->info('- Orang Tua: sari.ortu@hearo.com / password123');
    }
}

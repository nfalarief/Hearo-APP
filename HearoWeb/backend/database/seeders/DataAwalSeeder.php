<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Carbon\Carbon;

class DataAwalSeeder extends Seeder
{
    public function run(): void
    {
        $now = Carbon::now();

        // 1. Bikin / Update Data Guru (Berdasarkan NIP unik)
        $idGuru = DB::table('guru')->updateOrInsert(
            ['nip' => '198001012005011001'],
            [
                'nama'       => 'Pak Budi',
                'no_telepon' => '08111111111',
                'email'      => 'guru@hearo.com',
                'password'   => Hash::make('password123'),
                'role'       => 'guru',
                'created_at' => $now,
                'updated_at' => $now,
            ]
        );

        // Ambil ID Guru untuk relasi tabel lain
        $guruRecord = DB::table('guru')->where('nip', '198001012005011001')->first();
        $idGuruVal = $guruRecord ? $guruRecord->id_guru : 1; // Sesuaikan primary key tabel guru kalau namanya beda (misal 'id')

        // 2. Bikin / Update Data Siswa (Berdasarkan NISN unik)
        DB::table('siswa')->updateOrInsert(
            ['nisn' => '1234567890'],
            [
                'nama'         => 'Agus',
                'kelas'        => '10A',
                'no_telepon'   => '08222222222',
                'email'        => 'agus@hearo.com',
                'password'     => Hash::make('password123'),
                'role'         => 'siswa',
                'id_orang_tua' => null,
                'created_at'   => $now,
                'updated_at'   => $now,
            ]
        );

        // 3. Bikin / Cek Data Materi Pembelajaran
        $materiRecord = DB::table('materi_pembelajaran')->where('judul', 'Belajar Menyusun Kalimat SPOK Dasar')->first();
        
        if (!$materiRecord) {
            $idMateri = DB::table('materi_pembelajaran')->insertGetId([
                'id_guru'    => $idGuruVal,
                'judul'      => 'Belajar Menyusun Kalimat SPOK Dasar',
                'deskripsi'  => 'Materi ini mengajarkan cara menyusun Subjek, Predikat, Objek, dan Keterangan.',
                'created_at' => $now,
                'updated_at' => $now,
            ]);

            // 4. Bikin Data Kuis (Hanya dibuat jika materi baru dibuat)
            DB::table('kuis')->insert([
                'id_materi'  => $idMateri,
                'judul'      => 'Kuis SPOK Level 1',
                'skor_lulus' => 75,
                'created_at' => $now,
                'updated_at' => $now,
            ]);
        }

        // 5. Bikin Data Kamus SIBI & BISINDO (Gunakan updateOrInsert berdasarkan karakter)
        $kamusList = [
            [
                'karakter'     => 'A',
                'jenis_bahasa' => 'SIBI',
                'id_guru'      => $idGuruVal,
                'media_url'    => 'https://hearo.com/assets/sibi-a.jpg',
                'deskripsi'    => 'Peragaan huruf A dalam SIBI',
                'created_at'   => $now,
                'updated_at'   => $now,
            ],
            [
                'karakter'     => 'B',
                'jenis_bahasa' => 'BISINDO',
                'id_guru'      => $idGuruVal,
                'media_url'    => 'https://hearo.com/assets/bisindo-b.jpg',
                'deskripsi'    => 'Peragaan huruf B dalam BISINDO',
                'created_at'   => $now,
                'updated_at'   => $now,
            ]
        ];

        foreach ($kamusList as $kamus) {
            DB::table('kamus_sibi_bisindo')->updateOrInsert(
                ['karakter' => $kamus['karakter'], 'jenis_bahasa' => $kamus['jenis_bahasa']],
                $kamus
            );
        }
    }
}
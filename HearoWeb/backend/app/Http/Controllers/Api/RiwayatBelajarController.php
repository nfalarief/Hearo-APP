<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Guru;
use App\Models\Kuis;
use App\Models\OrangTua;
use App\Models\ParentLinkRequest;
use App\Models\RiwayatBelajar;
use App\Models\Siswa;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

/**
 * Riwayat Belajar (hasil pengerjaan kuis).
 * - Siswa    : simpan & lihat riwayat sendiri
 * - Orang Tua: lihat riwayat anak yang sudah terhubung (disetujui guru)
 * - Guru     : lihat riwayat semua murid
 */
class RiwayatBelajarController extends Controller
{
    /**
     * Riwayat milik siswa yang sedang login.
     */
    public function index(Request $request)
    {
        if (! $request->user() instanceof Siswa) {
            return response()->json([
                'message' => 'Hanya akun siswa yang dapat mengakses fitur ini.'
            ], 403);
        }

        $riwayat = RiwayatBelajar::with([
            'kuis:kuis.id_kuis,judul,skor_lulus,id_materi,id_kelas',
            'kuis.materi:materi_pembelajaran.id_materi,judul',
            'kuis.kelas:kelas.id_kelas,nama',
        ])
            ->where('id_siswa', $request->user()->id_siswa)
            ->whereHas('kuis', fn ($query) => $query->whereIn(
                'id_kelas',
                $request->user()->kelasBelajar()->select('kelas.id_kelas')
            ))
            ->orderByDesc('tanggal_pengerjaan')
            ->get();

        return response()->json([
            'message' => 'Riwayat belajar berhasil diambil',
            'data'    => $riwayat
        ], 200);
    }

    /**
     * Siswa menyimpan hasil pengerjaan kuis.
     */
    public function store(Request $request)
    {
        if (! $request->user() instanceof Siswa) {
            return response()->json([
                'message' => 'Hanya akun siswa yang dapat menyimpan riwayat.'
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'id_kuis' => 'required|integer|exists:kuis,id_kuis',
            'skor'    => 'required|integer|min:0|max:100',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $kuisTersedia = Kuis::where('id_kuis', $request->id_kuis)
            ->whereIn('id_kelas', $request->user()->kelasBelajar()->select('kelas.id_kelas'))
            ->exists();
        if (! $kuisTersedia) {
            return response()->json(['message' => 'Anda belum bergabung dengan kelas kuis ini.'], 403);
        }

        $riwayat = RiwayatBelajar::create([
            'id_siswa'            => $request->user()->id_siswa,
            'id_kuis'             => $request->id_kuis,
            'skor'                => $request->skor,
            'tanggal_pengerjaan'  => now(),
        ]);

        return response()->json([
            'message' => 'Riwayat belajar berhasil disimpan',
            'data'    => $riwayat
        ], 201);
    }

    /**
     * Riwayat belajar anak-anak milik orang tua yang sedang login
     * (hanya anak yang sudah disetujui guru).
     */
    public function riwayatAnak(Request $request)
    {
        if (! $request->user() instanceof OrangTua) {
            return response()->json([
                'message' => 'Hanya akun orang tua yang dapat mengakses fitur ini.'
            ], 403);
        }

        // Ambil id anak yang terhubung (status approved)
        $anakIds = ParentLinkRequest::where('id_orang_tua', $request->user()->id_orang_tua)
            ->where('status', 'approved')
            ->pluck('id_siswa');

        $riwayat = RiwayatBelajar::with([
            'kuis:kuis.id_kuis,judul,skor_lulus,id_materi',
            'kuis.materi:materi_pembelajaran.id_materi,judul',
            'siswa:siswa.id_siswa,nama',
        ])
            ->whereIn('id_siswa', $anakIds)
            ->orderByDesc('tanggal_pengerjaan')
            ->get();

        return response()->json([
            'message' => 'Riwayat belajar anak berhasil diambil',
            'data'    => $riwayat
        ], 200);
    }

    /**
     * Riwayat belajar semua murid (untuk guru).
     */
    public function riwayatMurid(Request $request)
    {
        if (! $request->user() instanceof Guru) {
            return response()->json([
                'message' => 'Hanya akun guru yang dapat mengakses fitur ini.'
            ], 403);
        }

        $riwayat = RiwayatBelajar::with([
            'kuis:kuis.id_kuis,judul,skor_lulus,id_kelas',
            'kuis.kelas:kelas.id_kelas,nama',
            'siswa:siswa.id_siswa,nama,nisn,kelas',
        ])
            ->whereHas('kuis', fn ($query) => $query->whereIn(
                'id_kelas',
                $request->user()->kelasMengajar()->select('kelas.id_kelas')
            ))
            ->orderByDesc('tanggal_pengerjaan')
            ->get();

        return response()->json([
            'message' => 'Riwayat belajar murid berhasil diambil',
            'data'    => $riwayat
        ], 200);
    }
}

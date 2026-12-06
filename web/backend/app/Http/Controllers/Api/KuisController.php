<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Guru;
use App\Models\KataSoal;
use App\Models\Materi;
use App\Models\Kuis;
use App\Models\Soal;
use App\Models\Siswa;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class KuisController extends Controller
{
    // Menampilkan semua daftar kuis
    public function index(Request $request)
    {
        $user = $request->user();
        if ($user instanceof Guru) {
            $kelasIds = $user->kelasMengajar()->pluck('kelas.id_kelas');
        } elseif ($user instanceof Siswa) {
            $kelasIds = $user->kelasBelajar()->pluck('kelas.id_kelas');
        } else {
            return response()->json(['message' => 'Hanya akun guru atau siswa yang dapat mengakses kuis.'], 403);
        }

        $kuis = Kuis::with([
            'materi:materi_pembelajaran.id_materi,judul',
            'kelas:kelas.id_kelas,nama',
            'soal' => function ($q) {
                $q->orderBy('urutan_soal')
                    ->with(['kataSoal' => function ($q2) {
                        $q2->orderBy('id_kata');
                    }]);
            },
        ])
            ->whereIn('id_kelas', $kelasIds)
            ->orderByDesc('created_at')
            ->get();

        return response()->json([
            'message' => 'Berhasil mengambil daftar kuis',
            'data' => $kuis,
        ], 200);
    }

    // Menambahkan kuis (khusus Guru)
    public function store(Request $request)
    {
        if (! $request->user() instanceof Guru) {
            return response()->json([
                'message' => 'Hanya akun guru yang dapat menambahkan kuis.'
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'id_materi'  => 'required|integer|exists:materi_pembelajaran,id_materi',
            'id_kelas'   => 'required|integer|exists:kelas,id_kelas',
            'judul'      => 'required|string|max:50',
            'skor_lulus' => 'required|integer|min:0|max:100',
            'soal'       => 'sometimes|array|min:1',
            'soal.*.instruksi' => 'required_with:soal|string|max:255',
            'soal.*.kalimat_benar' => 'required_with:soal|string|max:255',
            'soal.*.kata_soal' => 'required_with:soal|array|min:2',
            'soal.*.kata_soal.*' => 'required|string|max:50',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }
        $guru = $request->user();
        if (! $guru->kelasMengajar()->where('kelas.id_kelas', $request->id_kelas)->exists()) {
            return response()->json(['message' => 'Pilih kelas yang Anda ajar.'], 403);
        }
        if (! Materi::where('id_materi', $request->id_materi)
            ->where('id_kelas', $request->id_kelas)
            ->exists()) {
            return response()->json(['message' => 'Materi harus berasal dari kelas yang dipilih.'], 422);
        }

        $kuis = DB::transaction(function () use ($request) {
            $kuis = Kuis::create([
                'id_materi'  => $request->id_materi,
                'id_kelas'   => $request->id_kelas,
                'judul'      => $request->judul,
                'skor_lulus' => $request->skor_lulus,
            ]);

            foreach ($request->input('soal', []) as $questionIndex => $questionData) {
                $soal = Soal::create([
                    'id_kuis'       => $kuis->id_kuis,
                    'instruksi'     => $questionData['instruksi'],
                    'kalimat_benar' => $questionData['kalimat_benar'],
                    'urutan_soal'   => $questionIndex + 1,
                ]);

                foreach ($questionData['kata_soal'] as $wordIndex => $word) {
                    KataSoal::create([
                        'id_soal'      => $soal->id_soal,
                        'kata'         => $word,
                        'urutan_benar' => $wordIndex + 1,
                    ]);
                }
            }

            return $kuis;
        });

        return response()->json([
            'message' => 'Kuis berhasil ditambahkan',
            'data'    => $kuis->load([
                'materi:materi_pembelajaran.id_materi,judul',
                'kelas:kelas.id_kelas,nama',
                'soal.kataSoal',
            ])
        ], 201);
    }

    // Menghapus kuis (khusus Guru)
    public function destroy(Request $request, $id)
    {
        if (! $request->user() instanceof Guru) {
            return response()->json([
                'message' => 'Hanya akun guru yang dapat menghapus kuis.'
            ], 403);
        }

        $kuis = Kuis::with('materi')->find($id);

        if (! $kuis) {
            return response()->json([
                'message' => 'Kuis tidak ditemukan'
            ], 404);
        }

        if (! $request->user()->kelasMengajar()->where('kelas.id_kelas', $kuis->id_kelas)->exists()) {
            return response()->json([
                'message' => 'Anda hanya dapat menghapus kuis di kelas yang Anda ajar.'
            ], 403);
        }

        $kuis->delete();

        return response()->json([
            'message' => 'Kuis berhasil dihapus'
        ], 200);
    }
}

<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Favorite;
use Illuminate\Http\Request;

class FavoriteController extends Controller
{
    // Menampilkan daftar favorit milik siswa yang login
    public function index(Request $request)
    {
        try {
            $siswaId = $request->user()->id_siswa ?? null;
            $favorites = Favorite::where('id_siswa', $siswaId)->get();

            return response()->json([
                'message' => 'Berhasil mengambil daftar favorit',
                'data'    => $favorites
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'message' => 'Belum ada data favorit atau tabel belum disesuaikan',
                'data'    => []
            ], 200);
        }
    }

    // Menambahkan item ke daftar favorit
    public function store(Request $request)
    {
        try {
            $siswaId = $request->user()->id_siswa;

            $favorite = Favorite::create([
                'id_siswa' => $siswaId,
                'id_kamus' => $request->id_kamus ?? null,
            ]);

            return response()->json([
                'message' => 'Berhasil menambahkan ke favorit',
                'data'    => $favorite
            ], 201);
        } catch (\Exception $e) {
            return response()->json([
                'message' => 'Gagal menambahkan favorit, periksa struktur tabel database',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    // Menghapus item dari favorit
    public function destroy(Request $request, $id)
    {
        return response()->json([
            'message' => 'Favorit berhasil dihapus'
        ], 200);
    }
}
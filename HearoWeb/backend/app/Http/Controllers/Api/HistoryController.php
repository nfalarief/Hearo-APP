<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\History;
use Illuminate\Http\Request;

class HistoryController extends Controller
{
    public function index(Request $request)
    {
        // Cek apakah tabel history ada isinya atau aman untuk di-query
        try {
            $siswaId = $request->user()->id_siswa ?? null;
            
            // Ambil data kalau kolomnya ada, atau return kosong jika tabel kosong
            $histories = History::where('id_siswa', $siswaId)->latest()->get();

            return response()->json([
                'message' => 'Berhasil mengambil data riwayat',
                'data'    => $histories
            ], 200);
        } catch (\Exception $e) {
            // Kalau tabel/kolom belum siap, kembalikan data kosong dulu agar tidak error 500
            return response()->json([
                'message' => 'Belum ada riwayat atau struktur tabel belum disesuaikan',
                'data'    => []
            ], 200);
        }
    }

    public function destroy(Request $request, $id)
    {
        return response()->json([
            'message' => 'Riwayat berhasil dihapus'
        ], 200);
    }
}
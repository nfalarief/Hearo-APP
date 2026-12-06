<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Kamus;
use Illuminate\Http\Request;

class KamusController extends Controller
{
    // Menampilkan daftar kata dalam kamus (bisa difilter kata jika ada parameter ?search=...)
    public function index(Request $request)
    {
        try {
            $search = $request->query('search');
            
            $query = Kamus::query();
            if ($search) {
                $query->where('kata', 'like', '%' . $search . '%');
            }

            $kamus = $query->get();

            return response()->json([
                'message' => 'Berhasil mengambil data kamus',
                'data'    => $kamus
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'message' => 'Belum ada data kamus atau tabel belum siap',
                'data'    => []
            ], 200);
        }
    }
}
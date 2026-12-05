<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\TranslateHistory;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class TranslateController extends Controller
{
    public function translate(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'teks' => 'required|string|max:255',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $teksInput = $request->teks;

        // Simulasi logika proses terjemahan ke bahasa isyarat / SIBI
        // (Nanti bisa dihubungkan ke AI atau algoritma pemrosesan kata HEARO AI)
        $hasilTranslate = "Simulasi hasil isyarat untuk: " . $teksInput;

        try {
            // Opsional: Simpan ke riwayat translate jika siswa sedang login
            if ($request->user()) {
                TranslateHistory::create([
                    'id_siswa'        => $request->user()->id_siswa,
                    'teks_input'      => $teksInput,
                    'hasil_translate' => $hasilTranslate,
                ]);
            }
        } catch (\Exception $e) {
            // Lanjutkan eksekusi meskipun tabel translate history opsional belum siap
        }

        return response()->json([
            'message' => 'Translate berhasil diproses',
            'data'    => [
                'teks_input'      => $teksInput,
                'hasil_translate' => $hasilTranslate,
                'media_isyarat'   => [] // Nanti diisi array URL video/gambar isyarat
            ]
        ], 200);
    }
}
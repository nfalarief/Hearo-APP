<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ValidasiSpok;
use App\Services\SpokSentenceAnalyzer;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class ValidasiSpokController extends Controller
{
    /**
     * Perbaiki kalimat (tanpa menyimpan riwayat).
     * Bisa dipakai Guru maupun Siswa untuk melihat hasil koreksi SPOK.
     */
    public function refine(Request $request, SpokSentenceAnalyzer $analyzer)
    {
        $validator = Validator::make($request->all(), [
            'kalimat' => 'required|string|max:255',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'message' => 'Kalimat tidak valid.',
                'errors'  => $validator->errors(),
            ], 422);
        }

        $analysis = $analyzer->analyze($request->input('kalimat'));

        return response()->json([
            'message' => 'Analisis SPOK berhasil diproses',
            'data'    => $analysis,
        ], 200);
    }

    public function store(Request $request, SpokSentenceAnalyzer $analyzer)
    {
        $validated = $request->validate([
            'kalimat_input' => 'required|string|max:255',
        ]);
        $studentId = $request->user()->id_siswa ?? null;
        abort_unless($studentId, 403, 'Fitur ini hanya tersedia untuk akun siswa.');

        $analysis = $analyzer->analyze($validated['kalimat_input']);
        $validasi = ValidasiSpok::create([
            'id_siswa'          => $studentId,
            'kalimat_input'     => $analysis['original'],
            'kalimat_perbaikan' => $analysis['corrected'],
            'unsur_hilang'      => $analysis['unsurHilang'],
            'status_baku'       => $analysis['statusBaku'],
            'tanggal'           => now(),
        ]);

        return response()->json([
            'message' => 'Riwayat latihan SPOK berhasil disimpan',
            'data'    => $validasi,
            'analysis' => $analysis,
        ], 201);
    }

    public function riwayat(Request $request)
    {
        $riwayat = ValidasiSpok::where('id_siswa', $request->user()->id_siswa)
                               ->latest('tanggal')
                               ->get();

        return response()->json(['data' => $riwayat], 200);
    }
}

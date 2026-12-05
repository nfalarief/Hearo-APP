<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Guru;
use App\Models\OrangTua;
use App\Models\ParentLinkRequest;
use App\Models\Siswa;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

/**
 * Mengelola hubungan anak (siswa) untuk akun Orang Tua.
 * Penghubungan anak TIDAK langsung aktif — harus disetujui guru
 * melalui parent_link_requests (status: pending -> approved).
 */
class AnakController extends Controller
{
    /**
     * Daftar anak (terhubung & menunggu persetujuan) milik orang tua yang sedang login.
     */
    public function index(Request $request)
    {
        $orangTua = $request->user();

        if (! $orangTua instanceof OrangTua) {
            return response()->json([
                'message' => 'Hanya akun orang tua yang dapat mengakses fitur ini.'
            ], 403);
        }

        $requests = ParentLinkRequest::with('siswa:siswa.id_siswa,nisn,nama,kelas,email')
            ->where('id_orang_tua', $orangTua->id_orang_tua)
            ->orderByDesc('created_at')
            ->get()
            ->map(function ($req) {
                return [
                    'id_link_request' => $req->id_link_request,
                    'status'          => $req->status, // pending | approved | rejected
                    'id_siswa'        => $req->siswa?->id_siswa,
                    'nama_anak'       => $req->siswa?->nama,
                    'nisn'            => $req->siswa?->nisn,
                    'kelas'           => $req->siswa?->kelas,
                    'email_anak'      => $req->siswa?->email,
                    'diajukan_pada'   => $req->created_at?->toIso8601String(),
                ];
            });

        return response()->json([
            'message' => 'Daftar anak berhasil diambil',
            'data'    => $requests
        ], 200);
    }

    /**
     * Ajukan permintaan penghubungan anak baru (menunggu persetujuan guru).
     */
    public function store(Request $request)
    {
        $orangTua = $request->user();

        if (! $orangTua instanceof OrangTua) {
            return response()->json([
                'message' => 'Hanya akun orang tua yang dapat mengakses fitur ini.'
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'nisn_siswa' => 'required|string|exists:siswa,nisn',
            'nama_siswa' => 'required|string',
        ], [
            'nisn_siswa.exists' => 'Data NISN siswa tidak ditemukan di sistem.'
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        // Pastikan NISN dan Nama siswa cocok
        $siswa = Siswa::where('nisn', $request->nisn_siswa)
            ->where('nama', 'LIKE', '%' . $request->nama_siswa . '%')
            ->first();

        if (! $siswa) {
            return response()->json([
                'message' => 'Nama siswa dan NISN tidak cocok.'
            ], 404);
        }

        // Cegah request ganda untuk pasangan orang tua + siswa yang sama
        $existing = ParentLinkRequest::where('id_orang_tua', $orangTua->id_orang_tua)
            ->where('id_siswa', $siswa->id_siswa)
            ->first();

        if ($existing) {
            return response()->json([
                'message' => 'Permintaan untuk siswa ini sudah ada.',
                'status'  => $existing->status
            ], 409);
        }

        $linkRequest = ParentLinkRequest::create([
            'id_orang_tua' => $orangTua->id_orang_tua,
            'id_siswa'     => $siswa->id_siswa,
            'status'       => 'pending',
        ]);

        return response()->json([
            'message' => 'Permintaan penghubungan anak dikirim. Menunggu persetujuan guru.',
            'data'    => [
                'id_link_request' => $linkRequest->id_link_request,
                'status'          => $linkRequest->status,
                'nama_anak'       => $siswa->nama,
                'nisn'            => $siswa->nisn,
            ]
        ], 201);
    }
}

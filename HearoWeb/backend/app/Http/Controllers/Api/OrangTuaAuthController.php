<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\OrangTua;
use App\Models\ParentLinkRequest;
use App\Models\Siswa;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;

class OrangTuaAuthController extends Controller
{
    public function register(Request $request)
    {
        // 1. Validasi Input
        $validator = Validator::make($request->all(), [
            'nama'        => 'required|string|max:50',
            'email'       => 'required|email|unique:orang_tua,email',
            'password'    => 'required|string|min:8',
            'no_telepon'  => 'required|string|max:15',
            'nisn_siswa'  => 'required|string|exists:siswa,nisn', // Pastikan NISN ada di DB
            'nama_siswa'  => 'required|string',
        ], [
            'nisn_siswa.exists' => 'Data NISN siswa tidak ditemukan di sistem.'
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        // 2. Cek apakah NISN dan Nama Siswa cocok
        $siswa = Siswa::where('nisn', $request->nisn_siswa)
                      ->where('nama', 'LIKE', '%' . $request->nama_siswa . '%')
                      ->first();

        if (!$siswa) {
            return response()->json([
                'message' => 'Nama siswa dan NISN tidak cocok.'
            ], 404);
        }

        // 3. Buat Akun Orang Tua
        $orangTua = OrangTua::create([
            'nama'       => $request->nama,
            'email'      => $request->email,
            'password'   => Hash::make($request->password),
            'no_telepon' => $request->no_telepon,
            'role'       => 'orang tua',
        ]);

        // 4. JANGAN langsung hubungkan siswa — buat permintaan yang
        //    harus disetujui guru terlebih dahulu (status: pending)
        $linkRequest = ParentLinkRequest::create([
            'id_orang_tua' => $orangTua->id_orang_tua,
            'id_siswa'     => $siswa->id_siswa,
            'status'       => 'pending',
        ]);

        // 5. Generate Token
        $token = $orangTua->createToken('auth_token')->plainTextToken;

        return response()->json([
            'message'      => 'Registrasi Orang Tua berhasil. Permintaan penghubungan anak menunggu persetujuan guru.',
            'access_token' => $token,
            'data_orang_tua' => $orangTua,
            'link_request' => [
                'id_link_request' => $linkRequest->id_link_request,
                'status'          => $linkRequest->status,
                'nama_anak'       => $siswa->nama,
                'nisn'            => $siswa->nisn,
            ]
        ], 201);
    }

    public function login(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email'    => 'required|email',
            'password' => 'required'
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        // Cari data berdasarkan email di tabel orang_tua
        $orangTua = OrangTua::where('email', $request->email)->first();

        // Verifikasi apakah orang tua ada dan passwordnya cocok
        if (! $orangTua || ! Hash::check($request->password, $orangTua->password)) {
            return response()->json([
                'message' => 'Email atau password salah'
            ], 401);
        }

        // Generate Token Sanctum untuk Orang Tua
        $token = $orangTua->createToken('auth_token')->plainTextToken;

        return response()->json([
            'message'        => 'Login berhasil',
            'access_token'   => $token,
            'data_orang_tua' => $orangTua
        ], 200);
    }
}
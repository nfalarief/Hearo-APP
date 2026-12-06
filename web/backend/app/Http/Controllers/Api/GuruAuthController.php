<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Guru;
use App\Models\ParentLinkRequest;
use App\Models\Siswa;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;

class GuruAuthController extends Controller
{
    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'nama'       => 'required|string|max:50',
            'nip'        => 'required|string|max:25|unique:guru,nip',
            'no_telepon' => 'required|string|max:15',
            'email'      => 'required|email|max:50|unique:guru,email',
            'password'   => 'required|string|min:8',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $guru = Guru::create([
            ...$validator->validated(),
            'password' => Hash::make($request->password),
            'role'     => 'guru',
        ]);

        return response()->json([
            'message'      => 'Registrasi guru berhasil',
            'access_token' => $guru->createToken('auth_token')->plainTextToken,
            'data'         => $guru,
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

        $guru = Guru::where('email', $request->email)->first();

        if (! $guru || ! Hash::check($request->password, $guru->password)) {
            return response()->json([
                'message' => 'Email atau password salah'
            ], 401);
        }

        $token = $guru->createToken('auth_token')->plainTextToken;

        return response()->json([
            'message'      => 'Login berhasil',
            'access_token' => $token,
            'data'         => $guru
        ], 200);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Logout berhasil'
        ], 200);
    }

    /**
     * Daftar permintaan penghubungan anak (untuk persetujuan guru).
     */
    public function linkRequests(Request $request)
    {
        if (! $request->user() instanceof Guru) {
            return response()->json([
                'message' => 'Hanya akun guru yang dapat mengakses fitur ini.'
            ], 403);
        }

        $requests = ParentLinkRequest::with([
            'orangTua:orang_tua.id_orang_tua,nama,email,no_telepon',
            'siswa:siswa.id_siswa,nisn,nama,kelas',
        ])
            ->orderByRaw("CASE WHEN status = 'pending' THEN 0 ELSE 1 END")
            ->orderByDesc('created_at')
            ->get();

        return response()->json([
            'message' => 'Daftar permintaan penghubungan anak',
            'data'    => $requests
        ], 200);
    }

    /**
     * Guru menyetujui permintaan -> anak resmi terhubung ke orang tua.
     */
    public function approveLinkRequest(Request $request, $id)
    {
        if (! $request->user() instanceof Guru) {
            return response()->json([
                'message' => 'Hanya akun guru yang dapat mengakses fitur ini.'
            ], 403);
        }

        $linkRequest = ParentLinkRequest::findOrFail($id);

        if ($linkRequest->status === 'approved') {
            return response()->json([
                'message' => 'Permintaan ini sudah disetujui sebelumnya.'
            ], 409);
        }

        $linkRequest->update(['status' => 'approved']);

        // Hubungkan siswa ke orang tua (1 siswa 1 orang tua saat ini)
        Siswa::where('id_siswa', $linkRequest->id_siswa)
            ->update(['id_orang_tua' => $linkRequest->id_orang_tua]);

        return response()->json([
            'message' => 'Permintaan disetujui. Anak kini terhubung dengan orang tua.',
            'data'    => $linkRequest->load([
                'orangTua:orang_tua.id_orang_tua,nama,email',
                'siswa:siswa.id_siswa,nisn,nama,kelas',
            ])
        ], 200);
    }

    /**
     * Guru menolak permintaan penghubungan.
     */
    public function rejectLinkRequest(Request $request, $id)
    {
        if (! $request->user() instanceof Guru) {
            return response()->json([
                'message' => 'Hanya akun guru yang dapat mengakses fitur ini.'
            ], 403);
        }

        $linkRequest = ParentLinkRequest::findOrFail($id);

        $linkRequest->update(['status' => 'rejected']);

        // Lepaskan koneksi jika sebelumnya pernah terhubung
        Siswa::where('id_siswa', $linkRequest->id_siswa)
            ->where('id_orang_tua', $linkRequest->id_orang_tua)
            ->update(['id_orang_tua' => null]);

        return response()->json([
            'message' => 'Permintaan ditolak.',
            'data'    => $linkRequest
        ], 200);
    }
}

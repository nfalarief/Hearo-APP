<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Guru;
use App\Models\OrangTua;
use App\Models\Siswa; // Pastikan Model Siswa di-import
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;

class AuthController extends Controller
{
    public function register(Request $request)
    {
        // 1. Validasi Input
        $validator = Validator::make($request->all(), [
            'nama'       => 'required|string|max:50',
            'nisn'       => 'required|string|max:25|unique:siswa,nisn',
            'kelas'      => 'nullable|string|max:20',
            'no_telepon' => 'required|string|max:15',
            'email'      => 'required|email|max:50|unique:siswa,email',
            'password'   => 'required|string|min:8',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        // 2. Buat Akun Siswa
        $siswa = Siswa::create([
            'nama'       => $request->nama,
            'nisn'       => $request->nisn,
            'kelas'      => $request->input('kelas'),
            'no_telepon' => $request->no_telepon,
            'email'      => $request->email,
            'password'   => Hash::make($request->password),
            'role'       => 'siswa',
        ]);

        // 3. Generate Token Sanctum
        $token = $siswa->createToken('auth_token')->plainTextToken;

        return response()->json([
            'message'      => 'Registrasi berhasil',
            'access_token' => $token,
            'data'         => $siswa
        ], 201);
    }

    /**
     * Login terpadu: satu form untuk Siswa, Guru, dan Orang Tua.
     * Peran dideteksi dari tabel tempat pasangan email + password cocok.
     */
    public function login(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email'    => 'required|email',
            'password' => 'required'
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $email = $request->email;
        $password = $request->password;

        // Urutan pengecekan: siswa -> guru -> orang tua.
        // Kalau suatu email ada di lebih dari satu tabel, yang dipakai adalah
        // akun pertama yang password-nya cocok.
        $daftarAkun = [
            ['model' => Siswa::class,    'role' => 'siswa'],
            ['model' => Guru::class,     'role' => 'guru'],
            ['model' => OrangTua::class, 'role' => 'orang tua'],
        ];

        $user = null;
        $role = null;

        foreach ($daftarAkun as $akun) {
            $kandidat = $akun['model']::where('email', $email)->first();

            if ($kandidat && Hash::check($password, $kandidat->password)) {
                $user = $kandidat;
                $role = $akun['role'];
                break;
            }
        }

        if (! $user) {
            return response()->json([
                'message' => 'Email atau password salah'
            ], 401);
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        // Pastikan frontend selalu menerima role yang konsisten, meskipun
        // kolom role di database kosong atau formatnya berbeda.
        $data = $user->toArray();
        $data['role'] = $role;

        return response()->json([
            'message'      => 'Login berhasil',
            'access_token' => $token,
            'data'         => $data
        ], 200);
    }

    public function logout(Request $request)
    {
        // Hapus token yang sedang aktif
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Logout berhasil'
        ], 200);
    }

    public function updateProfile(Request $request)
    {
        $user = $request->user();

        if ($user instanceof Siswa) {
            // Update profil Siswa
            $validator = Validator::make($request->all(), [
                'nama'       => 'required|string|max:50',
                'email'      => 'required|email|max:50|unique:siswa,email,' . $user->id_siswa . ',id_siswa',
                'no_telepon' => 'required|string|max:15',
                'kelas'      => 'nullable|string|max:20',
            ]);

            if ($validator->fails()) {
                return response()->json($validator->errors(), 422);
            }

            $user->update($validator->validated());
        } elseif ($user instanceof \App\Models\Guru) {
            // Update profil Guru
            $validator = Validator::make($request->all(), [
                'nama'       => 'required|string|max:50',
                'email'      => 'required|email|max:50|unique:guru,email,' . $user->id_guru . ',id_guru',
                'no_telepon' => 'required|string|max:15',
            ]);

            if ($validator->fails()) {
                return response()->json($validator->errors(), 422);
            }

            $user->update($validator->validated());
        } else {
            // Update profil Orang Tua
            $validator = Validator::make($request->all(), [
                'nama'       => 'required|string|max:50',
                'email'      => 'required|email|max:50|unique:orang_tua,email,' . $user->id_orang_tua . ',id_orang_tua',
                'no_telepon' => 'required|string|max:15',
            ]);

            if ($validator->fails()) {
                return response()->json($validator->errors(), 422);
            }

            $user->update($validator->validated());
        }

        return response()->json([
            'message' => 'Profil berhasil diperbarui',
            'data'    => $user
        ], 200);
    }

    public function updatePassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'current_password' => 'required|string',
            'new_password'     => 'required|string|min:8|max:50',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $user = $request->user();
        if (! Hash::check($request->current_password, $user->password)) {
            return response()->json([
                'message' => 'Kata sandi saat ini tidak sesuai.',
            ], 422);
        }

        $user->update([
            'password' => Hash::make($request->new_password),
        ]);

        return response()->json([
            'message' => 'Kata sandi berhasil diperbarui.',
        ], 200);
    }
}
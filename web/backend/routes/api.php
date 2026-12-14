<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

// --- IMPORT CONTROLLERS ---
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\PasswordResetController;
use App\Http\Controllers\Api\TranslateController;
use App\Http\Controllers\Api\HistoryController;
use App\Http\Controllers\Api\FavoriteController;
use App\Http\Controllers\Api\FeedbackController;
use App\Http\Controllers\Api\OrangTuaAuthController;
use App\Http\Controllers\Api\GuruAuthController;
use App\Http\Controllers\Api\AnakController;
use App\Http\Controllers\Api\KuisController;
use App\Http\Controllers\Api\RiwayatBelajarController;
use App\Http\Controllers\Api\MateriController;
use App\Http\Controllers\Api\KamusController;
use App\Http\Controllers\Api\ValidasiSpokController; // <-- Ini yang tadinya kurang
use App\Http\Controllers\Api\KelasController;

// ==========================================
// PUBLIC ROUTES (Bisa diakses tanpa Token)
// ==========================================

// Auth Umum
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::post('/password/otp', [PasswordResetController::class, 'sendOtp']);
Route::post('/password/otp/verify', [PasswordResetController::class, 'resetPassword']);

// Auth Orang Tua
Route::post('/orang-tua/register', [OrangTuaAuthController::class, 'register']);
Route::post('/orang-tua/login', [OrangTuaAuthController::class, 'login']);

// Auth Guru
Route::post('/guru/register', [GuruAuthController::class, 'register']);
Route::post('/guru/login', [GuruAuthController::class, 'login']);


// ==========================================
// PROTECTED ROUTES (Wajib Bearer Token)
// ==========================================
Route::middleware('auth:sanctum')->group(function () {
    
    // Auth Umum (Logout, Ambil Data Diri & Update Profil)
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::put('/profil', [AuthController::class, 'updateProfile']);
    Route::put('/password', [AuthController::class, 'updatePassword']);
    Route::get('/user', function (Request $request) { 
        return $request->user(); 
    });

    // Profil Orang Tua (Beserta data anak/siswa yang terhubung)
    Route::get('/orang-tua/profil', function (Request $request) {
        return $request->user()->load('siswa'); 
    });

    // Daftar orang tua terhubung untuk akun Siswa
    Route::get('/siswa/orang-tua', function (Request $request) {
        $siswa = $request->user();

        return response()->json([
            'message' => 'Daftar orang tua terhubung',
            'data'    => $siswa->orangTua ? [$siswa->orangTua] : []
        ], 200);
    });

    // --- Manajemen Anak (Orang Tua) ---
    Route::get('/orang-tua/anak', [AnakController::class, 'index']);
    Route::post('/orang-tua/anak', [AnakController::class, 'store']);

    // --- Persetujuan Penghubungan Anak (Guru) ---
    Route::get('/guru/link-requests', [GuruAuthController::class, 'linkRequests']);
    Route::post('/guru/link-requests/{id}/approve', [GuruAuthController::class, 'approveLinkRequest']);
    Route::post('/guru/link-requests/{id}/reject', [GuruAuthController::class, 'rejectLinkRequest']);

    // --- Feature Endpoints ---
    Route::post('/translate', [TranslateController::class, 'translate']);
    
    Route::get('/histories', [HistoryController::class, 'index']);
    Route::delete('/histories/{id}', [HistoryController::class, 'destroy']);

    Route::get('/favorites', [FavoriteController::class, 'index']);
    Route::post('/favorites', [FavoriteController::class, 'store']);
    Route::delete('/favorites/{id}', [FavoriteController::class, 'destroy']);

    // --- Konten Edukasi & Kamus ---
    Route::get('/kelas', [KelasController::class, 'index']);
    Route::post('/kelas', [KelasController::class, 'store']);
    Route::post('/kelas/join', [KelasController::class, 'join']);
    Route::post('/kelas/{id}/guru', [KelasController::class, 'addTeacher']);

    Route::get('/materi', [MateriController::class, 'index']);
    Route::get('/materi/{id}', [MateriController::class, 'show']);
    Route::get('/materi/{id}/file', [MateriController::class, 'file']);
    Route::post('/materi', [MateriController::class, 'store']);
    Route::put('/materi/{id}', [MateriController::class, 'update']);
    Route::delete('/materi/{id}', [MateriController::class, 'destroy']);
    Route::get('/kamus', [KamusController::class, 'index']);

    // --- Manajemen Kuis (Guru) ---
    Route::get('/kuis', [KuisController::class, 'index']);
    Route::post('/kuis', [KuisController::class, 'store']);
    Route::delete('/kuis/{id}', [KuisController::class, 'destroy']);

    // --- Latihan Validasi SPOK ---
    Route::post('/spok/refine', [ValidasiSpokController::class, 'refine'])->middleware('throttle:20,1');
    Route::post('/validasi-spok', [ValidasiSpokController::class, 'store'])->middleware('throttle:20,1');
    Route::get('/validasi-spok/riwayat', [ValidasiSpokController::class, 'riwayat']);

    // --- Riwayat Belajar (hasil kuis) ---
    Route::get('/riwayat-belajar', [RiwayatBelajarController::class, 'index']);
    Route::post('/riwayat-belajar', [RiwayatBelajarController::class, 'store']);
    Route::get('/orang-tua/anak/riwayat', [RiwayatBelajarController::class, 'riwayatAnak']);
    Route::get('/guru/riwayat-murid', [RiwayatBelajarController::class, 'riwayatMurid']);
});
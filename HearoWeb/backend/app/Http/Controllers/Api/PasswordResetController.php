<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Mail\PasswordResetOtpMail;
use App\Models\Guru;
use App\Models\OrangTua;
use App\Models\PasswordResetOtp;
use App\Models\Siswa;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;
use Throwable;

class PasswordResetController extends Controller
{
    private const OTP_LIFETIME_MINUTES = 10;

    public function sendOtp(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|email|max:255',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'message' => 'Masukkan alamat email yang valid.',
                'errors' => $validator->errors(),
            ], 422);
        }

        if (! $this->smtpIsConfigured()) {
            return response()->json([
                'message' => 'Pengiriman email belum dikonfigurasi. Hubungi administrator untuk mengatur SMTP Gmail.',
            ], 503);
        }

        $email = Str::lower(trim($request->string('email')->toString()));
        $rateLimitKey = $this->rateLimitKey('password-reset-request', $email, $request);

        if (RateLimiter::tooManyAttempts($rateLimitKey, 3)) {
            return response()->json([
                'message' => 'Terlalu banyak permintaan kode. Coba lagi beberapa saat.',
            ], 429);
        }
        RateLimiter::hit($rateLimitKey, self::OTP_LIFETIME_MINUTES * 60);

        $account = $this->findAccount($email);
        if (! $account) {
            return $this->genericRequestResponse();
        }

        $otp = (string) random_int(100000, 999999);
        $otpHash = Hash::make($otp);
        $resetOtp = PasswordResetOtp::updateOrCreate(
            ['email' => $email],
            [
                'otp_hash' => $otpHash,
                'expires_at' => now()->addMinutes(self::OTP_LIFETIME_MINUTES),
                'attempts' => 0,
            ]
        );

        try {
            Mail::to($account->email)->send(new PasswordResetOtpMail($otp));
        } catch (Throwable $exception) {
            PasswordResetOtp::where('email', $email)
                ->where('otp_hash', $otpHash)
                ->delete();
            Log::error('Password reset OTP email delivery failed.', [
                'exception' => $exception::class,
            ]);

            return response()->json([
                'message' => 'Email OTP gagal dikirim. Periksa konfigurasi SMTP Gmail lalu coba lagi.',
            ], 502);
        }

        return $this->genericRequestResponse();
    }

    public function resetPassword(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|email|max:255',
            'otp' => 'required|digits:6',
            'password' => 'required|string|min:8|max:50|confirmed',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'message' => 'Periksa kembali kode OTP dan kata sandi baru.',
                'errors' => $validator->errors(),
            ], 422);
        }

        $email = Str::lower(trim($request->string('email')->toString()));
        $rateLimitKey = $this->rateLimitKey('password-reset-verify', $email, $request);

        if (RateLimiter::tooManyAttempts($rateLimitKey, 10)) {
            return response()->json([
                'message' => 'Terlalu banyak percobaan. Minta kode OTP baru untuk melanjutkan.',
            ], 429);
        }
        RateLimiter::hit($rateLimitKey, self::OTP_LIFETIME_MINUTES * 60);

        $resetOtp = PasswordResetOtp::where('email', $email)->first();
        if (! $resetOtp || $resetOtp->expires_at->isPast()) {
            if ($resetOtp) {
                $resetOtp->delete();
            }

            return response()->json([
                'message' => 'Kode OTP tidak valid atau sudah kedaluwarsa. Minta kode baru.',
            ], 422);
        }

        if ($resetOtp->attempts >= 5) {
            return response()->json([
                'message' => 'Batas percobaan kode tercapai. Minta kode OTP baru.',
            ], 429);
        }

        if (! Hash::check($request->input('otp'), $resetOtp->otp_hash)) {
            $resetOtp->increment('attempts');

            return response()->json([
                'message' => 'Kode OTP tidak valid atau sudah kedaluwarsa.',
            ], 422);
        }

        $account = $this->findAccount($email);
        if (! $account) {
            $resetOtp->delete();

            return response()->json([
                'message' => 'Kode OTP tidak valid atau sudah kedaluwarsa.',
            ], 422);
        }

        DB::transaction(function () use ($account, $request, $resetOtp): void {
            $account->forceFill([
                'password' => Hash::make($request->input('password')),
            ])->save();
            $resetOtp->delete();
        });

        RateLimiter::clear($rateLimitKey);

        return response()->json([
            'message' => 'Kata sandi berhasil diubah. Silakan masuk dengan kata sandi baru.',
        ]);
    }

    private function findAccount(string $email): Siswa|Guru|OrangTua|null
    {
        foreach ([Siswa::class, Guru::class, OrangTua::class] as $model) {
            $account = $model::whereRaw('LOWER(email) = ?', [$email])->first();
            if ($account) {
                return $account;
            }
        }

        return null;
    }

    private function smtpIsConfigured(): bool
    {
        return config('mail.default') === 'smtp'
            && filled(config('mail.mailers.smtp.host'))
            && filled(config('mail.mailers.smtp.username'))
            && filled(config('mail.mailers.smtp.password'))
            && filled(config('mail.from.address'));
    }

    private function rateLimitKey(string $action, string $email, Request $request): string
    {
        return $action . ':' . hash('sha256', $email . '|' . $request->ip());
    }

    private function genericRequestResponse(): JsonResponse
    {
        return response()->json([
            'message' => 'Jika email terdaftar, kode OTP telah dikirim. Periksa kotak masuk atau folder spam.',
        ]);
    }
}

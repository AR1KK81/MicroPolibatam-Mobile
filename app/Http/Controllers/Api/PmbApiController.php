<?php

namespace App\Http\Controllers\Api;

use App\Enums\UserRole;
use App\Http\Controllers\Controller;
use App\Mail\PasswordResetOtpMail;
use App\Models\AuditLog;
use App\Models\ContactPerson;
use App\Models\Document;
use App\Models\Payment;
use App\Models\Registration;
use App\Models\Rekening;
use App\Models\Track;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use Throwable;

class PmbApiController extends Controller
{
    /**
     * GET /api/pmb/bootstrap — Return all 8 MySQL tables data for the Flutter mobile frontend.
     */
    public function bootstrap(): JsonResponse
    {
        return response()->json([
            'status' => 'ok',
            'users' => User::query()->with(['registration'])->orderBy('user_id')->get()->map(fn (User $u): array => [
                'user_id' => $u->user_id,
                'email' => $u->email,
                'name' => $u->registration?->full_name ?? ucfirst(strtok($u->email, '@') ?: 'User'),
                'role' => $u->role instanceof UserRole ? $u->role->value : (string) $u->role,
                'is_verified' => (bool) $u->is_verified,
            ]),
            'tracks' => Track::query()->orderBy('track_id')->get(),
            'rekenings' => Rekening::query()->orderBy('rekening_id')->get(),
            'contact_persons' => ContactPerson::query()->orderBy('cp_id')->get(),
            'registrations' => Registration::query()
                ->with(['user', 'track', 'documents', 'payment.rekening'])
                ->orderByDesc('registration_id')
                ->get()
                ->map(fn (Registration $r): array => [
                    'registration_id' => $r->registration_id,
                    'reg_code' => $r->registrationCode(),
                    'user_id' => $r->user_id,
                    'email' => $r->user?->email,
                    'track_id' => $r->track_id,
                    'department_name' => $r->track?->department_name ?? 'Teknik Informatika',
                    'study_program_name' => $r->track?->study_program_name ?? 'TRPL',
                    'track_name' => $r->track?->track_name ?? 'Microcredential',
                    'nik' => $r->readableNik(),
                    'full_name' => $r->full_name,
                    'birth_place' => $r->birth_place,
                    'birth_date' => $r->birth_date?->format('Y-m-d'),
                    'origin_school' => $r->origin_school,
                    'address' => $r->address,
                    'status' => $r->status,
                    'admin_verification_notes' => $r->admin_verification_notes,
                    'documents' => $r->documents,
                    'payment' => $r->payment,
                ]),
            'payments' => Payment::query()->with(['registration.track', 'rekening'])->orderByDesc('payment_id')->get(),
            'audit_logs' => AuditLog::query()->orderByDesc('audit_id')->limit(50)->get(),
        ]);
    }

    /**
     * POST /api/pmb/login — Unified 1-door login for all 4 roles from Flutter app.
     */
    public function login(Request $request): JsonResponse
    {
        $email = trim(strtolower((string) $request->input('email', '')));
        $password = (string) $request->input('password', '');

        /** @var User|null $user */
        $user = User::query()->with(['registration'])->where('email', $email)->first();

        if ($user === null || ! Hash::check($password, (string) $user->getAuthPassword())) {
            return response()->json([
                'status' => 'error',
                'message' => 'Email akun atau kata sandi yang Anda masukkan salah.',
            ], 401);
        }

        $roleValue = $user->role instanceof UserRole ? $user->role->value : (string) $user->role;

        AuditLog::record($user->email, 'LOGIN_MOBILE', 'Flutter App', 'Berhasil login sebagai ' . $roleValue);

        return response()->json([
            'status' => 'ok',
            'user' => [
                'user_id' => $user->user_id,
                'email' => $user->email,
                'name' => $user->registration?->full_name ?? ucfirst(strtok($user->email, '@') ?: 'User'),
                'role' => $roleValue,
                'is_verified' => (bool) $user->is_verified,
            ],
        ]);
    }

    /**
     * POST /api/pmb/register/send-otp — Send 6-digit registration OTP to applicant's Gmail.
     */
    public function sendRegisterOtp(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'email' => ['required', 'string', 'email', 'max:150', 'unique:users,email'],
            'password' => ['required', 'string', 'min:6'],
        ], [
            'email.required' => 'Alamat Gmail / Email aktif wajib diisi.',
            'email.email' => 'Format alamat email tidak valid.',
            'email.unique' => 'Email ini sudah terdaftar. Silakan langsung masuk di halaman Login.',
            'password.required' => 'Kata sandi akun wajib dibuat.',
            'password.min' => 'Kata sandi minimal 6 karakter.',
        ]);

        $email = trim(strtolower((string) $validated['email']));
        $password = (string) $validated['password'];
        $cacheKey = 'register_maba_otp_' . sha1($email);

        // Cegah duplikasi / penimpaan OTP aktif dalam masa tunggu 60 detik
        $existing = Cache::get($cacheKey);
        if (is_array($existing) && isset($existing['sent_at'])) {
            $elapsed = now()->timestamp - (int) $existing['sent_at'];
            if ($elapsed < 60) {
                $remaining = 60 - $elapsed;

                return response()->json([
                    'status' => 'error',
                    'message' => "Kode OTP sebelumnya masih aktif. Mohon tunggu {$remaining} detik sebelum mengirim ulang.",
                    'retry_after' => $remaining,
                ], 429);
            }
        }

        $otpCode = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);

        if (in_array((string) config('mail.default'), ['log', 'array'], true)) {
            return response()->json([
                'status' => 'error',
                'message' => 'Layanan pengiriman email OTP sedang tidak tersedia. Silakan hubungi Helpdesk PMB.',
            ], 422);
        }

        $expiresAt = now()->addMinutes(10);
        Cache::put($cacheKey, [
            'email' => $email,
            'password_hash' => Hash::make($password),
            'otp_hash' => Hash::make($otpCode),
            'sent_at' => now()->timestamp,
            'expires_at' => $expiresAt->timestamp,
            'attempts' => 0,
        ], $expiresAt);

        try {
            Mail::to($email)->send(new PasswordResetOtpMail(
                otpCode: $otpCode,
                recipientEmail: $email,
                expiresInMinutes: 10,
            ));
        } catch (Throwable $e) {
            Cache::forget($cacheKey);
            report($e);

            return response()->json([
                'status' => 'error',
                'message' => 'Gagal mengirim kode OTP ke email Anda. Pastikan alamat email aktif atau hubungi Helpdesk PMB.',
            ], 500);
        }

        AuditLog::record($email, 'REGISTER_OTP_SENT', 'Flutter App', 'Kode verifikasi OTP dikirim ke Gmail (berlaku 10 menit)');

        return response()->json([
            'status' => 'ok',
            'message' => "Kode OTP 6 digit telah dikirim langsung ke inbox Gmail {$email} (berlaku 10 menit).",
            'expires_in_seconds' => 600,
        ]);
    }

    /**
     * POST /api/pmb/register/verify — Verify 6-digit OTP and create Maba user in MySQL (anti-duplication).
     */
    public function verifyRegisterOtp(Request $request): JsonResponse
    {
        $email = trim(strtolower((string) $request->input('email', '')));
        $otp = preg_replace('/\D+/', '', (string) $request->input('otp', '')) ?? '';
        $cacheKey = 'register_maba_otp_' . sha1($email);
        $cached = Cache::get($cacheKey);

        if (! is_array($cached) || (isset($cached['expires_at']) && now()->timestamp > (int) $cached['expires_at'])) {
            return response()->json([
                'status' => 'error',
                'message' => 'Kode OTP sudah kedaluwarsa (melewati batas 10 menit). Silakan kirim ulang kode OTP.',
            ], 422);
        }

        if (strlen($otp) !== 6 || ! Hash::check($otp, (string) $cached['otp_hash'])) {
            return response()->json([
                'status' => 'error',
                'message' => 'Kode OTP yang Anda masukkan tidak sesuai. Periksa kembali 6 digit kode terbaru di inbox Gmail Anda.',
            ], 422);
        }

        $user = DB::transaction(function () use ($email, $cached): ?User {
            if (User::query()->where('email', $email)->lockForUpdate()->exists()) {
                return null;
            }

            return User::query()->create([
                'email' => $email,
                'password_hash' => $cached['password_hash'],
                'role' => UserRole::Maba,
                'is_verified' => true,
            ]);
        });

        if ($user === null) {
            return response()->json([
                'status' => 'error',
                'message' => 'Email ini sudah terdaftar. Silakan langsung masuk di halaman Login.',
            ], 422);
        }

        Cache::forget($cacheKey);
        AuditLog::record($email, 'REGISTER_MABA', 'Flutter App', 'Akun Maba baru berhasil diverifikasi via OTP');

        return response()->json([
            'status' => 'ok',
            'user_id' => $user->user_id,
            'email' => $user->email,
        ]);
    }

    /**
     * POST /api/pmb/forgot-password/send-otp — Send 6-digit password reset OTP to Gmail.
     */
    public function sendForgotOtp(Request $request): JsonResponse
    {
        $email = trim(strtolower((string) $request->input('email', '')));
        $user = User::query()->where('email', $email)->first();

        if ($user === null) {
            return response()->json([
                'status' => 'error',
                'message' => 'Email tidak ditemukan di database PMB Polibatam.',
            ], 404);
        }

        $otpCode = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);

        if (in_array((string) config('mail.default'), ['log', 'array'], true)) {
            return response()->json([
                'status' => 'error',
                'message' => 'Layanan pengiriman email OTP sedang tidak tersedia. Silakan hubungi Helpdesk PMB.',
            ], 422);
        }

        try {
            Mail::to($email)->send(new PasswordResetOtpMail(
                otpCode: $otpCode,
                recipientEmail: $email,
                expiresInMinutes: 10,
            ));
        } catch (Throwable $e) {
            report($e);

            return response()->json([
                'status' => 'error',
                'message' => 'Gagal mengirim kode OTP pemulihan ke email Anda. Silakan hubungi Helpdesk PMB.',
            ], 500);
        }

        Cache::put('pmb_api_forgot_otp_' . sha1($email), [
            'email' => $email,
            'otp_hash' => Hash::make($otpCode),
        ], now()->addMinutes(10));

        AuditLog::record($email, 'FORGOT_OTP_SENT', 'Flutter App', 'Kode OTP pemulihan sandi dikirim ke Gmail');

        return response()->json([
            'status' => 'ok',
            'message' => "Kode OTP pemulihan 6 digit telah dikirim ke Gmail {$email}.",
        ]);
    }

    /**
     * POST /api/pmb/forgot-password/reset — Verify OTP and update password in MySQL.
     */
    public function resetForgotPassword(Request $request): JsonResponse
    {
        $email = trim(strtolower((string) $request->input('email', '')));
        $otp = preg_replace('/\D+/', '', (string) $request->input('otp', '')) ?? '';
        $newPassword = (string) $request->input('password', '');

        $cacheKey = 'pmb_api_forgot_otp_' . sha1($email);
        $cached = Cache::get($cacheKey);

        if (! is_array($cached) || strlen($otp) !== 6 || ! Hash::check($otp, (string) $cached['otp_hash'])) {
            return response()->json([
                'status' => 'error',
                'message' => 'Kode OTP salah atau sudah kedaluwarsa.',
            ], 422);
        }

        if (strlen($newPassword) < 8) {
            return response()->json([
                'status' => 'error',
                'message' => 'Kata sandi baru minimal 8 karakter.',
            ], 422);
        }

        $user = User::query()->where('email', $email)->first();
        if ($user === null) {
            return response()->json(['status' => 'error', 'message' => 'Akun tidak ditemukan.'], 404);
        }

        $user->update(['password_hash' => Hash::make($newPassword)]);
        Cache::forget($cacheKey);
        AuditLog::record($email, 'RESET_PASSWORD_OTP', 'Flutter App', 'Kata sandi berhasil diperbarui via OTP Gmail');

        return response()->json([
            'status' => 'ok',
            'message' => 'Kata sandi berhasil diperbarui.',
        ]);
    }
}

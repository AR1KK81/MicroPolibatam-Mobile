<?php

namespace App\Http\Controllers\Api;

use App\Enums\UserRole;
use App\Http\Controllers\Controller;
use App\Mail\PasswordResetOtpMail;
use App\Mail\RegistrationVerifiedMail;
use App\Models\AuditLog;
use App\Models\ContactPerson;
use App\Models\Document;
use App\Models\Payment;
use App\Models\Registration;
use App\Models\Rekening;
use App\Models\Track;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Throwable;

class PmbApiController extends Controller
{
    /**
     * GET /api/pmb/bootstrap — Return all 8 MySQL tables data for the Flutter mobile frontend.
     */
    public function bootstrap(): JsonResponse
    {
        $rekenings = Rekening::query()->orderBy('rekening_id')->get();
        $firstActiveRekeningId = $rekenings->firstWhere('is_active', true)?->rekening_id
            ?? $rekenings->first()?->rekening_id;

        return response()->json([
            'status' => 'ok',
            'users' => User::query()->with(['registration'])->orderBy('user_id')->get()->map(fn (User $u): array => [
                'user_id' => $u->user_id,
                'email' => $u->email,
                'name' => $u->registration?->full_name ?? ucfirst(strtok($u->email, '@') ?: 'User'),
                'role' => $u->role instanceof UserRole ? $u->role->value : (string) $u->role,
                'is_verified' => (bool) $u->is_verified,
            ]),
            'tracks' => Track::query()->orderBy('track_id')->get()->map(fn (Track $t): array => [
                'track_id' => $t->track_id,
                'department_name' => $t->department_name,
                'study_program_name' => $t->study_program_name,
                'track_name' => $t->track_name,
                'is_active' => (bool) $t->is_active,
            ]),
            'rekenings' => $rekenings->map(fn (Rekening $r): array => [
                'rekening_id' => $r->rekening_id,
                'bank_name' => $r->bank_name,
                'account_number' => $r->account_number,
                'account_name' => $r->account_name,
                'nominal_biaya' => (float) $r->nominal_biaya,
                'is_main' => $r->rekening_id === $firstActiveRekeningId,
                'is_active' => (bool) $r->is_active,
            ]),
            'contact_persons' => ContactPerson::query()->orderBy('cp_id')->get()->map(fn (ContactPerson $c): array => [
                'cp_id' => $c->cp_id,
                'name' => $c->name,
                'role_label' => $c->role_label ?? 'Umum',
                'phone' => $c->phone ?? '',
                'email' => $c->email ?? '',
                'is_active' => (bool) $c->is_active,
            ]),
            'registrations' => Registration::query()
                ->with(['user', 'track'])
                ->orderBy('registration_id')
                ->get()
                ->map(fn (Registration $r): array => [
                    'registration_id' => $r->registration_id,
                    'reg_code' => $r->registrationCode(),
                    'user_id' => $r->user_id,
                    'email' => $r->user?->email,
                    'track_id' => $r->track_id,
                    'nik' => $r->readableNik(),
                    'full_name' => $r->full_name,
                    'birth_place' => $r->birth_place ?? 'Batam',
                    'birth_date' => $r->birth_date?->format('d/m/Y') ?? '12/05/2006',
                    'origin_school' => $r->origin_school ?? '',
                    'address' => $r->address ?? '',
                    'status' => $r->status ?? 'menunggu_verifikasi',
                    'admin_verification_notes' => $r->admin_verification_notes,
                    'updated_at' => $r->updated_at?->format('d M Y, H:i') ?? 'Baru saja',
                ]),
            'documents' => Document::query()->orderBy('document_id')->get()->map(fn (Document $d): array => [
                'document_id' => $d->document_id,
                'registration_id' => $d->registration_id,
                'doc_type' => $d->doc_type,
                'file_path' => basename((string) $d->file_path),
                'status_verifikasi_admin' => $d->status_verifikasi_admin ?? 'menunggu',
                'admin_revision_notes' => $d->admin_revision_notes,
                'uploaded_at' => $d->uploaded_at?->format('d M Y') ?? 'Baru saja',
            ]),
            'payments' => Payment::query()->orderBy('payment_id')->get()->map(fn (Payment $p): array => [
                'payment_id' => $p->payment_id,
                'registration_id' => $p->registration_id,
                'rekening_id' => $p->rekening_id,
                'amount' => (float) $p->amount,
                'proof_file_path' => basename((string) $p->proof_file_path),
                'status_pembayaran' => $p->status_pembayaran ?? 'menunggu',
                'finance_notes' => $p->finance_notes,
                'payment_date' => $p->payment_date?->format('d M Y, H:i') ?? 'Baru saja',
            ]),
            'audit_logs' => AuditLog::query()->orderByDesc('audit_id')->limit(50)->get()->map(fn (AuditLog $a): array => [
                'audit_id' => $a->audit_id,
                'actor' => $a->actor,
                'action' => $a->action,
                'object' => $a->object,
                'result' => $a->result,
                'timestamp' => $a->timestamp?->format('d M, H:i') ?? 'Baru saja',
            ]),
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

    /**
     * POST /api/pmb/account/change-password — Update logged-in user's password in MySQL.
     */
    public function changePassword(Request $request): JsonResponse
    {
        $userId = (int) $request->input('user_id', 0);
        $currentPassword = (string) $request->input('current_password', '');
        $newPassword = (string) $request->input('new_password', '');

        $user = User::query()->find($userId);
        if ($user === null) {
            return response()->json(['status' => 'error', 'message' => 'Akun tidak ditemukan.'], 404);
        }

        if (! Hash::check($currentPassword, (string) $user->getAuthPassword())) {
            return response()->json(['status' => 'error', 'message' => 'Kata sandi saat ini tidak sesuai.'], 422);
        }

        if (strlen($newPassword) < 8) {
            return response()->json(['status' => 'error', 'message' => 'Kata sandi baru minimal 8 karakter.'], 422);
        }

        $user->update(['password_hash' => Hash::make($newPassword)]);
        AuditLog::record($user->email, 'CHANGE_PASSWORD', 'Profil Akun', 'Memperbarui kata sandi akun dari Flutter');

        return response()->json(['status' => 'ok', 'message' => 'Kata sandi berhasil diperbarui.']);
    }

    /**
     * POST /api/pmb/maba/biodata — Upsert applicant biodata in MySQL `registrations` table.
     */
    public function saveMabaBiodata(Request $request): JsonResponse
    {
        $userId = (int) $request->input('user_id', 0);
        $user = User::query()->find($userId);
        if ($user === null) {
            return response()->json(['status' => 'error', 'message' => 'User tidak ditemukan.'], 404);
        }

        $trackId = (int) $request->input('track_id', 0);
        if ($trackId <= 0 || ! Track::query()->where('track_id', $trackId)->exists()) {
            $trackId = (int) (Track::query()->value('track_id') ?? 1);
        }

        $rawDate = trim((string) $request->input('birth_date', '2006-05-12'));
        $parsedDate = '2006-05-12';
        try {
            if (preg_match('/^\d{2}\/\d{2}\/\d{4}$/', $rawDate) === 1) {
                $parsedDate = Carbon::createFromFormat('d/m/Y', $rawDate)->format('Y-m-d');
            } elseif ($rawDate !== '') {
                $parsedDate = Carbon::parse($rawDate)->format('Y-m-d');
            }
        } catch (Throwable) {
            $parsedDate = '2006-05-12';
        }

        $nik = preg_replace('/\D+/', '', (string) $request->input('nik', '')) ?? '';
        if ($nik === '') {
            $nik = '217104120506' . str_pad((string) $userId, 4, '0', STR_PAD_LEFT);
        }

        $registration = Registration::query()->updateOrCreate(
            ['user_id' => $user->user_id],
            [
                'track_id' => $trackId,
                'nik_encrypted' => $nik,
                'full_name' => trim((string) $request->input('full_name', 'Calon Mahasiswa')),
                'birth_place' => trim((string) $request->input('birth_place', 'Batam')),
                'birth_date' => $parsedDate,
                'origin_school' => trim((string) $request->input('origin_school', '')),
                'address' => trim((string) $request->input('address', '')),
                'status' => Registration::query()->where('user_id', $user->user_id)->value('status') ?? 'menunggu_verifikasi',
            ]
        );

        AuditLog::record($user->email, 'SAVE_BIODATA', $registration->registrationCode(), 'Menyimpan biodata peserta Maba ke MySQL');

        return response()->json([
            'status' => 'ok',
            'registration_id' => $registration->registration_id,
        ]);
    }

    /**
     * POST /api/pmb/maba/document — Upsert uploaded document metadata in MySQL `documents` table.
     */
    public function uploadMabaDocument(Request $request): JsonResponse
    {
        $userId = (int) $request->input('user_id', 0);
        $user = User::query()->find($userId);
        if ($user === null) {
            return response()->json(['status' => 'error', 'message' => 'User tidak ditemukan.'], 404);
        }

        $registration = Registration::query()->firstOrCreate(
            ['user_id' => $user->user_id],
            [
                'track_id' => (int) (Track::query()->value('track_id') ?? 1),
                'nik_encrypted' => '217104120506' . str_pad((string) $userId, 4, '0', STR_PAD_LEFT),
                'full_name' => ucfirst(strtok($user->email, '@') ?: 'Calon Mahasiswa'),
                'birth_place' => 'Batam',
                'birth_date' => '2006-05-12',
                'origin_school' => 'SMAN 1 Batam',
                'address' => 'Batam Centre, Kota Batam',
                'status' => 'menunggu_verifikasi',
            ]
        );

        $docType = in_array((string) $request->input('doc_type'), ['ktp', 'kk', 'ijazah'], true)
            ? (string) $request->input('doc_type')
            : 'ktp';

        $storedPath = 'dokumen/' . trim((string) $request->input('file_name', $docType . '_upload.pdf'));
        $logFileName = basename($storedPath);

        if ($request->hasFile('document_file')) {
            $request->validate([
                'document_file' => ['file', 'mimes:jpg,jpeg,png,pdf', 'max:2048'],
            ], [
                'document_file.mimes' => 'Format berkas harus JPG, PNG, atau PDF.',
                'document_file.max' => 'Ukuran berkas maksimal 2 MB.',
            ]);

            $file = $request->file('document_file');
            $logFileName = $file->getClientOriginalName();
            $cloudFileName = $docType . '_reg' . $registration->registration_id . '_' . Str::random(12) . '.' . $file->getClientOriginalExtension();
            $storedPath = 'dokumen/' . $cloudFileName;

            try {
                $uploaded = Storage::disk('s3')->putFileAs('dokumen', $file, $cloudFileName);
                if ($uploaded === false) {
                    throw new \RuntimeException('Upload S3 gagal.');
                }
                $storedPath = $uploaded;
            } catch (Throwable $e) {
                report($e);
                Storage::disk('local')->putFileAs('dokumen', $file, $cloudFileName);
            }
        }

        $doc = Document::query()->updateOrCreate(
            ['registration_id' => $registration->registration_id, 'doc_type' => $docType],
            [
                'file_path' => $storedPath,
                'status_verifikasi_admin' => 'menunggu',
                'admin_revision_notes' => null,
                'uploaded_at' => now(),
            ]
        );

        if ($registration->status === 'perlu_revisi') {
            $registration->update(['status' => 'menunggu_verifikasi']);
        }

        AuditLog::record($user->email, 'UPLOAD_DOKUMEN', strtoupper($docType) . ' (' . $registration->registrationCode() . ')', 'Unggah berkas ke Cloud: ' . $logFileName);

        return response()->json([
            'status' => 'ok',
            'document_id' => $doc->document_id,
            'file_path' => $storedPath,
        ]);
    }

    /**
     * POST /api/pmb/maba/payment — Upsert payment proof in MySQL `payments` table.
     */
    public function uploadMabaPayment(Request $request): JsonResponse
    {
        $userId = (int) $request->input('user_id', 0);
        $user = User::query()->find($userId);
        if ($user === null) {
            return response()->json(['status' => 'error', 'message' => 'User tidak ditemukan.'], 404);
        }

        $registration = Registration::query()->firstOrCreate(
            ['user_id' => $user->user_id],
            [
                'track_id' => (int) (Track::query()->value('track_id') ?? 1),
                'nik_encrypted' => '217104120506' . str_pad((string) $userId, 4, '0', STR_PAD_LEFT),
                'full_name' => ucfirst(strtok($user->email, '@') ?: 'Calon Mahasiswa'),
                'birth_place' => 'Batam',
                'birth_date' => '2006-05-12',
                'origin_school' => 'SMAN 1 Batam',
                'address' => 'Batam Centre, Kota Batam',
                'status' => 'menunggu_verifikasi',
            ]
        );

        $rekening = Rekening::query()->where('is_active', true)->orderBy('rekening_id')->first()
            ?? Rekening::query()->orderBy('rekening_id')->first();

        $storedPath = 'bukti_bayar/' . trim((string) $request->input('file_name', 'bukti_transfer_bni.jpg'));
        $logFileName = basename($storedPath);

        if ($request->hasFile('proof_file')) {
            $request->validate([
                'proof_file' => ['file', 'mimes:jpg,jpeg,png,pdf', 'max:2048'],
            ], [
                'proof_file.mimes' => 'Format bukti transfer harus JPG, PNG, atau PDF.',
                'proof_file.max' => 'Ukuran bukti transfer maksimal 2 MB.',
            ]);

            $file = $request->file('proof_file');
            $logFileName = $file->getClientOriginalName();
            $cloudFileName = 'bni_reg' . $registration->registration_id . '_' . Str::random(12) . '.' . $file->getClientOriginalExtension();
            $storedPath = 'bukti_bayar/' . $cloudFileName;

            try {
                $uploaded = Storage::disk('s3')->putFileAs('bukti_bayar', $file, $cloudFileName);
                if ($uploaded === false) {
                    throw new \RuntimeException('Upload bukti bayar S3 gagal.');
                }
                $storedPath = $uploaded;
            } catch (Throwable $e) {
                report($e);
                Storage::disk('local')->putFileAs('bukti_bayar', $file, $cloudFileName);
            }
        }

        $payment = Payment::query()->updateOrCreate(
            ['registration_id' => $registration->registration_id],
            [
                'rekening_id' => $rekening?->rekening_id ?? 1,
                'amount' => $rekening?->nominal_biaya ?? 200000,
                'proof_file_path' => $storedPath,
                'status_pembayaran' => 'menunggu',
                'finance_notes' => null,
                'payment_date' => now(),
            ]
        );

        AuditLog::record($user->email, 'UPLOAD_BUKTI_BNI', $registration->registrationCode(), 'Unggah bukti transfer ke Cloud: ' . $logFileName);

        return response()->json([
            'status' => 'ok',
            'payment_id' => $payment->payment_id,
            'file_path' => $storedPath,
        ]);
    }

    /**
     * GET /api/pmb/files/document/{documentId} — Return 5-minute Supabase Signed URL for authorized viewer.
     */
    public function previewDocument(Request $request, int $documentId): JsonResponse
    {
        $viewerId = (int) $request->query('user_id', 0);
        $viewer = User::query()->find($viewerId);
        $document = Document::query()->with('registration')->find($documentId);

        if ($document === null) {
            return response()->json(['status' => 'error', 'message' => 'Dokumen tidak ditemukan.'], 404);
        }

        $isOwner = $viewer !== null && $document->registration?->user_id === $viewer->user_id;
        $isAllowedRole = $viewer !== null && in_array($viewer->role, [UserRole::Admin, UserRole::SuperAdmin], true);

        if (! $isOwner && ! $isAllowedRole) {
            return response()->json(['status' => 'error', 'message' => 'Akses dokumen rahasia ditolak.'], 403);
        }

        $path = (string) $document->file_path;
        $ext = strtolower(pathinfo($path, PATHINFO_EXTENSION));
        $isImage = in_array($ext, ['jpg', 'jpeg', 'png', 'webp'], true);

        try {
            if (Storage::disk('s3')->exists($path)) {
                $url = Storage::disk('s3')->temporaryUrl($path, now()->addMinutes(5));
                AuditLog::record($viewer->email, 'VIEW_PRIVATE_DOC', 'DOC-' . $document->document_id, 'Melihat pratinjau ' . strtoupper($document->doc_type));

                return response()->json([
                    'status' => 'ok',
                    'url' => $url,
                    'file_name' => basename($path),
                    'is_image' => $isImage,
                ]);
            }
        } catch (Throwable $e) {
            report($e);
        }

        return response()->json([
            'status' => 'error',
            'message' => 'Berkas ini belum berupa file fisik di Cloud Storage. Silakan klik "Ganti" untuk mengunggah foto/PDF asli.',
        ], 404);
    }

    /**
     * GET /api/pmb/files/payment/{paymentId} — Return 5-minute Supabase Signed URL for payment proof.
     */
    public function previewPayment(Request $request, int $paymentId): JsonResponse
    {
        $viewerId = (int) $request->query('user_id', 0);
        $viewer = User::query()->find($viewerId);
        $payment = Payment::query()->with('registration')->find($paymentId);

        if ($payment === null) {
            return response()->json(['status' => 'error', 'message' => 'Bukti pembayaran tidak ditemukan.'], 404);
        }

        $isOwner = $viewer !== null && $payment->registration?->user_id === $viewer->user_id;
        $isAllowedRole = $viewer !== null && in_array($viewer->role, [UserRole::Keuangan, UserRole::SuperAdmin], true);

        if (! $isOwner && ! $isAllowedRole) {
            return response()->json(['status' => 'error', 'message' => 'Akses bukti pembayaran ditolak.'], 403);
        }

        $path = (string) $payment->proof_file_path;
        $ext = strtolower(pathinfo($path, PATHINFO_EXTENSION));
        $isImage = in_array($ext, ['jpg', 'jpeg', 'png', 'webp'], true);

        try {
            if (Storage::disk('s3')->exists($path)) {
                $url = Storage::disk('s3')->temporaryUrl($path, now()->addMinutes(5));
                AuditLog::record($viewer->email, 'VIEW_PAYMENT_PROOF', 'PAY-' . $payment->payment_id, 'Melihat pratinjau bukti pembayaran');

                return response()->json([
                    'status' => 'ok',
                    'url' => $url,
                    'file_name' => basename($path),
                    'is_image' => $isImage,
                ]);
            }
        } catch (Throwable $e) {
            report($e);
        }

        return response()->json([
            'status' => 'error',
            'message' => 'Bukti pembayaran ini belum berupa file fisik di Cloud Storage. Silakan unggah ulang foto/PDF bukti transfer.',
        ], 404);
    }

    /**
     * POST /api/pmb/admin/verify-registration — Admin Akademik approves or requests revision in MySQL.
     */
    public function verifyRegistration(Request $request): JsonResponse
    {
        $registrationId = (int) $request->input('registration_id', 0);
        $approveAll = (bool) $request->input('approve_all', false);
        $perDocStatus = is_array($request->input('per_doc_status')) ? $request->input('per_doc_status') : [];
        $revisionNotes = trim((string) $request->input('revision_notes', ''));
        $actorEmail = trim((string) $request->input('actor_email', 'admin.akademik@polibatam.ac.id'));
        $verifierId = User::query()->where('email', $actorEmail)->value('user_id');

        $registration = Registration::query()->with('documents')->find($registrationId);
        if ($registration === null) {
            return response()->json(['status' => 'error', 'message' => 'Data pendaftaran tidak ditemukan.'], 404);
        }

        if ($approveAll && in_array('revisi', array_values($perDocStatus), true)) {
            return response()->json([
                'status' => 'error',
                'message' => 'Tidak dapat ACC semua berkas karena masih ada berkas yang berstatus revisi.',
            ], 422);
        }

        DB::transaction(function () use ($registration, $approveAll, $perDocStatus, $revisionNotes, $verifierId): void {
            if ($approveAll) {
                foreach ($registration->documents as $doc) {
                    $doc->update([
                        'status_verifikasi_admin' => 'valid',
                        'admin_revision_notes' => null,
                        'verified_by' => $verifierId,
                        'verified_at' => now(),
                    ]);
                }
                $registration->update([
                    'status' => 'selesai_terverifikasi',
                    'admin_verification_notes' => $revisionNotes !== '' ? $revisionNotes : null,
                ]);
            } else {
                foreach ($registration->documents as $doc) {
                    $chosen = (string) ($perDocStatus[(string) $doc->document_id] ?? $perDocStatus[$doc->document_id] ?? 'revisi');
                    if (! in_array($chosen, ['valid', 'revisi', 'menunggu'], true)) {
                        $chosen = 'revisi';
                    }
                    $doc->update([
                        'status_verifikasi_admin' => $chosen,
                        'admin_revision_notes' => $chosen === 'revisi' ? $revisionNotes : null,
                        'verified_by' => $verifierId,
                        'verified_at' => now(),
                    ]);
                }
                $registration->update([
                    'status' => 'perlu_revisi',
                    'admin_verification_notes' => $revisionNotes,
                ]);
            }
        });

        AuditLog::record(
            $actorEmail,
            $approveAll ? 'ACC_BERKAS' : 'REVISI_BERKAS',
            $registration->registrationCode(),
            $approveAll ? 'ACC semua berkas ' . $registration->full_name : 'Kirim revisi: ' . $revisionNotes
        );

        if ($approveAll) {
            $this->maybeSendRegistrationVerifiedEmail($registration->fresh(['user', 'track', 'payment']));
        }

        return response()->json(['status' => 'ok']);
    }

    /**
     * POST /api/pmb/keuangan/verify-payment — Staf Keuangan marks payment lunas or ditolak in MySQL.
     */
    public function verifyPayment(Request $request): JsonResponse
    {
        $paymentId = (int) $request->input('payment_id', 0);
        $isLunas = (bool) $request->input('is_lunas', false);
        $financeNotes = trim((string) $request->input('finance_notes', ''));
        $actorEmail = trim((string) $request->input('actor_email', 'staf.keuangan@polibatam.ac.id'));
        $verifierId = User::query()->where('email', $actorEmail)->value('user_id');

        $payment = Payment::query()->with('registration')->find($paymentId);
        if ($payment === null) {
            return response()->json(['status' => 'error', 'message' => 'Data pembayaran tidak ditemukan.'], 404);
        }

        $payment->update([
            'status_pembayaran' => $isLunas ? 'lunas' : 'ditolak',
            'finance_notes' => $financeNotes !== '' ? $financeNotes : null,
            'verified_by' => $verifierId,
            'verified_at' => now(),
        ]);

        $regCode = $payment->registration?->registrationCode() ?? ('PAY-' . $payment->payment_id);
        AuditLog::record(
            $actorEmail,
            $isLunas ? 'KONFIRMASI_LUNAS' : 'TOLAK_PEMBAYARAN',
            $regCode,
            $isLunas ? 'Pembayaran dikonfirmasi LUNAS' : 'Pembayaran ditolak: ' . $financeNotes
        );

        if ($isLunas && $payment->registration !== null) {
            $this->maybeSendRegistrationVerifiedEmail($payment->registration->fresh(['user', 'track', 'payment']));
        }

        return response()->json(['status' => 'ok']);
    }

    /**
     * Send automatic Gmail confirmation once both documents (selesai_terverifikasi) and payment (lunas) are verified.
     */
    private function maybeSendRegistrationVerifiedEmail(?Registration $registration): void
    {
        if ($registration === null) {
            return;
        }

        if ($registration->status !== 'selesai_terverifikasi' || $registration->payment?->status_pembayaran !== 'lunas') {
            return;
        }

        $email = trim((string) ($registration->user?->email ?? ''));
        if ($email === '' || in_array((string) config('mail.default'), ['log', 'array'], true)) {
            return;
        }

        $regCode = $registration->registrationCode();
        $alreadySent = AuditLog::query()
            ->where('action', 'EMAIL_TERVERIFIKASI')
            ->where('object', $regCode)
            ->exists();

        if ($alreadySent) {
            return;
        }

        try {
            Mail::to($email)->send(new RegistrationVerifiedMail(
                fullName: (string) $registration->full_name,
                regCode: $regCode,
                departmentName: (string) ($registration->track?->department_name ?? 'Teknik Informatika'),
                trackName: (string) ($registration->track?->track_name ?? 'Microcredential 2026'),
                recipientEmail: $email,
            ));

            AuditLog::record($email, 'EMAIL_TERVERIFIKASI', $regCode, 'Email konfirmasi pendaftaran terverifikasi terkirim ke Gmail');
        } catch (Throwable $e) {
            report($e);
        }
    }

    /**
     * POST /api/pmb/super-admin/helpdesk — Create or update Helpdesk (`contact_persons`) in MySQL.
     */
    public function saveHelpdesk(Request $request): JsonResponse
    {
        $cpId = $request->input('cp_id');
        $actorEmail = trim((string) $request->input('actor_email', 'superadmin.mc@polibatam.ac.id'));
        $managerId = User::query()->where('email', $actorEmail)->value('user_id');

        $payload = [
            'name' => trim((string) $request->input('name', 'Helpdesk PMB')),
            'role_label' => trim((string) $request->input('category', 'Umum')),
            'phone' => trim((string) $request->input('phone', '')),
            'email' => trim((string) $request->input('email', '')),
            'is_active' => (bool) $request->input('is_active', true),
            'managed_by' => $managerId,
        ];

        if ($cpId !== null && (int) $cpId > 0 && ContactPerson::query()->where('cp_id', (int) $cpId)->exists()) {
            $cp = ContactPerson::query()->findOrFail((int) $cpId);
            $cp->update($payload);
            AuditLog::record($actorEmail, 'UPDATE_HELPDESK', $cp->name, 'Memperbarui kontak helpdesk di MySQL');
        } else {
            $cp = ContactPerson::query()->create($payload);
            AuditLog::record($actorEmail, 'CREATE_HELPDESK', $cp->name, 'Menambah kontak helpdesk baru di MySQL');
        }

        return response()->json(['status' => 'ok', 'cp_id' => $cp->cp_id]);
    }

    /**
     * POST /api/pmb/super-admin/helpdesk/delete — Delete Helpdesk contact from MySQL.
     */
    public function deleteHelpdesk(Request $request): JsonResponse
    {
        $cpId = (int) $request->input('cp_id', 0);
        $actorEmail = trim((string) $request->input('actor_email', 'superadmin.mc@polibatam.ac.id'));
        $cp = ContactPerson::query()->find($cpId);
        if ($cp !== null) {
            $name = $cp->name;
            $cp->delete();
            AuditLog::record($actorEmail, 'DELETE_HELPDESK', $name, 'Menghapus kontak helpdesk dari MySQL');
        }

        return response()->json(['status' => 'ok']);
    }

    /**
     * POST /api/pmb/super-admin/rekening — Create or update Rekening in MySQL.
     */
    public function saveRekening(Request $request): JsonResponse
    {
        $rekeningId = $request->input('rekening_id');
        $actorEmail = trim((string) $request->input('actor_email', 'superadmin.mc@polibatam.ac.id'));

        $payload = [
            'bank_name' => trim((string) $request->input('bank_name', 'BNI')),
            'account_number' => trim((string) $request->input('account_number', '')),
            'account_name' => trim((string) $request->input('account_name', 'Politeknik Negeri Batam')),
            'nominal_biaya' => (float) $request->input('nominal_biaya', 200000),
            'is_active' => (bool) $request->input('is_active', true),
        ];

        if ($rekeningId !== null && (int) $rekeningId > 0 && Rekening::query()->where('rekening_id', (int) $rekeningId)->exists()) {
            $rek = Rekening::query()->findOrFail((int) $rekeningId);
            $rek->update($payload);
            AuditLog::record($actorEmail, 'UPDATE_REKENING', $rek->bank_name, 'Memperbarui rekening pembayaran');
        } else {
            $payload['created_at'] = now();
            $rek = Rekening::query()->create($payload);
            AuditLog::record($actorEmail, 'CREATE_REKENING', $rek->bank_name, 'Menambah rekening pembayaran baru');
        }

        return response()->json(['status' => 'ok', 'rekening_id' => $rek->rekening_id]);
    }

    /**
     * POST /api/pmb/super-admin/rekening/delete — Delete Rekening from MySQL.
     */
    public function deleteRekening(Request $request): JsonResponse
    {
        $rekeningId = (int) $request->input('rekening_id', 0);
        $actorEmail = trim((string) $request->input('actor_email', 'superadmin.mc@polibatam.ac.id'));
        if (Rekening::query()->count() > 1) {
            $rek = Rekening::query()->find($rekeningId);
            if ($rek !== null && ! Payment::query()->where('rekening_id', $rekeningId)->exists()) {
                $bank = $rek->bank_name;
                $rek->delete();
                AuditLog::record($actorEmail, 'DELETE_REKENING', $bank, 'Menghapus rekening pembayaran');
            }
        }

        return response()->json(['status' => 'ok']);
    }

    /**
     * POST /api/pmb/super-admin/track — Create or update Track/Jurusan in MySQL.
     */
    public function saveTrack(Request $request): JsonResponse
    {
        $trackId = $request->input('track_id');
        $actorEmail = trim((string) $request->input('actor_email', 'superadmin.mc@polibatam.ac.id'));

        $payload = [
            'department_name' => trim((string) $request->input('department_name', 'Teknik Informatika')),
            'study_program_name' => trim((string) $request->input('study_program_name', 'TRPL')),
            'track_name' => trim((string) $request->input('track_name', 'Microcredential')),
            'is_active' => (bool) $request->input('is_active', true),
        ];

        if ($trackId !== null && (int) $trackId > 0 && Track::query()->where('track_id', (int) $trackId)->exists()) {
            $track = Track::query()->findOrFail((int) $trackId);
            $track->update($payload);
            AuditLog::record($actorEmail, 'UPDATE_TRACK', $track->track_name, 'Memperbarui jalur/program studi');
        } else {
            $track = Track::query()->create($payload);
            AuditLog::record($actorEmail, 'CREATE_TRACK', $track->track_name, 'Menambah jalur/program studi baru');
        }

        return response()->json(['status' => 'ok', 'track_id' => $track->track_id]);
    }

    /**
     * POST /api/pmb/super-admin/track/delete — Delete Track from MySQL.
     */
    public function deleteTrack(Request $request): JsonResponse
    {
        $trackId = (int) $request->input('track_id', 0);
        $actorEmail = trim((string) $request->input('actor_email', 'superadmin.mc@polibatam.ac.id'));
        $track = Track::query()->find($trackId);
        if ($track !== null && ! Registration::query()->where('track_id', $trackId)->exists()) {
            $name = $track->track_name;
            $track->delete();
            AuditLog::record($actorEmail, 'DELETE_TRACK', $name, 'Menghapus jalur/program studi');
        }

        return response()->json(['status' => 'ok']);
    }

    /**
     * POST /api/pmb/super-admin/user — Create or update User in MySQL.
     */
    public function saveUser(Request $request): JsonResponse
    {
        $userId = $request->input('user_id');
        $email = trim(strtolower((string) $request->input('email', '')));
        $roleStr = (string) $request->input('role', 'maba');
        $role = UserRole::tryFrom($roleStr) ?? UserRole::Maba;
        $isVerified = (bool) $request->input('is_verified', true);
        $newPassword = (string) $request->input('new_password', '');
        $actorEmail = trim((string) $request->input('actor_email', 'superadmin.mc@polibatam.ac.id'));

        if ($userId !== null && (int) $userId > 0 && User::query()->where('user_id', (int) $userId)->exists()) {
            $user = User::query()->findOrFail((int) $userId);
            $update = [
                'email' => $email !== '' ? $email : $user->email,
                'role' => $role,
                'is_verified' => $isVerified,
            ];
            if ($newPassword !== '') {
                $update['password_hash'] = Hash::make($newPassword);
            }
            $user->update($update);
            AuditLog::record($actorEmail, 'UPDATE_USER', $user->email, 'Memperbarui akun pengguna (' . $role->value . ')');
        } else {
            if ($email === '' || User::query()->where('email', $email)->exists()) {
                return response()->json(['status' => 'error', 'message' => 'Email tidak valid atau sudah terdaftar.'], 422);
            }
            $user = User::query()->create([
                'email' => $email,
                'password_hash' => Hash::make($newPassword !== '' ? $newPassword : 'password123'),
                'role' => $role,
                'is_verified' => $isVerified,
            ]);
            AuditLog::record($actorEmail, 'CREATE_USER', $user->email, 'Menambah akun pengguna baru (' . $role->value . ')');
        }

        return response()->json(['status' => 'ok', 'user_id' => $user->user_id]);
    }

    /**
     * POST /api/pmb/super-admin/user/delete — Delete User from MySQL.
     */
    public function deleteUser(Request $request): JsonResponse
    {
        $userId = (int) $request->input('user_id', 0);
        $actorEmail = trim((string) $request->input('actor_email', 'superadmin.mc@polibatam.ac.id'));
        $user = User::query()->find($userId);
        if ($user !== null && $user->email !== $actorEmail) {
            $deletedEmail = $user->email;
            $user->delete();
            AuditLog::record($actorEmail, 'DELETE_USER', $deletedEmail, 'Menghapus akun pengguna dari MySQL');
        }

        return response()->json(['status' => 'ok']);
    }
}

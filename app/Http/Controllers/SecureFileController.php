<?php

namespace App\Http\Controllers;

use App\Enums\UserRole;
use App\Models\AuditLog;
use App\Models\Document;
use App\Models\Payment;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;
use Throwable;

class SecureFileController extends Controller
{
    /**
     * Serve private applicant document (KTP, KK, Ijazah) via RBAC-checked 5-minute Signed URL.
     */
    public function viewDocument(Request $request, int $documentId): RedirectResponse|StreamedResponse
    {
        /** @var User $user */
        $user = $request->user();
        $document = Document::query()->with('registration')->findOrFail($documentId);

        $isOwner = $document->registration?->user_id === $user->user_id;
        $isAllowedRole = in_array($user->role, [UserRole::Admin, UserRole::SuperAdmin], true);

        if (! $isOwner && ! $isAllowedRole) {
            abort(403, 'Anda tidak memiliki izin mengakses dokumen rahasia ini.');
        }

        AuditLog::record($user->email, 'VIEW_PRIVATE_DOC', 'DOC-' . $document->document_id, 'Akses dokumen ' . strtoupper($document->doc_type));

        return $this->servePrivatePath((string) $document->file_path);
    }

    /**
     * Serve private payment proof via RBAC-checked 5-minute Signed URL.
     */
    public function viewPayment(Request $request, int $paymentId): RedirectResponse|StreamedResponse
    {
        /** @var User $user */
        $user = $request->user();
        $payment = Payment::query()->with('registration')->findOrFail($paymentId);

        $isOwner = $payment->registration?->user_id === $user->user_id;
        $isAllowedRole = in_array($user->role, [UserRole::Keuangan, UserRole::SuperAdmin], true);

        if (! $isOwner && ! $isAllowedRole) {
            abort(403, 'Anda tidak memiliki izin mengakses bukti pembayaran ini.');
        }

        AuditLog::record($user->email, 'VIEW_PAYMENT_PROOF', 'PAY-' . $payment->payment_id, 'Akses bukti transfer pembayaran');

        return $this->servePrivatePath((string) $payment->proof_file_path);
    }

    private function servePrivatePath(string $path): RedirectResponse|StreamedResponse
    {
        try {
            if (Storage::disk('s3')->exists($path)) {
                $signedUrl = Storage::disk('s3')->temporaryUrl($path, now()->addMinutes(5));

                return redirect()->away($signedUrl);
            }
        } catch (Throwable $e) {
            report($e);
        }

        if (Storage::disk('local')->exists($path)) {
            return Storage::disk('local')->response($path);
        }

        $legacyPublicPath = public_path($path);
        if (is_file($legacyPublicPath)) {
            return response()->stream(function () use ($legacyPublicPath): void {
                readfile($legacyPublicPath);
            });
        }

        abort(404, 'Berkas tidak ditemukan di penyimpanan.');
    }
}

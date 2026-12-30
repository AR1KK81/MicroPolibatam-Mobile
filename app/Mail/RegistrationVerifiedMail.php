<?php

namespace App\Mail;

use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class RegistrationVerifiedMail extends Mailable
{
    use Queueable, SerializesModels;

    public function __construct(
        public string $fullName,
        public string $regCode,
        public string $departmentName,
        public string $trackName,
        public string $recipientEmail,
    ) {}

    public function envelope(): Envelope
    {
        return new Envelope(
            subject: "Selamat! Pendaftaran PMB Microcredential Polibatam Terverifikasi ({$this->regCode})",
        );
    }

    public function content(): Content
    {
        return new Content(
            view: 'emails.registration-verified',
        );
    }
}

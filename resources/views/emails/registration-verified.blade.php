<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <title>Pendaftaran Terverifikasi — PMB Microcredential Polibatam</title>
</head>
<body style="margin:0;padding:24px;background-color:#EEF2FA;font-family:'Segoe UI',Arial,sans-serif;color:#0F172A;">
    <div style="max-width:520px;margin:0 auto;background:#FFFFFF;border-radius:20px;overflow:hidden;border:1px solid #E2E8F0;">
        <div style="background:linear-gradient(135deg,#0A3D91,#0052CC);padding:26px 28px;color:#FFFFFF;">
            <p style="margin:0;font-size:11px;font-weight:700;letter-spacing:1px;opacity:0.85;text-transform:uppercase;">
                PMB Microcredential • Politeknik Negeri Batam
            </p>
            <h1 style="margin:8px 0 0;font-size:21px;font-weight:800;line-height:1.3;">
                Selamat! Pendaftaran Anda Resmi Terverifikasi
            </h1>
        </div>

        <div style="padding:26px 28px;">
            <p style="margin:0 0 14px;font-size:14px;line-height:1.6;">
                Halo <strong>{{ $fullName }}</strong>,
            </p>
            <p style="margin:0 0 18px;font-size:13.5px;line-height:1.65;color:#475569;">
                Seluruh berkas persyaratan akademik dan bukti pembayaran registrasi Anda telah selesai diverifikasi oleh panitia PMB Politeknik Negeri Batam.
            </p>

            <div style="background:#F4F7FF;border:1px solid #D7E6FF;border-radius:14px;padding:16px 18px;margin-bottom:18px;">
                <table style="width:100%;border-collapse:collapse;font-size:13px;">
                    <tr>
                        <td style="padding:5px 0;color:#64748B;">No. Registrasi</td>
                        <td style="padding:5px 0;text-align:right;font-weight:800;color:#003BA5;">{{ $regCode }}</td>
                    </tr>
                    <tr>
                        <td style="padding:5px 0;color:#64748B;">Jurusan</td>
                        <td style="padding:5px 0;text-align:right;font-weight:700;color:#0F172A;">{{ $departmentName }}</td>
                    </tr>
                    <tr>
                        <td style="padding:5px 0;color:#64748B;">Jalur Program</td>
                        <td style="padding:5px 0;text-align:right;font-weight:700;color:#0F172A;">{{ $trackName }}</td>
                    </tr>
                    <tr>
                        <td style="padding:5px 0;color:#64748B;">Status Akhir</td>
                        <td style="padding:5px 0;text-align:right;font-weight:800;color:#059669;">TERVERIFIKASI &amp; LUNAS</td>
                    </tr>
                </table>
            </div>

            <p style="margin:0 0 8px;font-size:13px;font-weight:800;color:#0F172A;">Langkah Selanjutnya:</p>
            <ol style="margin:0 0 18px;padding-left:18px;font-size:13px;line-height:1.7;color:#475569;">
                <li>Unduh dan simpan <strong>Kartu Bukti Pendaftaran</strong> di halaman Beranda aplikasi Micro Polibatam.</li>
                <li>Pantau email <strong>{{ $recipientEmail }}</strong> untuk informasi jadwal orientasi dan pembagian kelas Microcredential.</li>
                <li>Hubungi Helpdesk PMB Polibatam melalui menu Bantuan di aplikasi apabila membutuhkan informasi lanjutan.</li>
            </ol>

            <p style="margin:0;font-size:11.5px;color:#94A3B8;border-top:1px solid #F1F5F9;padding-top:14px;">
                Email ini dikirim otomatis oleh Sistem PMB Microcredential Politeknik Negeri Batam.
            </p>
        </div>
    </div>
</body>
</html>

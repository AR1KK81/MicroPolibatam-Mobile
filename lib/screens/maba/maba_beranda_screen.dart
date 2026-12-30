import 'package:flutter/material.dart';
import '../../services/pmb_data_store.dart';
import '../../services/web_file_picker.dart';
import '../../widgets/pmb_widgets.dart';
import 'maba_formulir_screen.dart';

/// ============================================================================
/// BAGIAN 1A: BERANDA PENDAFTAR (USER MABA)
/// Sama persis dengan `resources/views/maba/beranda.blade.php`
/// ============================================================================
class MabaBerandaScreen extends StatelessWidget {
  final PmbDataStore store;
  final ValueChanged<int>? onSwitchTab;

  const MabaBerandaScreen({
    super.key,
    required this.store,
    this.onSwitchTab,
  });

  void _downloadRegistrationCard(BuildContext context, RegistrationItem reg, TrackItem? track) {
    final email = store.currentUser?.email ?? '-';
    final dept = track?.departmentName ?? 'Teknik Informatika';
    final trackName = track?.trackName ?? 'Microcredential 2026';
    final maskedNik = reg.nik.length >= 10
        ? '${reg.nik.substring(0, 6)}******${reg.nik.substring(reg.nik.length - 4)}'
        : reg.nik;

    final html = '''
<!DOCTYPE html>
<html lang="id">
<head>
<meta charset="UTF-8">
<title>Kartu Bukti Pendaftaran - ${reg.regCode}</title>
<style>
  body { font-family: 'Segoe UI', Arial, sans-serif; background: #EEF2FA; padding: 32px; color: #0F172A; }
  .card { max-width: 560px; margin: 0 auto; background: #fff; border-radius: 20px; overflow: hidden; border: 1px solid #CBD5E1; box-shadow: 0 12px 32px rgba(15,23,42,0.08); }
  .header { background: linear-gradient(135deg, #0A3D91, #0052CC); color: #fff; padding: 24px 28px; display: flex; justify-content: space-between; align-items: center; }
  .badge { background: #10B981; color: #fff; font-size: 11px; font-weight: 800; padding: 6px 12px; border-radius: 999px; letter-spacing: 0.5px; }
  .body { padding: 26px 28px; }
  table { width: 100%; border-collapse: collapse; margin-top: 12px; }
  td { padding: 9px 0; border-bottom: 1px solid #F1F5F9; font-size: 13.5px; }
  td.label { color: #64748B; width: 42%; }
  td.val { font-weight: 700; text-align: right; }
  .next { margin-top: 18px; background: #F4F7FF; border: 1px solid #D7E6FF; border-radius: 12px; padding: 14px 16px; font-size: 12.5px; color: #334155; }
  .footer { text-align: center; font-size: 11px; color: #94A3B8; padding: 14px 20px 22px; }
  @media print { body { background: #fff; padding: 0; } .card { box-shadow: none; } }
</style>
</head>
<body>
  <div class="card">
    <div class="header">
      <div>
        <div style="font-size:11px;letter-spacing:1px;opacity:.85;font-weight:700;">POLITEKNIK NEGERI BATAM</div>
        <div style="font-size:20px;font-weight:800;margin-top:4px;">Kartu Bukti Pendaftaran</div>
        <div style="font-size:12px;opacity:.9;">PMB Jalur Microcredential 2026</div>
      </div>
      <div class="badge">TERVERIFIKASI &amp; LUNAS</div>
    </div>
    <div class="body">
      <table>
        <tr><td class="label">Nomor Registrasi</td><td class="val" style="color:#003BA5;">${reg.regCode}</td></tr>
        <tr><td class="label">Nama Lengkap</td><td class="val">${reg.fullName}</td></tr>
        <tr><td class="label">NIK</td><td class="val">$maskedNik</td></tr>
        <tr><td class="label">Email Terdaftar</td><td class="val">$email</td></tr>
        <tr><td class="label">Jurusan</td><td class="val">$dept</td></tr>
        <tr><td class="label">Program / Jalur</td><td class="val">$trackName</td></tr>
        <tr><td class="label">Status Berkas</td><td class="val" style="color:#059669;">DISETUJUI (VALID)</td></tr>
        <tr><td class="label">Status Pembayaran</td><td class="val" style="color:#059669;">LUNAS (TERVERIFIKASI)</td></tr>
      </table>
      <div class="next">
        <strong>Langkah Selanjutnya:</strong>
        <ol style="margin:6px 0 0;padding-left:18px;line-height:1.6;">
          <li>Simpan kartu ini sebagai bukti resmi registrasi PMB Microcredential Polibatam.</li>
          <li>Pantau email <strong>$email</strong> untuk informasi jadwal orientasi &amp; pembagian kelas.</li>
          <li>Tekan <strong>Ctrl + P</strong> untuk mencetak atau menyimpan sebagai PDF.</li>
        </ol>
      </div>
    </div>
    <div class="footer">Dicetak dari Aplikasi PMB Microcredential Politeknik Negeri Batam &copy; 2026</div>
  </div>
</body>
</html>
''';

    downloadHtmlDocument('Kartu_Pendaftaran_${reg.regCode}.html', html);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Kartu_Pendaftaran_${reg.regCode}.html berhasil diunduh! Buka file untuk melihat atau mencetak (Ctrl+P).'),
        backgroundColor: const Color(0xFF059669),
      ),
    );
  }

  Widget _buildNextStepItem(String number, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F0FE),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0052CC),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF161A30),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, height: 1.4, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openFormulir(BuildContext context, {int initialStep = 1}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MabaFormulirScreen(
          store: store,
          initialStep: initialStep,
          onOpenStatusTab: () => onSwitchTab?.call(1),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reg = store.getOrCreateCurrentMabaRegistration();
    final track = store.getTrackById(reg.trackId);
    final docs = store.getDocumentsForRegistration(reg.registrationId);
    final payment = store.getPaymentForRegistration(reg.registrationId);

    final hasRevision = reg.status == 'perlu_revisi' ||
        docs.any((d) => d.statusVerifikasi == 'revisi');
    final isDocsApproved = reg.status == 'selesai_terverifikasi' ||
        (docs.isNotEmpty && docs.every((d) => d.statusVerifikasi == 'valid'));
    final isPaymentLunas = payment?.statusPembayaran == 'lunas';
    final isPaymentDitolak = payment?.statusPembayaran == 'ditolak';

    return Column(
      children: [
        // Top Header (`Beranda` + `?` button + Profile Circle)
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: const BoxDecoration(
            color: Color(0xFFFBF8FF),
            border: Border(bottom: BorderSide(color: Color(0xFFEAE8F5))),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Beranda',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF003BA5),
                ),
              ),
              Row(
                children: [
                  InkWell(
                    onTap: () => showPmbHelpdeskModal(context, store),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE1E6F5)),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        '?',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF434655),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => onSwitchTab?.call(2),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: Color(0xFF003BA5),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Icons.person_outline, size: 18, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting & Registration Summary Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFECEEF8)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFDCE9FF),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    reg.initials,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF003BA5),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              'Halo, ${reg.fullName}',
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 16.5,
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFF161A30),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Container(
                                            padding: const EdgeInsets.all(2),
                                            decoration: const BoxDecoration(
                                              color: Color(0xFFFEF3C7),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.check,
                                              size: 10,
                                              color: Color(0xFFD97706),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Calon Mahasiswa • Jalur Microcredential',
                                        style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () => onSwitchTab?.call(1),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFE8ECF8)),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.notifications_none,
                                size: 18,
                                color: Color(0xFF434655),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Divider(color: Color(0xFFF0EEF8), height: 1),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'NO. REGISTRASI',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                reg.regCode,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF161A30),
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'PROGRAM PILIHAN',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                (track?.departmentName ?? 'INFORMATIKA').toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0052CC),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Interactive Portal Pendaftaran Link
                      InkWell(
                        onTap: () => _openFormulir(context, initialStep: 1),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEBF2FF),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFBFD4FF)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCE9FF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.info_outline,
                                  color: Color(0xFF0052CC),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Akses Portal Pendaftaran',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF003BA5),
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Klik untuk mengisi biodata, unggah berkas (KTP, KK, Ijazah), dan bukti transfer BNI.',
                                      style: TextStyle(
                                        fontSize: 11,
                                        height: 1.3,
                                        color: Color(0xFF43485B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0052CC),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'Buka →',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Status Pendaftaran Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Status Pendaftaran',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF161A30),
                      ),
                    ),
                    InkWell(
                      onTap: () => onSwitchTab?.call(1),
                      child: const Text(
                        'Lihat Detail →',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0052CC),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Card 1: Verifikasi Berkas & Ijazah
                InkWell(
                  onTap: () => onSwitchTab?.call(1),
                  borderRadius: BorderRadius.circular(16),
                  child: _buildStatusRowCard(
                    icon: Icons.description_outlined,
                    title: 'Verifikasi Berkas & Ijazah',
                    subtitle: 'Divalidasi oleh Admin Registrasi',
                    badgeText: isDocsApproved
                        ? 'DISETUJUI'
                        : hasRevision
                            ? 'PERLU REVISI'
                            : 'SEDANG DIPROSES',
                    badgeBg: isDocsApproved
                        ? const Color(0xFFD1FAE5)
                        : hasRevision
                            ? const Color(0xFFFFDAD6)
                            : const Color(0xFFFEF3C7),
                    badgeTextColor: isDocsApproved
                        ? const Color(0xFF065F46)
                        : hasRevision
                            ? const Color(0xFF93000A)
                            : const Color(0xFFB45309),
                  ),
                ),
                const SizedBox(height: 10),

                // Card 2: Verifikasi Pembayaran
                InkWell(
                  onTap: () => _openFormulir(context, initialStep: 3),
                  borderRadius: BorderRadius.circular(16),
                  child: _buildStatusRowCard(
                    icon: Icons.payments_outlined,
                    title: 'Verifikasi Pembayaran',
                    subtitle: 'Divalidasi oleh Staf Keuangan',
                    badgeText: isPaymentLunas
                        ? 'LUNAS (TERVERIFIKASI)'
                        : isPaymentDitolak
                            ? 'DITOLAK / KURANG'
                            : 'MENUNGGU VALIDASI',
                    badgeBg: isPaymentLunas
                        ? const Color(0xFFD1FAE5)
                        : isPaymentDitolak
                            ? const Color(0xFFFFDAD6)
                            : const Color(0xFFFEF3C7),
                    badgeTextColor: isPaymentLunas
                        ? const Color(0xFF065F46)
                        : isPaymentDitolak
                            ? const Color(0xFF93000A)
                            : const Color(0xFFB45309),
                  ),
                ),
                const SizedBox(height: 20),

                // Tahapan Pendaftaran Timeline Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFECEEF8)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tahapan Pendaftaran',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF161A30),
                            ),
                          ),
                          Text(
                            'Jalur Microcredential 2026',
                            style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildTimelineItem(
                        isDone: docs.isNotEmpty,
                        isCurrent: docs.isEmpty,
                        title: 'Pengisian Data & Berkas',
                        subtitle: 'Selesai di Portal PMB',
                        badgeText: docs.isNotEmpty ? 'SELESAI' : 'PROSES',
                        showLine: true,
                        lineColored: docs.isNotEmpty,
                      ),
                      _buildTimelineItem(
                        isDone: isDocsApproved,
                        isCurrent: !isDocsApproved,
                        title: 'Verifikasi Berkas',
                        subtitle: 'Pengecekan Ijazah & KTP oleh Admin',
                        badgeText: isDocsApproved
                            ? 'SELESAI'
                            : hasRevision
                                ? 'REVISI'
                                : 'SEDANG DIPROSES',
                        showLine: true,
                        lineColored: isDocsApproved,
                      ),
                      _buildTimelineItem(
                        isDone: isPaymentLunas,
                        isCurrent: false,
                        title: 'Verifikasi Pembayaran',
                        subtitle: 'Pengecekan bukti transfer oleh Staf Keuangan',
                        badgeText: isPaymentLunas ? 'LUNAS' : 'MENUNGGU',
                        showLine: true,
                        lineColored: isPaymentLunas,
                      ),
                      _buildTimelineItem(
                        isDone: isDocsApproved && isPaymentLunas,
                        isCurrent: false,
                        title: 'Status Akhir Pendaftaran',
                        subtitle: 'Pendaftaran Resmi Terverifikasi',
                        badgeText: (isDocsApproved && isPaymentLunas) ? 'TERVERIFIKASI' : 'MENUNGGU',
                        showLine: false,
                        lineColored: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Kartu Bukti Pendaftaran Digital & Langkah Selanjutnya (Tampil otomatis saat Berkas ACC + Bayar LUNAS)
                if (isDocsApproved && isPaymentLunas) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF0A3D91), Color(0xFF0052CC)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0052CC).withValues(alpha: 0.25),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const MpLogoWidget(width: 30, height: 16),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                '✓ TERVERIFIKASI & LUNAS',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Kartu Bukti Pendaftaran Digital',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${reg.fullName} • ${reg.regCode}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFDBEAFE),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Jurusan', style: TextStyle(fontSize: 11, color: Color(0xFFDBEAFE))),
                                  Text(
                                    track?.departmentName ?? 'Teknik Informatika',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Jalur Program', style: TextStyle(fontSize: 11, color: Color(0xFFDBEAFE))),
                                  Flexible(
                                    child: Text(
                                      track?.trackName ?? 'Microcredential 2026',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _downloadRegistrationCard(context, reg, track),
                            icon: const Icon(Icons.download_rounded, size: 17),
                            label: const Text(
                              'Unduh / Cetak Kartu Pendaftaran',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF003BA5),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Langkah Selanjutnya Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFECEEF8)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.fact_check_outlined, size: 17, color: Color(0xFF0052CC)),
                            SizedBox(width: 8),
                            Text(
                              'Langkah Selanjutnya',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF161A30),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildNextStepItem(
                          '1',
                          'Simpan Kartu Bukti Pendaftaran',
                          'Unduh dan simpan kartu di atas sebagai bukti resmi peserta PMB Microcredential Polibatam.',
                        ),
                        _buildNextStepItem(
                          '2',
                          'Pantau Email Terdaftar',
                          'Informasi jadwal orientasi & pembagian kelas akan dikirim ke ${store.currentUser?.email ?? 'email Anda'}.',
                        ),
                        _buildNextStepItem(
                          '3',
                          'Hubungi Helpdesk Jika Diperlukan',
                          'Gunakan menu Bantuan di bawah apabila ada pertanyaan lanjutan terkait daftar ulang.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Butuh Bantuan Pendaftaran? Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFECEEF8)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Butuh Bantuan Pendaftaran?',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF161A30),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Hubungi Helpdesk PMB Polibatam',
                              style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () => showPmbHelpdeskModal(context, store),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCE9FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('🎧 ', style: TextStyle(fontSize: 12)),
                              Text(
                                'Bantuan',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF003BA5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusRowCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String badgeText,
    required Color badgeBg,
    required Color badgeTextColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFECEEF8)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFEBF2FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF0052CC), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF161A30),
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badgeText,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: badgeTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required bool isDone,
    required bool isCurrent,
    required String title,
    required String subtitle,
    required String badgeText,
    required bool showLine,
    required bool lineColored,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isDone
                      ? const Color(0xFF0052CC)
                      : isCurrent
                          ? const Color(0xFFDCE9FF)
                          : const Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  isDone
                      ? Icons.check
                      : isCurrent
                          ? Icons.circle
                          : Icons.hourglass_empty,
                  size: isCurrent ? 10 : 14,
                  color: isDone
                      ? Colors.white
                      : isCurrent
                          ? const Color(0xFF0052CC)
                          : const Color(0xFF94A3B8),
                ),
              ),
              if (showLine)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: lineColored ? const Color(0xFF0052CC) : const Color(0xFFE2E8F0),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: showLine ? 16 : 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: (isDone || isCurrent)
                                ? const Color(0xFF161A30)
                                : const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: isDone
                          ? const Color(0xFFE8F0FE)
                          : isCurrent
                              ? const Color(0xFFFEF3C7)
                              : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: isDone
                            ? const Color(0xFF0052CC)
                            : isCurrent
                                ? const Color(0xFFB45309)
                                : const Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

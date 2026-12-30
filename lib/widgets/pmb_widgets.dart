import 'package:flutter/material.dart';
import '../services/pmb_data_store.dart';
import '../services/web_file_picker.dart';

/// Custom Vector Logo "MP" dengan 3 garis diagonal biru persis seperti `components/mp-logo.blade.php`
class MpLogoWidget extends StatelessWidget {
  final double width;
  final double height;

  const MpLogoWidget({
    super.key,
    this.width = 44,
    this.height = 24,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _MpLogoPainter(),
    );
  }
}

class _MpLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 68.0;
    final sy = size.height / 36.0;
    canvas.save();
    canvas.scale(sx, sy);

    // 1. Speed stripes on left side of M (#0B5ED7)
    final stripePaint = Paint()
      ..color = const Color(0xFF0B5ED7)
      ..style = PaintingStyle.fill;

    final stripe1 = Path()
      ..moveTo(3, 14.5)
      ..lineTo(9.5, 10.5)
      ..lineTo(9.5, 13.4)
      ..lineTo(3, 17.4)
      ..close();
    canvas.drawPath(stripe1, stripePaint);

    final stripe2 = Path()
      ..moveTo(3, 19.2)
      ..lineTo(9.5, 15.2)
      ..lineTo(9.5, 18.1)
      ..lineTo(3, 22.1)
      ..close();
    canvas.drawPath(stripe2, stripePaint);

    final stripe3 = Path()
      ..moveTo(3, 23.9)
      ..lineTo(9.5, 19.9)
      ..lineTo(9.5, 22.8)
      ..lineTo(3, 26.8)
      ..close();
    canvas.drawPath(stripe3, stripePaint);

    // 2. Bold M (#0A4DA6)
    final mPaint = Paint()
      ..color = const Color(0xFF0A4DA6)
      ..style = PaintingStyle.fill;

    final mPath = Path()
      ..moveTo(11.5, 27)
      ..lineTo(11.5, 9)
      ..lineTo(17.4, 9)
      ..lineTo(23.2, 19.2)
      ..lineTo(29, 9)
      ..lineTo(34.9, 9)
      ..lineTo(34.9, 27)
      ..lineTo(29.6, 27)
      ..lineTo(29.6, 17.1)
      ..lineTo(24.8, 25.3)
      ..lineTo(21.6, 25.3)
      ..lineTo(16.8, 17.1)
      ..lineTo(16.8, 27)
      ..close();
    canvas.drawPath(mPath, mPaint);

    // 3. Bold P (#172554)
    final pPaint = Paint()
      ..color = const Color(0xFF172554)
      ..style = PaintingStyle.fill;

    final pPath = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(37.5, 9)
      ..lineTo(49.2, 9)
      ..cubicTo(54.1, 9, 57.3, 11.8, 57.3, 15.9)
      ..cubicTo(57.3, 20, 54.1, 22.8, 49.2, 22.8)
      ..lineTo(43.1, 22.8)
      ..lineTo(43.1, 27)
      ..lineTo(37.5, 27)
      ..close()
      ..moveTo(43.1, 13.4)
      ..lineTo(43.1, 18.4)
      ..lineTo(48.5, 18.4)
      ..cubicTo(50.4, 18.4, 51.6, 17.4, 51.6, 15.9)
      ..cubicTo(51.6, 14.4, 50.4, 13.4, 48.5, 13.4)
      ..close();
    canvas.drawPath(pPath, pPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Kotak Putih Pembungkus Logo MP (60x60 atau 56x56) seperti di `login.blade.php` & `forgot-password.blade.php`
class MpLogoBox extends StatelessWidget {
  final double size;
  final double radius;

  const MpLogoBox({
    super.key,
    this.size = 60,
    this.radius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: const Color(0xFFE3ECFB)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0052CC).withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: MpLogoWidget(
        width: size * 0.78,
        height: size * 0.48,
      ),
    );
  }
}

/// Custom Filter Pill Tab (Menggantikan Material ChoiceChip agar sama persis dengan Blade Views tanpa centang Material)
class PmbPillTab extends StatelessWidget {
  final String label;
  final String? badgeCount;
  final bool isSelected;
  final VoidCallback onTap;
  final Color activeBgColor;
  final Color inactiveTextColor;

  const PmbPillTab({
    super.key,
    required this.label,
    this.badgeCount,
    required this.isSelected,
    required this.onTap,
    this.activeBgColor = const Color(0xFF003BA5),
    this.inactiveTextColor = const Color(0xFF475569),
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? activeBgColor : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: isSelected ? null : Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: activeBgColor.withValues(alpha: 0.18),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: isSelected ? Colors.white : inactiveTextColor,
              ),
            ),
            if (badgeCount != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.22)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badgeCount!,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? Colors.white : const Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Item untuk Bottom Navigation Bar Custom sesuai `<nav>` di Blade Views
class PmbNavItem {
  final String label;
  final IconData icon;
  final IconData? activeIcon;

  const PmbNavItem({
    required this.label,
    required this.icon,
    this.activeIcon,
  });
}

/// Custom Bottom Navigation Bar persis seperti `<nav class="fixed bottom-0 ... bg-white border-t border-[#E6E8F2]">` di `resources/views/`
class PmbBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<PmbNavItem> items;
  final bool showActivePill;

  const PmbBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.showActivePill = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFE6E8F2), width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isSelected = currentIndex == index;
            final color = isSelected ? const Color(0xFF0052CC) : const Color(0xFF64748B);

            return Expanded(
              child: InkWell(
                onTap: () => onTap(index),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 34,
                        height: 24,
                        decoration: BoxDecoration(
                          color: (showActivePill && isSelected)
                              ? const Color(0xFFE8F0FE)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          isSelected ? (item.activeIcon ?? item.icon) : item.icon,
                          size: 19,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// Modal "Pusat Bantuan & Info" (FAQ) persis seperti Gambar 2 & `components/faq-modal.blade.php`
void showPmbHelpdeskModal(BuildContext context, PmbDataStore store) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => _PmbFaqModalSheet(store: store),
  );
}

class _PmbFaqModalSheet extends StatefulWidget {
  final PmbDataStore store;

  const _PmbFaqModalSheet({required this.store});

  @override
  State<_PmbFaqModalSheet> createState() => _PmbFaqModalSheetState();
}

class _PmbFaqModalSheetState extends State<_PmbFaqModalSheet> {
  final Set<int> _expandedIndices = {0};

  static const List<Map<String, String>> _faqItems = [
    {
      'q': 'Di mana saya harus mendaftar akun Maba?',
      'preview': '',
      'a': 'Pendaftaran akun baru, pengisian biodata/formulir, unggah berkas persyaratan, hingga unggah bukti pembayaran dilakukan langsung di dalam aplikasi ini melalui menu Daftar Akun & Formulir Pendaftaran.',
    },
    {
      'q': 'Aplikasi mobile ini digunakan untuk apa?',
      'preview': 'Aplikasi ini digunakan untuk pendaftaran Maba,...',
      'a': 'Aplikasi ini digunakan untuk pendaftaran calon Maba, pengisian formulir, unggah berkas & bukti transfer, serta memantau status verifikasi secara real-time.',
    },
    {
      'q': 'Berapa biaya pendaftaran & metode bayarnya?',
      'preview': 'Biaya seleksi Rp200.000 melalui transfer Bank BNI...',
      'a': 'Biaya pendaftaran sebesar Rp200.000 yang dibayarkan melalui transfer rekening Bank BNI resmi Polibatam, lalu bukti transfer diunggah di tahap 3 formulir.',
    },
    {
      'q': 'Bagaimana jika berkas KTP/Ijazah ditolak?',
      'preview': '',
      'a': 'Jika status berkas Perlu Revisi, silakan baca catatan dari Admin pada menu Status, lalu unggah ulang berkas perbaikan langsung melalui menu Formulir di aplikasi ini.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final activeHelpdesks = widget.store.helpdesks.where((h) => h.isActive).toList();
    final waNumber = activeHelpdesks.isNotEmpty ? activeHelpdesks.first.phone : '0812-7000-1111';

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollController) => Container(
        constraints: const BoxConstraints(maxWidth: 430),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            // Drag Handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(999),
              ),
            ),

            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                children: [
                  // Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(radius: 4, backgroundColor: Color(0xFF0052CC)),
                                SizedBox(width: 8),
                                Text(
                                  'Pusat Bantuan & Info',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Layanan informasi pendaftaran & tanya jawab calon mahasiswa',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF1F5F9),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Icon(Icons.close, size: 16, color: Color(0xFF64748B)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Hero Card: Butuh Bantuan Panitia PMB?
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFF2F7FF), Color(0xFFEBF3FF)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFD7E6FF)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFDCE9FF)),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.headset_mic_outlined,
                                size: 20,
                                color: Color(0xFF0052CC),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Butuh Bantuan Panitia PMB?',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Tim admisi siap membantu kendala teknis dan administrasi Anda.',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFF475569),
                                      height: 1.35,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Row(
                                    children: [
                                      CircleAvatar(radius: 3.5, backgroundColor: Color(0xFF10B981)),
                                      SizedBox(width: 6),
                                      Expanded(
                                        child: Text.rich(
                                          TextSpan(
                                            text: 'Layanan aktif: ',
                                            style: TextStyle(fontSize: 11, color: Color(0xFF475569)),
                                            children: [
                                              TextSpan(
                                                text: 'Senin - Jumat (08.00 - 17.00 WIB)',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF0F172A),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Membuka WhatsApp Helpdesk PMB ($waNumber)...'),
                                  backgroundColor: const Color(0xFF16C45A),
                                ),
                              );
                            },
                            icon: const Icon(Icons.chat_bubble_outline, size: 17),
                            label: const Text(
                              'Chat Helpdesk WhatsApp',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF16C45A),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // FAQ Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.help_outline, size: 15, color: Color(0xFF0052CC)),
                          SizedBox(width: 6),
                          Text(
                            'PERTANYAAN UMUM (FAQ)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          '4 Info',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // 4 FAQ Accordion Cards
                  ...List.generate(_faqItems.length, (idx) {
                    final item = _faqItems[idx];
                    final isOpen = _expandedIndices.contains(idx);
                    final preview = item['preview'] ?? '';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isOpen ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () {
                              setState(() {
                                if (isOpen) {
                                  _expandedIndices.remove(idx);
                                } else {
                                  _expandedIndices.add(idx);
                                }
                              });
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['q']!,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: isOpen
                                              ? const Color(0xFF0052CC)
                                              : const Color(0xFF0F172A),
                                        ),
                                      ),
                                      if (!isOpen && preview.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          preview,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                  size: 18,
                                  color: isOpen
                                      ? const Color(0xFF0052CC)
                                      : const Color(0xFF64748B),
                                ),
                              ],
                            ),
                          ),
                          if (isOpen) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFF),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFE6EEFA)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['a']!,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFF475569),
                                      height: 1.45,
                                    ),
                                  ),
                                  if (item['hasPortalBtn'] == 'true') ...[
                                    const SizedBox(height: 10),
                                    OutlinedButton.icon(
                                      onPressed: () => Navigator.pop(context),
                                      icon: const Icon(Icons.open_in_new, size: 13),
                                      label: const Text(
                                        'Buka Portal Web Resmi',
                                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(0xFF0052CC),
                                        backgroundColor: Colors.white,
                                        side: const BorderSide(color: Color(0xFFC8DCFF)),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),

                  // Sekretariat Panitia PMB Polibatam Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(radius: 3.5, backgroundColor: Color(0xFF0052CC)),
                            SizedBox(width: 8),
                            Text(
                              'Sekretariat Panitia PMB Polibatam',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF0052CC)),
                            SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Gedung Utama Lt. 1 Politeknik Negeri Batam',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  Text(
                                    'Jl. Ahmad Yani, Batam Centre, Kota Batam, Kepulauan Riau',
                                    style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.mail_outline, size: 16, color: Color(0xFF0052CC)),
                            SizedBox(width: 8),
                            Text(
                              'pmb@polibatam.ac.id',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0052CC),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.phone_outlined, size: 16, color: Color(0xFF0052CC)),
                            SizedBox(width: 8),
                            Text.rich(
                              TextSpan(
                                text: '(0778) 469858 ',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                                children: [
                                  TextSpan(
                                    text: 'ext. 1017',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Bottom Close Button: Mengerti & Tutup Bantuan
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF1F5F9),
                        foregroundColor: const Color(0xFF0F172A),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Mengerti & Tutup Bantuan',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Modal Kebijakan Privasi Data (Single Source of Truth — dipakai ulang di Profil & Registrasi)
void showPmbPrivacyPolicyModal(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _PmbPrivacyPolicySheet(),
  );
}

class _PmbPrivacyPolicySheet extends StatelessWidget {
  const _PmbPrivacyPolicySheet();

  static const List<Map<String, String>> _sections = [
    {
      'badge': '01',
      'title': 'Data Pribadi yang Dikumpulkan',
      'body':
          'Sistem hanya mengumpulkan data yang dibutuhkan untuk seleksi PMB Microcredential Polibatam: alamat email aktif, biodata diri (NIK, nama lengkap, TTL, alamat, asal sekolah), berkas persyaratan (KTP, KK, Ijazah/SKL), serta bukti transfer biaya pendaftaran Bank BNI.',
    },
    {
      'badge': '02',
      'title': 'Keamanan & Enkripsi Arsip',
      'body':
          'Kata sandi akun disimpan menggunakan hashing satu arah (bcrypt), data NIK dilindungi pada kolom terenkripsi, dan seluruh aktivitas verifikasi tercatat secara otomatis di log audit sistem (audit logs) untuk mencegah penyalahgunaan.',
    },
    {
      'badge': '03',
      'title': 'Pembatasan Hak Akses (RBAC)',
      'body':
          'Data Anda hanya dapat diakses oleh petugas resmi Polibatam sesuai perannya: Admin Akademik untuk verifikasi berkas, Staf Keuangan untuk validasi bukti pembayaran, serta Super Admin untuk tata kelola sistem. Pendaftar lain tidak dapat melihat data Anda.',
    },
    {
      'badge': '04',
      'title': 'Penggunaan & Hak Pendaftar',
      'body':
          'Arsip pendaftar digunakan semata-mata untuk proses penerimaan mahasiswa baru Politeknik Negeri Batam dan tidak dibagikan kepada pihak ketiga. Anda berhak memperbarui biodata sebelum penguncian final atau menghubungi Helpdesk PMB terkait koreksi data.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.88;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight, maxWidth: 440),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF0052CC),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Kebijakan Privasi Data',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Perlindungan & keamanan arsip calon mahasiswa Politeknik Negeri Batam',
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, size: 17, color: Color(0xFF64748B)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Flexible(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                shrinkWrap: true,
                children: [
                  // Info Banner
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFF2F7FF), Color(0xFFEBF3FF)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFD7E6FF)),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.verified_user_outlined, size: 22, color: Color(0xFF0052CC)),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Seluruh data pendaftar dikelola sesuai standar keamanan informasi Politeknik Negeri Batam dan prinsip Perlindungan Data Pribadi (UU PDP).',
                            style: TextStyle(
                              fontSize: 11.5,
                              height: 1.45,
                              color: Color(0xFF334155),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 4 Policy Sections (rendered from single const list)
                  ..._sections.map(
                    (sec) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F0FE),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  sec['badge']!,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF003BA5),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  sec['title']!,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sec['body']!,
                            style: const TextStyle(
                              fontSize: 11.5,
                              height: 1.5,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0052CC),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Saya Mengerti',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Modal Ubah Kata Sandi (tersambung langsung ke MySQL via Laravel API)
void showPmbChangePasswordModal(BuildContext context, PmbDataStore store) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _PmbChangePasswordSheet(store: store),
  );
}

class _PmbChangePasswordSheet extends StatefulWidget {
  final PmbDataStore store;

  const _PmbChangePasswordSheet({required this.store});

  @override
  State<_PmbChangePasswordSheet> createState() => _PmbChangePasswordSheetState();
}

class _PmbChangePasswordSheetState extends State<_PmbChangePasswordSheet> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;
  bool _isSubmitting = false;
  String? _errorMsg;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() {
      _errorMsg = null;
      _isSubmitting = true;
    });

    final err = await widget.store.changeCurrentUserPasswordApi(
      currentPassword: _currentCtrl.text,
      newPassword: _newCtrl.text,
      confirmPassword: _confirmCtrl.text,
    );

    if (!mounted) return;
    if (err != null) {
      setState(() {
        _errorMsg = err;
        _isSubmitting = false;
      });
      return;
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kata sandi akun berhasil diperbarui di database!'),
        backgroundColor: Color(0xFF059669),
      ),
    );
  }

  Widget _buildPassField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF232738),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Color(0xFF161A30)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18, color: Color(0xFF64748B)),
            suffixIcon: IconButton(
              onPressed: onToggle,
              icon: Icon(
                obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                size: 18,
                color: const Color(0xFF64748B),
              ),
            ),
            filled: true,
            fillColor: const Color(0xFFF4F6FB),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF0052CC), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 440),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(radius: 4, backgroundColor: Color(0xFF0052CC)),
                            SizedBox(width: 8),
                            Text(
                              'Ubah Kata Sandi',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Perbarui keamanan akun PMB Anda (min. 8 karakter)',
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF1F5F9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, size: 17, color: Color(0xFF64748B)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (_errorMsg != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFECDD3)),
                    ),
                    child: Text(
                      _errorMsg!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFBE123C),
                      ),
                    ),
                  ),
                ],

                _buildPassField(
                  label: 'Kata Sandi Saat Ini',
                  hint: 'Masukkan kata sandi lama Anda',
                  controller: _currentCtrl,
                  obscure: _hideCurrent,
                  onToggle: () => setState(() => _hideCurrent = !_hideCurrent),
                ),
                const SizedBox(height: 12),
                _buildPassField(
                  label: 'Kata Sandi Baru',
                  hint: 'Minimal 8 karakter',
                  controller: _newCtrl,
                  obscure: _hideNew,
                  onToggle: () => setState(() => _hideNew = !_hideNew),
                ),
                const SizedBox(height: 12),
                _buildPassField(
                  label: 'Konfirmasi Kata Sandi Baru',
                  hint: 'Ulangi kata sandi baru',
                  controller: _confirmCtrl,
                  obscure: _hideConfirm,
                  onToggle: () => setState(() => _hideConfirm = !_hideConfirm),
                ),
                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0052CC),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFF94A3B8),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      _isSubmitting ? 'Menyimpan...' : 'Simpan Kata Sandi Baru',
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Modal Pratinjau Dokumen & Bukti Pembayaran (Single Source of Truth untuk Maba, Admin, & Keuangan)
Future<void> showPmbFilePreviewModal(
  BuildContext context,
  PmbDataStore store, {
  required String kind, // 'document' atau 'payment'
  required int id,
  required String title,
}) async {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Memuat pratinjau $title dari Cloud Storage...'),
      backgroundColor: const Color(0xFF0052CC),
      duration: const Duration(seconds: 1),
    ),
  );

  final res = await store.fetchFilePreview(kind: kind, id: id);
  if (!context.mounted) return;

  if (res['status'] != 'ok') {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text((res['message'] ?? 'Berkas tidak dapat ditampilkan.').toString()),
        backgroundColor: const Color(0xFFB91C1C),
      ),
    );
    return;
  }

  final url = (res['url'] ?? '').toString();
  final fileName = (res['file_name'] ?? title).toString();
  final isImage = res['is_image'] == true;

  if (!isImage) {
    openUrlInNewTab(url);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Membuka dokumen PDF ($fileName)...'),
        backgroundColor: const Color(0xFF059669),
      ),
    );
    return;
  }

  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.visibility_outlined, size: 18, color: Color(0xFF0052CC)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF161A30),
                          ),
                        ),
                        Text(
                          fileName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close, size: 18, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxHeight: 380),
                  color: const Color(0xFFF4F6FB),
                  child: InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 4.0,
                    child: Image.network(
                      url,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const SizedBox(
                          height: 180,
                          child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
                        );
                      },
                      errorBuilder: (context, error, stack) => const SizedBox(
                        height: 140,
                        child: Center(
                          child: Text(
                            'Gagal memuat pratinjau gambar.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0052CC),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text(
                    'Tutup Pratinjau',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

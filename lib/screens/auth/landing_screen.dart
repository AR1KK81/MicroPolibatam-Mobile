import 'package:flutter/material.dart';
import '../../services/pmb_data_store.dart';
import '../../widgets/pmb_widgets.dart';
import 'login_screen.dart';
import 'register_maba_screen.dart';

/// ============================================================================
/// LANDING PAGE — MOBILE (MICROCREDENTIAL POLIBATAM)
/// Sesuai desain Figma `Landing Page - Mobile` & `resources/views/landing.blade.php`
/// ============================================================================
class LandingScreen extends StatelessWidget {
  final PmbDataStore store;

  const LandingScreen({super.key, required this.store});

  void _openLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen(store: store)),
    );
  }

  void _openRegister(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RegisterMabaScreen(store: store)),
    );
  }

  void _openMenuSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: const BoxConstraints(maxWidth: 440),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
                const SizedBox(height: 16),
                const Text(
                  'Menu Portal PMB',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A2650),
                  ),
                ),
                const SizedBox(height: 12),
                _buildMenuTile(
                  icon: Icons.person_add_alt_1_rounded,
                  title: 'Daftar Akun Maba',
                  subtitle: 'Buat akun baru & verifikasi OTP via Gmail',
                  onTap: () {
                    Navigator.pop(ctx);
                    _openRegister(context);
                  },
                ),
                _buildMenuTile(
                  icon: Icons.help_outline_rounded,
                  title: 'Pusat Bantuan & FAQ',
                  subtitle: 'Panduan pendaftaran & kontak Helpdesk PMB',
                  onTap: () {
                    Navigator.pop(ctx);
                    showPmbHelpdeskModal(context, store);
                  },
                ),
                _buildMenuTile(
                  icon: Icons.lock_outline_rounded,
                  title: 'Kebijakan Privasi Data',
                  subtitle: 'Keamanan arsip pendaftar Politeknik Negeri Batam',
                  onTap: () {
                    Navigator.pop(ctx);
                    showPmbPrivacyPolicyModal(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: const Color(0xFFF6F8FE),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3EEFF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 19, color: const Color(0xFF1A4FA3)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1A2650),
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, size: 20, color: Color(0xFF94A3B8)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5FD),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header: Logo MP + Micro Polibatam & Hamburger Menu Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MpLogoWidget(width: 44, height: 24),
                      SizedBox(height: 2),
                      Text(
                        'Micro Polibatam',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A2650),
                        ),
                      ),
                    ],
                  ),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    elevation: 0,
                    child: InkWell(
                      onTap: () => _openMenuSheet(context),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE6ECF7)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.menu_rounded,
                          size: 22,
                          color: Color(0xFF1A2650),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Hero Banner Card (Kampus Politeknik Negeri Batam)
              Container(
                width: double.infinity,
                height: 180,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0A3D91), Color(0xFF1A4FA3), Color(0xFF0F62CC)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1A4FA3).withValues(alpha: 0.25),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -28,
                      top: -28,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.10),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 22,
                      top: 22,
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.account_balance_rounded,
                          size: 28,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.20),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'PMB MICROCREDENTIAL 2026',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.7,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Politeknik Negeri Batam',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Jl. Ahmad Yani, Batam Centre • Program Microcredential',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFFDBEAFE),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Main Heading
              const Text(
                'Microcredential',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  color: Color(0xFF1A2650),
                ),
              ),
              const Text(
                'Polibatam',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  color: Color(0xFF0F62CC),
                ),
              ),
              const SizedBox(height: 12),

              const Text(
                'Portal Resmi Pendaftaran Mahasiswa Baru Jalur Microcredential',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                  color: Color(0xFF1A2650),
                ),
              ),
              const SizedBox(height: 10),

              const Text(
                'Lengkapi biodata, unggah berkas persyaratan (KTP, KK, dan Ijazah/SKL), konfirmasi pembayaran, serta pantau status verifikasi pendaftaran Anda secara praktis dalam satu aplikasi.',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.65,
                  color: Color(0xFF666E80),
                ),
              ),
              const SizedBox(height: 22),

              // Primary CTA: Daftar Sekarang
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => _openRegister(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A4FA3),
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: const Color(0xFF1A4FA3).withValues(alpha: 0.35),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  child: const Text(
                    'Daftar Sekarang',
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Secondary CTA: Masuk Portal
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton(
                  onPressed: () => _openLogin(context),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF1A4FA3),
                    side: const BorderSide(color: Color(0xFFDCE6F7)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  child: const Text(
                    'Sudah Punya Akun? Masuk Portal',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              const Center(
                child: Text(
                  '© 2026 Microcredential Politeknik Negeri Batam',
                  style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

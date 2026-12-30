import 'package:flutter/material.dart';
import 'services/pmb_data_store.dart';
import 'screens/auth/landing_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/maba/maba_shell_screen.dart';
import 'screens/admin/admin_shell_screen.dart';
import 'screens/keuangan/keuangan_shell_screen.dart';
import 'screens/super_admin/super_admin_shell_screen.dart';

void main() {
  runApp(const MicroPolibatamApp());
}

class MicroPolibatamApp extends StatefulWidget {
  const MicroPolibatamApp({super.key});

  @override
  State<MicroPolibatamApp> createState() => _MicroPolibatamAppState();
}

class _MicroPolibatamAppState extends State<MicroPolibatamApp> {
  final PmbDataStore store = PmbDataStore.instance;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool _showSplash = true;
  bool _wasLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _wasLoggedIn = store.currentUser != null;
    store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (!mounted) return;
    final isNowLoggedIn = store.currentUser != null;
    if (isNowLoggedIn != _wasLoggedIn) {
      _wasLoggedIn = isNowLoggedIn;
      _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
    setState(() {});
  }

  /// Pembungkus frame mobile `max-w-[430px]` dengan latar luar `#EEF2FA` dan bayangan halus
  /// sama persis seperti `<div class="min-h-screen bg-[#EEF2FA] flex justify-center"><div class="w-full max-w-[430px] ...">` di Blade Views
  Widget _wrapMobileFrame(Widget child) {
    return ColoredBox(
      color: const Color(0xFFEEF2FA),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 430),
          decoration: BoxDecoration(
            color: const Color(0xFFFBF8FF),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.06),
                blurRadius: 40,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = store.currentUser;

    Widget homeScreen;
    if (_showSplash) {
      homeScreen = _wrapMobileFrame(
        SplashScreen(
          onFinished: () {
            if (mounted) {
              setState(() => _showSplash = false);
            }
          },
        ),
      );
    } else if (currentUser == null) {
      homeScreen = _wrapMobileFrame(LandingScreen(store: store));
    } else {
      Widget roleShell;
      switch (currentUser.role) {
        case 'admin':
          roleShell = AdminShellScreen(store: store);
          break;
        case 'keuangan':
          roleShell = KeuanganShellScreen(store: store);
          break;
        case 'super_admin':
          roleShell = SuperAdminShellScreen(store: store);
          break;
        case 'maba':
        default:
          roleShell = MabaShellScreen(store: store);
          break;
      }
      homeScreen = _wrapMobileFrame(roleShell);
    }

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Micro Polibatam — Sistem PMB Microcredential Polibatam',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFBF8FF),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0052CC),
          primary: const Color(0xFF0052CC),
          secondary: const Color(0xFF003BA5),
          surface: Colors.white,
        ),
        fontFamily: 'Plus Jakarta Sans',
        fontFamilyFallback: const ['Inter', 'Segoe UI', 'sans-serif'],
        dividerTheme: const DividerThemeData(
          color: Color(0xFFF1F5F9),
          thickness: 1,
          space: 1,
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 4,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFECEEF8)),
          ),
        ),
      ),
      home: homeScreen,
    );
  }
}

import 'package:flutter/material.dart';

import 'config/app_theme.dart';
import 'screens/onboarding_screen.dart';

void main() {
  runApp(const KolakApp());
}

class KolakApp extends StatelessWidget {
  const KolakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KOLAK',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const StartScreen(),
    );
  }
}

/// Penentu halaman awal.
/// Alur tetap: Onboarding -> Login -> Beranda (setiap aplikasi dibuka).
class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    // Tunggu satu frame supaya Navigator siap dipakai.
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'config/api_config.dart';
import 'config/app_theme.dart';
import 'models/user.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'services/auth_service.dart';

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
    Widget next = const LoginScreen();

    try {
      final prefs = await SharedPreferences.getInstance();
      final seen = prefs.getBool(OnboardingScreen.seenKey) ?? false;

      // Cek dulu: kalau sudah login dan token masih valid, langsung ke Beranda.
      Widget? home;
      final token = await AuthService().getToken();
      if (token != null) {
        final response = await http.get(
          Uri.parse('${ApiConfig.baseUrl}/me'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ).timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          final data = (json['data'] ?? json['user'] ?? json)
              as Map<String, dynamic>;
          home = HomeScreen(user: User.fromJson(data));
        } else {
          await AuthService().logout();
        }
      }

      if (home != null) {
        next = home;
      } else if (!seen) {
        next = const OnboardingScreen();
      }
    } catch (_) {
      next = const LoginScreen();
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
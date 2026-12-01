import 'package:flutter/material.dart';

import 'screens/login_screen.dart';

import 'config/app_theme.dart';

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
      home: const LoginScreen(),
    );
  }
}
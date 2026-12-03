import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tulisan "KOLAK" untuk AppBar, meniru gaya tulisan di logo.
class KolakTitle extends StatelessWidget {
  const KolakTitle({super.key});

  static const Color _navy = Color(0xFF0B2A5B);
  static const Color _accent = Color(0xFFF5A623);

  @override
  Widget build(BuildContext context) {
    final base = GoogleFonts.poppins(
      fontSize: 26,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.5,
      color: _navy,
    );

    return RichText(
      text: TextSpan(
        style: base,
        children: [
          const TextSpan(text: 'K'),
          TextSpan(text: 'O', style: base.copyWith(color: _accent)),
          const TextSpan(text: 'LAK'),
        ],
      ),
    );
  }
}
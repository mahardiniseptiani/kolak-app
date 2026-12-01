import 'package:flutter/material.dart';

class KolakLogo extends StatelessWidget {
  final double height;

  const KolakLogo({super.key, this.height = 160});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        height: height,
        width: height,
        decoration: BoxDecoration(
          color: const Color(0xFF0F2150),
          borderRadius: BorderRadius.circular(22),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          'assets/images/logo.jpg',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

class BannaLogo extends StatelessWidget {
  final double height;

  const BannaLogo({
    super.key,
    this.height = 32,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/banna_logo_white.png',
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => const Text(
        'Banna®',
        style: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

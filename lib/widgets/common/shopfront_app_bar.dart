import 'package:flutter/material.dart';
import 'banna_logo.dart';

class ShopfrontAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ShopfrontAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(52);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: const Center(
        child: BannaLogo(height: 38),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'banna_logo.dart';

class ShopfrontAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuTap;
  final Widget? leading;

  const ShopfrontAppBar({
    super.key,
    this.onMenuTap,
    this.leading,
  });

  @override
  Size get preferredSize => const Size.fromHeight(52);

  @override
  Widget build(BuildContext context) {
    final Widget? leftAction = leading ??
        (onMenuTap != null
            ? IconButton(
                onPressed: onMenuTap,
                tooltip: 'Open menu',
                icon: const Icon(
                  LucideIcons.menu,
                  color: Colors.white,
                  size: 22,
                ),
              )
            : null);

    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Stack(
        children: [
          const Center(
            child: BannaLogo(height: 38),
          ),
          if (leftAction != null)
            Positioned(
              left: 4,
              top: 0,
              bottom: 0,
              child: Center(child: leftAction),
            ),
        ],
      ),
    );
  }
}

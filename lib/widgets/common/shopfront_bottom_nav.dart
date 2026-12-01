import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/constants.dart';
import 'mobile_nav_drawer.dart';

class ShopfrontBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback? onMenuTap;
  final String activeRoute;

  const ShopfrontBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    this.onMenuTap,
    this.activeRoute = '/',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0C0C0C),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(icon: LucideIcons.home, label: 'Home', index: 0),
              _buildNavItem(icon: LucideIcons.layoutGrid, label: 'Shop', index: 1),
              _buildNavItem(icon: LucideIcons.search, label: 'Search', index: 2),
              _buildNavItem(icon: LucideIcons.heart, label: 'Wishlist', index: 3),
              _buildNavItem(
                icon: LucideIcons.menu,
                label: 'Menu',
                index: 4,
                onTap: onMenuTap ??
                    () => showMobileNavDrawer(
                          context,
                          activeRoute: activeRoute,
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    VoidCallback? onTap,
  }) {
    final isSelected = currentIndex == index;
    return InkWell(
      onTap: onTap ?? () => onTabSelected(index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

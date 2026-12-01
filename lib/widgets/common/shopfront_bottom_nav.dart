import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../providers/wishlist_provider.dart';
import '../../screens/wishlist_screen.dart';
import 'mobile_nav_drawer.dart';

class ShopfrontBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback? onWishlistTap;
  final VoidCallback? onMenuTap;
  final String activeRoute;

  const ShopfrontBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    this.onWishlistTap,
    this.onMenuTap,
    this.activeRoute = '/',
  });

  int _wishlistCount(BuildContext context) {
    try {
      return Provider.of<WishlistProvider>(context).count;
    } catch (_) {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final wishCount = _wishlistCount(context);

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
              _buildNavItem(
                icon: LucideIcons.heart,
                label: 'Wishlist',
                index: 3,
                badgeCount: wishCount,
                onTap: onWishlistTap ??
                    () {
                      if (activeRoute == '/wishlist' ||
                          activeRoute == '/account/wishlist') {
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WishlistScreen(),
                        ),
                      );
                    },
              ),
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
    int badgeCount = 0,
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
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  size: 24,
                  color: isSelected ? AppColors.primary : AppColors.textMuted,
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -7,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: const Color(0xFF0C0C0C),
                          width: 1.2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          badgeCount > 99 ? '99+' : '$badgeCount',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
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

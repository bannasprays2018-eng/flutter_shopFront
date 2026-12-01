import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../models/banner_slide.dart';
import '../../providers/auth_provider.dart';
import '../../screens/about_screen.dart';
import '../../screens/account_screen.dart';
import '../../screens/collection_catalog_screen.dart';
import '../../screens/graffiti_shop_screen.dart';
import '../../screens/login_screen.dart';
import '../../screens/shade_card_screen.dart';
import '../home/offers_drawer.dart';
import 'banna_logo.dart';

class MobileNavLink {
  final String label;
  final String route;

  const MobileNavLink({
    required this.label,
    required this.route,
  });
}

class MobileNavSection {
  final String title;
  final List<MobileNavLink> links;

  const MobileNavSection({
    required this.title,
    required this.links,
  });
}

/// Exact menu hierarchy matching `banna-sprays/lib/data/nav.ts` and
/// `banna-sprays/components/brand/mobile-nav.tsx`.
const List<MobileNavSection> kMobileNavSections = [
  MobileNavSection(
    title: 'Graffiti',
    links: [
      MobileNavLink(label: 'Shop All', route: '/graffiti/shop'),
      MobileNavLink(label: 'Shade Card', route: '/graffiti/shade-card'),
      MobileNavLink(label: 'Spray Lab', route: '/try-it-yourself'),
    ],
  ),
  MobileNavSection(
    title: 'Automotive',
    links: [
      MobileNavLink(
        label: 'Fix a Car Scratch',
        route: '/need/fix-a-car-scratch',
      ),
      MobileNavLink(label: 'Shop All Automotive', route: '/automotive'),
    ],
  ),
  MobileNavSection(
    title: 'Wood & Metal',
    links: [
      MobileNavLink(label: 'Wood Polish', route: '/need/restore-wood'),
      MobileNavLink(label: 'Anti-Rust', route: '/metal-protect'),
      MobileNavLink(label: 'Heat Resistant', route: '/heat-resistant'),
      MobileNavLink(label: 'Metallic Range', route: '/metallic-range'),
    ],
  ),
  MobileNavSection(
    title: 'DIY',
    links: [
      MobileNavLink(label: 'Krayon DIY Sprays', route: '/krayon-diy-sprays'),
      MobileNavLink(
        label: 'Flourescent Sprays',
        route: '/fluorescent-sprays',
      ),
      MobileNavLink(label: 'All DIY Sprays', route: '/all-diy-sprays'),
    ],
  ),
];

/// Opens the mobile navigation drawer triggered by the bottom-navbar burger button,
/// matching `banna-sprays/components/brand/mobile-nav.tsx`.
Future<void> showMobileNavDrawer(
  BuildContext context, {
  String activeRoute = '/',
  ValueChanged<String>? onNavigateRoute,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close menu',
    barrierColor: Colors.black.withValues(alpha: 0.60),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (dialogContext, _, __) {
      return MobileNavDrawerPanel(
        activeRoute: activeRoute,
        onClose: () => Navigator.of(dialogContext).pop(),
        onSelectRoute: (route) {
          Navigator.of(dialogContext).pop();
          if (onNavigateRoute != null) {
            onNavigateRoute(route);
          } else {
            navigateFromMobileDrawer(context, route);
          }
        },
      );
    },
    transitionBuilder: (_, animation, __, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
  );
}

/// Default navigation handler mapping every website mobile-drawer & account route
/// to its corresponding storefront screen in `flutter_shopFront`.
void navigateFromMobileDrawer(BuildContext context, String route) {
  switch (route) {
    case '/graffiti/shop':
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const GraffitiShopScreen()),
      );
      return;
    case '/graffiti/shade-card':
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const ShadeCardScreen(),
        ),
      );
      return;
    case '/try-it-yourself':
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CollectionCatalogScreen(
            title: 'Spray Lab',
            subtitle: 'Explore artist shades built for virtual & wall trials',
            categorySlug: 'graffiti-series-sprays',
          ),
        ),
      );
      return;
    case '/need/fix-a-car-scratch':
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CollectionCatalogScreen(
            title: 'Fix a Car Scratch',
            subtitle: 'Restore scratches with exact OEM factory colour match',
            categorySlug: 'automotive-sprays',
            fallbackKeyword: 'car',
          ),
        ),
      );
      return;
    case '/automotive':
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CollectionCatalogScreen(
            title: 'Shop All Automotive',
            subtitle: 'Paints, primers, lacquers & accessories for all brands',
            categorySlug: 'automotive-sprays',
            fallbackKeyword: 'auto',
          ),
        ),
      );
      return;
    case '/need/restore-wood':
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CollectionCatalogScreen(
            title: 'Wood Polish',
            subtitle: 'Nourish wood grain and restore rich natural lustre',
            categorySlug: 'wood-polish-sprays',
            fallbackKeyword: 'wood',
          ),
        ),
      );
      return;
    case '/metal-protect':
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CollectionCatalogScreen(
            title: 'Anti-Rust',
            subtitle: 'Heavy-duty corrosion barrier for exterior metals',
            categorySlug: 'metal-protection',
            fallbackKeyword: 'rust',
          ),
        ),
      );
      return;
    case '/heat-resistant':
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CollectionCatalogScreen(
            title: 'Heat Resistant',
            subtitle: 'Engine block & silencer paint withstands up to 600°C',
            categorySlug: 'high-temperature-resistant',
            fallbackKeyword: 'heat',
          ),
        ),
      );
      return;
    case '/metallic-range':
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CollectionCatalogScreen(
            title: 'Metallic Range',
            subtitle: 'Sparkling metallic flake finishes for metals & accents',
            categorySlug: 'metallic-finish',
            fallbackKeyword: 'metallic',
          ),
        ),
      );
      return;
    case '/krayon-diy-sprays':
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CollectionCatalogScreen(
            title: 'Krayon DIY Sprays',
            subtitle: '37 versatile shades for craft, home decor & upcycling',
            categorySlug: 'diy-sprays',
            fallbackKeyword: 'krayon',
          ),
        ),
      );
      return;
    case '/fluorescent-sprays':
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CollectionCatalogScreen(
            title: 'Flourescent Sprays',
            subtitle: 'High-visibility neon colours that glow under UV light',
            categorySlug: 'fluorescent-shades',
            fallbackKeyword: 'fluorescent',
          ),
        ),
      );
      return;
    case '/all-diy-sprays':
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CollectionCatalogScreen(
            title: 'All DIY Sprays',
            subtitle: 'Browse all multi-surface sprays, primers and finishes',
            categorySlug: 'diy-sprays',
            fallbackKeyword: 'krayon',
          ),
        ),
      );
      return;
    case '/about':
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AboutScreen()),
      );
      return;
    case '/login':
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    case '/account':
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AccountScreen(initialSection: 'profile'),
        ),
      );
      return;
    case '/account/orders':
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AccountScreen(initialSection: 'orders'),
        ),
      );
      return;
    case '/account/addresses':
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AccountScreen(initialSection: 'addresses'),
        ),
      );
      return;
    case '/account/wishlist':
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AccountScreen(initialSection: 'wishlist'),
        ),
      );
      return;
    case '/account/coupons':
      showOffersDrawer(context);
      return;
  }
}

class MobileNavDrawerPanel extends StatelessWidget {
  final String activeRoute;
  final VoidCallback onClose;
  final ValueChanged<String> onSelectRoute;

  // Optional overrides for testing outside ProviderScope
  final bool? isAuthenticatedOverride;
  final UserModel? userOverride;
  final VoidCallback? onLogoutOverride;

  const MobileNavDrawerPanel({
    super.key,
    this.activeRoute = '/',
    required this.onClose,
    required this.onSelectRoute,
    this.isAuthenticatedOverride,
    this.userOverride,
    this.onLogoutOverride,
  });

  String _normalizePath(String path) {
    final clean = path.split('?').first.split('#').first;
    final stripped = clean.replaceAll(RegExp(r'/+$'), '');
    return stripped.isEmpty ? '/' : stripped;
  }

  AuthProvider? _maybeAuthProvider(BuildContext context) {
    try {
      return Provider.of<AuthProvider>(context);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final panelWidth = math.min(screenW * 0.88, 384.0); // w-[88%] max-w-sm
    final normActive = _normalizePath(activeRoute);

    final auth = _maybeAuthProvider(context);
    final isAuthenticated =
        isAuthenticatedOverride ?? (auth?.isAuthenticated ?? false);
    final user = userOverride ?? auth?.user;

    return Align(
      alignment: Alignment.centerRight,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: panelWidth,
          height: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFF111111), // bg-surface
            border: Border(
              left: BorderSide(color: Colors.white.withValues(alpha: 0.09)),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.75),
                blurRadius: 32,
                offset: const Offset(-8, 0),
              ),
            ],
          ),
          child: Column(
            children: [
              // Drawer Header: Logo + Close X
              SafeArea(
                bottom: false,
                child: Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.white.withValues(alpha: 0.09),
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: onClose,
                        child: const BannaLogo(height: 32),
                      ),
                      IconButton(
                        onPressed: onClose,
                        tooltip: 'Close menu',
                        icon: const Icon(
                          LucideIcons.x,
                          size: 20,
                          color: Color(0xFFF5F5F5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Scrollable Navigation Accordions + About + Sign In / Account Section
              Expanded(
                child: SafeArea(
                  top: false,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    children: [
                      for (final section in kMobileNavSections)
                        _NavAccordionSection(
                          section: section,
                          activePath: normActive,
                          onSelectRoute: onSelectRoute,
                        ),

                      // About link
                      Container(
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: Colors.white.withValues(alpha: 0.09),
                            ),
                          ),
                        ),
                        child: InkWell(
                          onTap: () => onSelectRoute('/about'),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 12,
                            ),
                            decoration: normActive == '/about'
                                ? BoxDecoration(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.10,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    border: const Border(
                                      left: BorderSide(
                                        color: AppColors.primary,
                                        width: 2,
                                      ),
                                    ),
                                  )
                                : null,
                            child: Text(
                              'About',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: normActive == '/about'
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: normActive == '/about'
                                    ? AppColors.primary
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Last option: Sign In & Profile / Account Menu
                      _AccountMenuSection(
                        isAuthenticated: isAuthenticated,
                        user: user,
                        activePath: normActive,
                        onSelectRoute: onSelectRoute,
                        onLogout: () async {
                          if (onLogoutOverride != null) {
                            onLogoutOverride!();
                          } else {
                            await auth?.logout();
                          }
                          onClose();
                        },
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountMenuSection extends StatelessWidget {
  final bool isAuthenticated;
  final UserModel? user;
  final String activePath;
  final ValueChanged<String> onSelectRoute;
  final VoidCallback onLogout;

  const _AccountMenuSection({
    required this.isAuthenticated,
    required this.user,
    required this.activePath,
    required this.onSelectRoute,
    required this.onLogout,
  });

  String get _displayName {
    if (user?.name != null && user!.name!.trim().isNotEmpty) {
      return user!.name!.trim();
    }
    final phone = user?.phone ?? '';
    if (phone.isNotEmpty) {
      final clean = phone.replaceFirst('+91', '').trim();
      return '+91 $clean';
    }
    return 'Customer';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR ACCOUNT',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isAuthenticated
                ? _displayName
                : 'Sign in to manage orders & savings',
            style: TextStyle(
              fontSize: isAuthenticated ? 14.5 : 12,
              fontWeight: isAuthenticated ? FontWeight.w700 : FontWeight.w400,
              color: isAuthenticated ? Colors.white : const Color(0xFFA3A3A3),
            ),
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
          const SizedBox(height: 10),
          if (isAuthenticated) ...[
            _AccountActionTile(
              icon: LucideIcons.user,
              label: 'Profile',
              isActive: activePath == '/account',
              onTap: () => onSelectRoute('/account'),
            ),
            _AccountActionTile(
              icon: LucideIcons.package,
              label: 'Order history',
              isActive: activePath == '/account/orders',
              onTap: () => onSelectRoute('/account/orders'),
            ),
            _AccountActionTile(
              icon: LucideIcons.tag,
              label: 'Coupons',
              isActive: activePath == '/account/coupons',
              onTap: () => onSelectRoute('/account/coupons'),
            ),
            Divider(color: Colors.white.withValues(alpha: 0.08), height: 12),
            _AccountActionTile(
              icon: LucideIcons.mapPin,
              label: 'Saved addresses',
              isActive: activePath == '/account/addresses',
              onTap: () => onSelectRoute('/account/addresses'),
            ),
            _AccountActionTile(
              icon: LucideIcons.heart,
              label: 'Wishlist',
              isActive: activePath == '/account/wishlist',
              onTap: () => onSelectRoute('/account/wishlist'),
            ),
            const SizedBox(height: 4),
            InkWell(
              onTap: onLogout,
              borderRadius: BorderRadius.circular(10),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.logOut,
                      size: 16,
                      color: Color(0xFFFF4D4F),
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFFF4D4F),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton(
                onPressed: () => onSelectRoute('/login'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'SIGN IN / REGISTER',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _AccountActionTile(
              icon: LucideIcons.package,
              label: 'Order history',
              onTap: () => onSelectRoute('/login'),
            ),
            _AccountActionTile(
              icon: LucideIcons.tag,
              label: 'Coupons',
              onTap: () => onSelectRoute('/account/coupons'),
            ),
            _AccountActionTile(
              icon: LucideIcons.heart,
              label: 'Wishlist',
              onTap: () => onSelectRoute('/login'),
            ),
          ],
        ],
      ),
    );
  }
}

class _AccountActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _AccountActionTile({
    required this.icon,
    required this.label,
    this.isActive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: isActive
            ? BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              )
            : null,
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isActive ? Colors.white : const Color(0xFFA3A3A3),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? Colors.white : const Color(0xFFD4D4D4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavAccordionSection extends StatefulWidget {
  final MobileNavSection section;
  final String activePath;
  final ValueChanged<String> onSelectRoute;

  const _NavAccordionSection({
    required this.section,
    required this.activePath,
    required this.onSelectRoute,
  });

  @override
  State<_NavAccordionSection> createState() => _NavAccordionSectionState();
}

class _NavAccordionSectionState extends State<_NavAccordionSection> {
  // Expand all sections by default, matching mobile-nav.tsx
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final hasActiveLink = widget.section.links.any(
      (l) => l.route == widget.activePath,
    );
    final isGraffitiActive = widget.section.title == 'Graffiti' &&
        widget.activePath.startsWith('/graffiti');
    final isTitleActive = hasActiveLink || isGraffitiActive;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.09)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.section.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isTitleActive ? AppColors.primary : Colors.white,
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      LucideIcons.chevronDown,
                      size: 20,
                      color: isTitleActive ? AppColors.primary : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: _open
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final link in widget.section.links)
                          _NavLinkTile(
                            label: link.label,
                            isActive: widget.activePath == link.route,
                            onTap: () => widget.onSelectRoute(link.route),
                          ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _NavLinkTile extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavLinkTile({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
          decoration: isActive
              ? BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                  border: const Border(
                    left: BorderSide(color: AppColors.primary, width: 2),
                  ),
                )
              : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                  color: isActive
                      ? AppColors.primary
                      : const Color(0xFFA3A3A3),
                ),
              ),
              if (isActive)
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

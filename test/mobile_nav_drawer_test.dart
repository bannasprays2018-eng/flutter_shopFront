import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_shopfront/models/banner_slide.dart';
import 'package:flutter_shopfront/widgets/common/mobile_nav_drawer.dart';
import 'package:flutter_shopfront/widgets/common/shopfront_bottom_nav.dart';
import 'package:lucide_icons/lucide_icons.dart';

void main() {
  testWidgets('ShopfrontBottomNav shows Menu burger button instead of Sign In', (tester) async {
    var menuTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: ShopfrontBottomNav(
            currentIndex: 0,
            onTabSelected: (_) {},
            onMenuTap: () => menuTapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Sign In'), findsNothing);
    expect(find.text('Menu'), findsOneWidget);
    expect(find.byIcon(LucideIcons.menu), findsOneWidget);

    await tester.tap(find.text('Menu'));
    expect(menuTapped, isTrue);
  });

  testWidgets('MobileNavDrawerPanel renders all website options and Sign In at bottom when signed out', (tester) async {
    String? selectedRoute;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MobileNavDrawerPanel(
            activeRoute: '/',
            isAuthenticatedOverride: false,
            onClose: () {},
            onSelectRoute: (route) => selectedRoute = route,
          ),
        ),
      ),
    );

    for (final label in [
      'Graffiti',
      'Shop All',
      'Shade Card',
      'Spray Lab',
      'Automotive',
      'Fix a Car Scratch',
      'Shop All Automotive',
      'Wood & Metal',
      'Wood Polish',
      'Anti-Rust',
      'Heat Resistant',
      'Metallic Range',
      'DIY',
      'Krayon DIY Sprays',
      'Flourescent Sprays',
      'All DIY Sprays',
      'About',
      'YOUR ACCOUNT',
      'SIGN IN / REGISTER',
    ]) {
      await tester.scrollUntilVisible(find.text(label), 200);
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.text('SIGN IN / REGISTER'));
    expect(selectedRoute, '/login');
  });

  testWidgets('MobileNavDrawerPanel shows Profile links and Logout when authenticated', (tester) async {
    var loggedOut = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MobileNavDrawerPanel(
            activeRoute: '/',
            isAuthenticatedOverride: true,
            userOverride: UserModel(
              id: 'u1',
              name: 'Afsar',
              phone: '+919999999999',
            ),
            onLogoutOverride: () => loggedOut = true,
            onClose: () {},
            onSelectRoute: (_) {},
          ),
        ),
      ),
    );

    for (final label in [
      'Afsar',
      'Profile',
      'Order history',
      'Coupons',
      'Saved addresses',
      'Wishlist',
      'Logout',
    ]) {
      await tester.scrollUntilVisible(find.text(label), 200);
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.text('Logout'));
    expect(loggedOut, isTrue);
  });
}

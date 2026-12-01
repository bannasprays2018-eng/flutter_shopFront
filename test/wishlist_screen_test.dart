import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_shopfront/core/api_client.dart';
import 'package:flutter_shopfront/core/constants.dart';
import 'package:flutter_shopfront/providers/wishlist_provider.dart';
import 'package:flutter_shopfront/screens/wishlist_screen.dart';
import 'package:flutter_shopfront/widgets/common/shopfront_bottom_nav.dart';

class _FakeWishlistApiClient extends ApiClient {
  List<Map<String, dynamic>> serverItems;
  List<Map<String, dynamic>> catalogItems;
  final List<String> deletedIds = [];

  _FakeWishlistApiClient({
    this.serverItems = const [],
    this.catalogItems = const [],
  });

  @override
  Future<dynamic> get(String endpoint) async {
    if (endpoint.startsWith('/web/wishlist')) {
      return {
        'ids': serverItems.map((e) => e['id'].toString()).toList(),
        'items': serverItems,
      };
    }
    if (endpoint.startsWith(AppConstants.catalogProductsEndpoint)) {
      return {'data': catalogItems};
    }
    return {};
  }

  @override
  Future<dynamic> delete(String endpoint) async {
    final id = endpoint.split('/').last;
    deletedIds.add(id);
    serverItems = serverItems.where((e) => e['id'].toString() != id).toList();
    return {
      'ids': serverItems.map((e) => e['id'].toString()).toList(),
    };
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('WishlistScreen renders empty state matching website',
      (tester) async {
    final fakeApi = _FakeWishlistApiClient();
    await tester.pumpWidget(
      MaterialApp(
        home: WishlistScreen(
          apiClient: fakeApi,
          isAuthenticatedOverride: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Wishlist'), findsAtLeastNWidgets(1));
    expect(find.text('(0)'), findsOneWidget);
    expect(find.text('Your wishlist is empty'), findsOneWidget);
    expect(
      find.text('Tap the heart on any product to save it here for later.'),
      findsOneWidget,
    );
    expect(find.text('Browse products'), findsOneWidget);
    expect(find.text('Sign in to sync'), findsOneWidget);
  });

  testWidgets(
      'WishlistScreen renders authenticated items and supports removing item',
      (tester) async {
    final fakeApi = _FakeWishlistApiClient(
      serverItems: [
        {
          'id': 'p-1',
          'slug': 'crimson-red-graffiti',
          'title': 'Crimson Red 440ml',
          'category': 'Graffiti Sprays',
          'price': 249,
          'compareAt': 349,
          'accentHex': '#FF1E1E',
          'in_stock': true,
        },
        {
          'id': 'p-2',
          'slug': 'chrome-metallic',
          'title': 'Chrome Mirror Metallic',
          'category': 'Metallic Range',
          'price': 349,
          'accentHex': '#C0C0C0',
          'in_stock': true,
        },
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: WishlistScreen(
          apiClient: fakeApi,
          isAuthenticatedOverride: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('(2)'), findsOneWidget);
    expect(find.text('Crimson Red 440ml'), findsOneWidget);
    expect(find.text('Chrome Mirror Metallic'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite).first);
    await tester.pumpAndSettle();

    expect(fakeApi.deletedIds, contains('p-1'));
    expect(find.text('(1)'), findsOneWidget);
    expect(find.text('Crimson Red 440ml'), findsNothing);
    expect(find.text('Chrome Mirror Metallic'), findsOneWidget);
  });

  testWidgets('WishlistScreen resolves guest wishlist IDs from catalog',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.keyWishlist: ['guest-1'],
    });
    final fakeApi = _FakeWishlistApiClient(
      catalogItems: [
        {
          'id': 'guest-1',
          'slug': 'neon-green-fluoro',
          'title': 'Neon Green Fluorescent',
          'category': 'Fluorescent Sprays',
          'price': 299,
          'accentHex': '#39FF14',
          'in_stock': true,
        },
        {
          'id': 'other-2',
          'slug': 'other',
          'title': 'Unwishlisted Product',
          'category': 'Other',
          'price': 199,
          'in_stock': true,
        },
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: WishlistScreen(
          apiClient: fakeApi,
          isAuthenticatedOverride: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('(1)'), findsOneWidget);
    expect(find.text('Neon Green Fluorescent'), findsOneWidget);
    expect(find.text('Unwishlisted Product'), findsNothing);
    expect(
      find.text('Sign in to sync your wishlist across devices.'),
      findsOneWidget,
    );
  });

  testWidgets('ShopfrontBottomNav displays live wishlist badge count',
      (tester) async {
    final fakeApi = _FakeWishlistApiClient(
      serverItems: [
        {'id': 'p-1', 'slug': 'a', 'title': 'Item A', 'price': 200},
        {'id': 'p-2', 'slug': 'b', 'title': 'Item B', 'price': 250},
      ],
    );
    final provider = WishlistProvider(apiClient: fakeApi, preloadLocal: false);
    await provider.sync(isAuthenticated: true, force: true);

    await tester.pumpWidget(
      ChangeNotifierProvider<WishlistProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            bottomNavigationBar: ShopfrontBottomNav(
              currentIndex: 0,
              onTabSelected: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('2'), findsOneWidget);
    provider.dispose();
  });
}

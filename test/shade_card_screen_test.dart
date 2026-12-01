import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_shopfront/core/api_client.dart';
import 'package:flutter_shopfront/screens/shade_card_screen.dart';

class _FakeShadeApiClient extends ApiClient {
  @override
  Future<dynamic> get(String endpoint) async {
    return {
      'status': 'success',
      'data': [
        {
          'id': 's1',
          'title': 'Solar Flare',
          'slug': 'solar-flare',
          'price': 349,
          'product_code': 'BN-001',
          'color_family': 'yellow',
          'finish': 'gloss',
          'accentHex': '#FFD400',
          'in_stock': true,
          'variants': [
            {
              'id': 'v1',
              'title': 'Single 400ml Can',
              'price': 349,
              'hex_code': '#FFD400',
            },
          ],
        },
        {
          'id': 's2',
          'title': 'Acid Lime',
          'slug': 'acid-lime',
          'price': 399,
          'product_code': 'BN-002',
          'color_family': 'green',
          'finish': 'fluoro',
          'accentHex': '#9FFF00',
          'in_stock': true,
          'variants': [
            {
              'id': 'v2',
              'title': 'Single 400ml Can',
              'price': 399,
              'hex_code': '#9FFF00',
            },
          ],
        },
        {
          'id': 's3',
          'title': 'Carbon Black',
          'slug': 'carbon-black',
          'price': 349,
          'product_code': 'BN-003',
          'color_family': 'black',
          'finish': 'matte',
          'accentHex': '#0B0B0B',
          'in_stock': false,
          'variants': [],
        },
      ],
    };
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('ShadeCardScreen renders hero, filters, swatch grid, stepper, and floating palette bar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ShadeCardScreen(apiClient: _FakeShadeApiClient()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ORDER BY SHADE CARD'), findsOneWidget);
    expect(find.text('3 Results'), findsOneWidget);
    expect(find.text('Solar Flare'), findsOneWidget);
    expect(find.text('Acid Lime'), findsOneWidget);
    expect(find.text('Carbon Black'), findsOneWidget);
    expect(find.text('FLUORO'), findsOneWidget);
    expect(find.text('Notify me'), findsOneWidget);

    // Add to Cart turns into Stepper and reveals Floating Palette Bar
    await tester.tap(find.text('Add to Cart').first);
    await tester.pumpAndSettle();

    expect(find.text('1 SHADES SELECTED'), findsOneWidget);
    expect(find.text('ADD TO CART'), findsOneWidget);

    // Increase quantity via stepper +
    await tester.tap(find.text('+').first);
    await tester.pumpAndSettle();
    expect(find.text('2 SHADES SELECTED'), findsOneWidget);

    // Filter sheet opens and filters by Yellow
    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();

    expect(find.text('All Colours'), findsOneWidget);
    await tester.tap(find.text('Yellow'));
    await tester.pumpAndSettle();

    expect(find.text('SHOW 1 RESULTS'), findsOneWidget);
    await tester.tap(find.text('SHOW 1 RESULTS'));
    await tester.pumpAndSettle();

    expect(find.text('1 Results'), findsOneWidget);
    expect(find.text('Solar Flare'), findsOneWidget);
    expect(find.text('Acid Lime'), findsNothing);
  });
}

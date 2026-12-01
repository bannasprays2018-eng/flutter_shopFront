import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_shopfront/core/api_client.dart';
import 'package:flutter_shopfront/screens/automotive_shop_screen.dart';

class _FakeAutomotiveApiClient extends ApiClient {
  @override
  Future<dynamic> get(String endpoint) async {
    if (endpoint.contains('/web/reviews/')) return [];
    if (endpoint.contains('category_slug=pre-coat')) {
      return {
        'status': 'success',
        'data': [
          {
            'id': 'p1',
            'title': 'Grey Primer - High-Performance Base Coat',
            'slug': 'grey-primer',
            'price': 199,
            'primary_image': 'https://example.com/grey-primer.png',
            'category': 'Pre-Coat - Primer',
            'in_stock': true,
          },
        ],
      };
    }
    if (endpoint.contains('category_slug=lacquer')) {
      return {
        'status': 'success',
        'data': [
          {
            'id': 'l1',
            'title': 'Lacquer - Premium Clear Coat Spray',
            'slug': 'lacquer-clear-coat',
            'price': 199,
            'primary_image': 'https://example.com/lacquer.png',
            'category': 'Top Coat - Lacquer',
            'in_stock': true,
          },
        ],
      };
    }
    return {
      'status': 'success',
      'data': [
        {
          'id': 'a1',
          'title': 'Passion Red Automotive Spray Paint for Hyundai',
          'slug': 'passion-red-hyundai',
          'price': 319,
          'primary_image': 'https://example.com/hyundai.jpg',
          'category': 'Automotive Sprays',
          'in_stock': true,
        },
      ],
    };
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('AutomotiveShopScreen renders all website sections in order', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AutomotiveShopScreen(apiClient: _FakeAutomotiveApiClient()),
      ),
    );
    await tester.pumpAndSettle();

    // 1. AutoBrandsGrid
    expect(find.textContaining('Your car.', findRichText: true), findsOneWidget);
    expect(find.text('Colour-matched paints by car manufacturer'), findsOneWidget);

    // 2. AutoPrimers ("Find your car's finish")
    expect(find.textContaining('Find your car', findRichText: true), findsOneWidget);
    expect(find.text('Grey Primer - High-Performance Base Coat'), findsOneWidget);

    await tester.tap(find.text('Lacquer').last);
    await tester.pumpAndSettle();
    expect(find.text('Lacquer - Premium Clear Coat Spray'), findsOneWidget);

    await tester.tap(find.text('Hyundai').last);
    await tester.pumpAndSettle();
    expect(find.text('Passion Red Automotive Spray Paint for Hyundai'), findsOneWidget);

    // 3. AutoFeatures
    await tester.scrollUntilVisible(find.textContaining('Why choose Banna', findRichText: true), 300);
    expect(find.textContaining('automotive', findRichText: true), findsWidgets);

    // 4. Video
    await tester.scrollUntilVisible(find.textContaining('automobile sprays', findRichText: true), 300);
    expect(find.text('Fix a Car Scratch — step by step'), findsOneWidget);

    // 5. Before / After
    await tester.scrollUntilVisible(find.textContaining('like new', findRichText: true), 300);
    expect(find.text('BEFORE'), findsOneWidget);
    expect(find.text('AFTER'), findsOneWidget);

    // 6. AutoUGC via CustomerReviewsCarousel
    await tester.scrollUntilVisible(find.textContaining('Real projects.', findRichText: true), 300);
    expect(find.textContaining('Real results.', findRichText: true), findsOneWidget);
  });
}

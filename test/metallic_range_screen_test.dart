import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_shopfront/core/api_client.dart';
import 'package:flutter_shopfront/screens/metallic_range_screen.dart';

class _FakeMetallicApiClient extends ApiClient {
  final bool includeReviews;

  _FakeMetallicApiClient({this.includeReviews = true});

  @override
  Future<dynamic> get(String endpoint) async {
    if (endpoint.contains('/web/reviews/')) {
      if (!includeReviews) return [];
      return [
        {
          'id': 'mr-1',
          'author_name': '@chrome.artist',
          'body': 'Super reflective gold coat on my frame!',
          'product_name': 'Krayon Gold Finish Spray',
          'product_slug': 'krayon-gold-finish-spray-paint-metallic-finish',
          'product_image': 'https://example.com/gold.png',
          'photos': ['https://example.com/ugc-gold.webp'],
        },
      ];
    }
    if (endpoint.contains('category_slug=metallic-finish')) {
      return {
        'status': 'success',
        'data': [
          {
            'id': 'met-gold',
            'title': 'Krayon Gold Finish Metallic Spray',
            'slug': 'krayon-gold-finish-spray-paint-metallic-finish',
            'price': 349,
            'primary_image': 'https://example.com/gold.png',
            'category': 'Metallic Range',
            'in_stock': true,
          },
        ],
      };
    }
    return {'status': 'success', 'data': []};
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('MetallicRangeScreen renders hero, carousel, features, and UGC',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MetallicRangeScreen(apiClient: _FakeMetallicApiClient()),
      ),
    );
    await tester.pumpAndSettle();

    // 1 & 2. Hero + MetallicCarousel
    expect(find.textContaining('metallic finish', findRichText: true),
        findsWidgets);
    expect(find.text('Krayon Gold Finish Metallic Spray'), findsOneWidget);

    // 3. MetallicFeatures
    await tester.scrollUntilVisible(
      find.textContaining('stand out', findRichText: true),
      300,
    );
    expect(
      find.text('Smooth metallic shine with a premium finish'),
      findsOneWidget,
    );

    // 4. MetallicUgc (loaded from reviews endpoint)
    await tester.scrollUntilVisible(
      find.textContaining('Finish like perfection.', findRichText: true),
      300,
    );
    expect(find.text('chrome.artist'), findsOneWidget);
  });

  testWidgets('MetallicRangeScreen hides UGC when reviews list is empty',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MetallicRangeScreen(
          apiClient: _FakeMetallicApiClient(includeReviews: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Finish like perfection.', findRichText: true),
        findsNothing);
  });
}

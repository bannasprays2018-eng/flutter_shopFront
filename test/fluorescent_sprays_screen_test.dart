import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_shopfront/core/api_client.dart';
import 'package:flutter_shopfront/screens/fluorescent_sprays_screen.dart';

class _FakeFluoApiClient extends ApiClient {
  @override
  Future<dynamic> get(String endpoint) async {
    if (endpoint.contains('/web/reviews/')) return [];
    if (endpoint.contains('category_slug=fluorescent-shades')) {
      return {
        'status': 'success',
        'data': [
          {
            'id': 'flou-green',
            'title': 'Krayon Fluorescent Green 400ml',
            'slug': 'krayon-fluorescent-green-spray-paint-400ml',
            'price': 299,
            'primary_image': 'https://example.com/flou-green.png',
            'category': 'Fluorescent Sprays',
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

  testWidgets('FluorescentSpraysScreen renders all website sections in order',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FluorescentSpraysScreen(apiClient: _FakeFluoApiClient()),
      ),
    );
    await tester.pumpAndSettle();

    // 1 & 2. Hero + FluorescentCarousel
    expect(find.textContaining('Go Neon', findRichText: true), findsOneWidget);
    expect(find.text('Krayon Fluorescent Green 400ml'), findsOneWidget);

    // 3. FluorescentFeatures
    await tester.scrollUntilVisible(
      find.textContaining('fluorescent?', findRichText: true),
      300,
    );
    expect(
      find.text(
        'Bright, high-impact colours that make every project stand out',
      ),
      findsOneWidget,
    );

    // 4. DiySteps
    await tester.scrollUntilVisible(
      find.textContaining('neon finish', findRichText: true),
      300,
    );
    expect(find.text('WHITE BASE'), findsOneWidget);
    expect(find.text('EVEN COVERAGE'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('THIN, EVEN PASSES'), 300);
    expect(find.text('10-MINUTE DRY TIME'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('UV & WEATHER PROTECTION'), 300);
    expect(find.text('ADDED DURABILITY'), findsOneWidget);

    // 5. FluorescentUGC
    await tester.scrollUntilVisible(
      find.textContaining('in action', findRichText: true),
      300,
    );
    expect(find.text('art_by_aarav'), findsOneWidget);
  });
}

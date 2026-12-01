import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_shopfront/core/api_client.dart';
import 'package:flutter_shopfront/screens/krayon_diy_sprays_screen.dart';

class _FakeDiyApiClient extends ApiClient {
  @override
  Future<dynamic> get(String endpoint) async {
    if (endpoint.contains('/web/reviews/')) {
      return [
        {
          'id': 'diy-rev-1',
          'author_name': '@craft.studio',
          'body': 'Repainted my terracotta pots cleanly!',
          'product_name': 'Krayon Matte Amber Yellow',
          'product_slug': 'krayon-amber-yellow',
          'product_image': 'https://example.com/diy-amber.png',
          'photos': ['https://example.com/diy-ugc.webp'],
        },
      ];
    }
    if (endpoint.contains('/web/catalog/bestsellers')) {
      return {
        'status': 'success',
        'data': {
          'diy': [
            {
              'id': 'diy-1',
              'title': 'Krayon Matte Yellow 400ml',
              'slug': 'krayon-matte-yellow',
              'price': 249,
              'primary_image': 'https://example.com/diy1.png',
              'category': 'DIY Sprays',
              'in_stock': true,
            },
          ],
          'metallic': [
            {
              'id': 'met-1',
              'title': 'Krayon Metallic Gold',
              'slug': 'krayon-metallic-gold',
              'price': 349,
              'primary_image': 'https://example.com/met1.png',
              'category': 'Metallic',
              'in_stock': true,
            },
          ],
        },
      };
    }
    return {'status': 'success', 'data': []};
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('KrayonDiySpraysScreen renders hero, tabs, features, steps, and UGC',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: KrayonDiySpraysScreen(apiClient: _FakeDiyApiClient()),
      ),
    );
    await tester.pumpAndSettle();

    // 1 & 2. Hero + DiyRangeCarousel + Tab Switching
    expect(find.textContaining('with every spray', findRichText: true),
        findsOneWidget);
    expect(find.text('DIY'), findsOneWidget);
    expect(find.text('METALLIC'), findsOneWidget);
    expect(find.text('FLUORESCENT'), findsOneWidget);
    expect(find.text('HEAT RESISTANT'), findsOneWidget);
    expect(find.text('Krayon Matte Yellow 400ml'), findsOneWidget);

    await tester.tap(find.text('METALLIC'));
    await tester.pumpAndSettle();
    expect(find.text('Krayon Metallic Gold'), findsOneWidget);

    // 3. DiyFeatures
    await tester.scrollUntilVisible(
      find.textContaining('more possibilities', findRichText: true),
      300,
    );
    expect(
      find.text(
        'Versatile spray paints for home projects, touch-ups and creative DIY',
      ),
      findsOneWidget,
    );

    // 4. DiySteps
    await tester.scrollUntilVisible(
      find.textContaining('Recreate.', findRichText: true),
      300,
    );
    expect(find.text('Instant refresh'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Many Surfaces.', findRichText: true),
      300,
    );
    expect(find.text('Rubber'), findsOneWidget);
    expect(find.text('Plastic'), findsOneWidget);

    // 5. DiyUGC
    await tester.scrollUntilVisible(
      find.textContaining('Real results.', findRichText: true),
      300,
    );
    expect(find.text('craft.studio'), findsOneWidget);
  });
}

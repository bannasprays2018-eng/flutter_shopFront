import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_shopfront/core/api_client.dart';
import 'package:flutter_shopfront/screens/heat_resistant_screen.dart';

class _FakeHeatApiClient extends ApiClient {
  final bool emptySearch;

  _FakeHeatApiClient({this.emptySearch = false});

  @override
  Future<dynamic> get(String endpoint) async {
    if (endpoint.contains('/web/reviews/')) return [];
    if (endpoint.contains('search=heat')) {
      if (emptySearch) {
        return {'status': 'success', 'data': []};
      }
      return {
        'status': 'success',
        'data': [
          {
            'id': 'hr-matte-black',
            'title': 'Krayon Heat Resistant Matte Black',
            'slug': 'krayon-heat-resistant-spray-paint-matte-black-400ml',
            'price': 349,
            'primary_image': 'https://example.com/hr-black.png',
            'category': 'Heat Resistant',
            'in_stock': true,
          },
        ],
      };
    }
    if (endpoint.contains('category_slug=high-temperature-resistant')) {
      return {
        'status': 'success',
        'data': [
          {
            'id': 'hr-silver',
            'title': 'Krayon Heat Resistant Silver',
            'slug': 'krayon-heat-resistant-spray-paint-silver-400ml',
            'price': 349,
            'primary_image': 'https://example.com/hr-silver.png',
            'category': 'Heat Resistant',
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

  testWidgets('HeatResistantScreen renders all website sections in order',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HeatResistantScreen(apiClient: _FakeHeatApiClient()),
      ),
    );
    await tester.pumpAndSettle();

    // 1 & 2. Hero + HeatCarousel
    expect(find.text('Heat Resistant Sprays'), findsOneWidget);
    expect(find.text('Krayon Heat Resistant Matte Black'), findsOneWidget);

    // 3. HeatFeatures
    await tester.scrollUntilVisible(
      find.textContaining('heat resistant', findRichText: true),
      300,
    );
    expect(
      find.text(
        'Built to handle high temperatures with reliable, lasting protection',
      ),
      findsOneWidget,
    );

    // 4. HeatSteps
    await tester.scrollUntilVisible(
      find.textContaining('heat-resistant finish', findRichText: true),
      300,
    );
    expect(find.text('Clean the surface'), findsOneWidget);
    expect(find.text('Remove rust & old coatings'), findsOneWidget);
    expect(find.text('Dry thoroughly'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Built for high heat'), 300);
    expect(find.text('Spray in light coats'), findsOneWidget);
    expect(find.text('Helps prevent corrosion'), findsOneWidget);

    // 5. HeatUGC
    await tester.scrollUntilVisible(
      find.textContaining('extreme heat', findRichText: true),
      300,
    );
    expect(find.text('bbq.master'), findsOneWidget);
  });

  testWidgets('HeatResistantScreen falls back to category_slug when search is empty',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HeatResistantScreen(
          apiClient: _FakeHeatApiClient(emptySearch: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Heat Resistant Sprays'), findsOneWidget);
    expect(find.text('Krayon Heat Resistant Silver'), findsOneWidget);
  });
}

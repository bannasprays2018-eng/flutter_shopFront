import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_shopfront/core/api_client.dart';
import 'package:flutter_shopfront/screens/all_diy_sprays_screen.dart';

class _FakeAllDiyApiClient extends ApiClient {
  @override
  Future<dynamic> get(String endpoint) async {
    if (endpoint.contains('category_slug=diy-sprays')) {
      return {
        'status': 'success',
        'data': [
          {
            'id': 'm1',
            'title': 'Krayon Gold Finish Spray',
            'slug': 'krayon-gold-finish-spray-paint-metallic-finish',
            'price': 349,
            'primary_image': 'https://example.com/gold.png',
            'category': 'Metallic Finish',
            'in_stock': true,
          },
          {
            'id': 'f1',
            'title': 'Krayon Fluorescent Green Spray',
            'slug': 'krayon-fluorescent-green-400ml',
            'price': 299,
            'primary_image': 'https://example.com/flou-green.png',
            'category': 'Fluorescent Shades',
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

  testWidgets('AllDiySpraysScreen renders bubbles, catalog filter, and 3 steps',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AllDiySpraysScreen(apiClient: _FakeAllDiyApiClient()),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Catalog Title & Category Bubbles
    await tester.scrollUntilVisible(find.text('Shop Krayon DIY'), 300);
    expect(find.text('METALLIC'), findsOneWidget);
    expect(find.text('FLUORESCENT'), findsOneWidget);
    expect(find.text('Krayon Gold Finish Spray'), findsOneWidget);

    // Switch bubble to Fluorescent
    await tester.tap(find.text('FLUORESCENT'));
    await tester.pumpAndSettle();
    expect(find.text('Krayon Fluorescent Green Spray'), findsOneWidget);

    // 3. DiySteps ("From idea to finish in 3 steps")
    await tester.scrollUntilVisible(
      find.textContaining('3 steps', findRichText: true),
      300,
    );
    expect(find.text('Clean Base'), findsOneWidget);
    expect(find.text('Light Scuffing'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Multiple Light Passes'), 300);
    expect(find.text('Fast Drying Acrylic'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('UV & Weather Protection'), 300);
    expect(find.text('Durable Shield'), findsOneWidget);
  });
}

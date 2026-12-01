import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_shopfront/core/api_client.dart';
import 'package:flutter_shopfront/screens/try_it_yourself_screen.dart';
import 'package:flutter_shopfront/widgets/spray_lab/try_and_spray.dart';

class _FakeTryApiClient extends ApiClient {
  @override
  Future<dynamic> get(String endpoint) async {
    if (endpoint.contains('category_slug=graffiti-series-sprays')) {
      return {
        'status': 'success',
        'data': [
          {
            'id': 'bn-apricot',
            'title': 'Apricot - Art Series Acrylic Spray Paint by Banna',
            'slug': 'apricot-art-series',
            'price': 349,
            'primary_image': 'https://example.com/apricot.png',
            'category': 'Graffiti Series Sprays',
            'accentHex': '#FBCEB1',
            'in_stock': true,
          },
          {
            'id': 'bn-kiwi-dark',
            'title': 'Kiwi Dark - Art Series Acrylic Spray Paint by Banna',
            'slug': 'kiwi-dark-art-series',
            'price': 349,
            'primary_image': 'https://example.com/kiwi.png',
            'category': 'Graffiti Series Sprays',
            'accentHex': '#1E5631',
            'in_stock': true,
          },
          {
            'id': 'shirt-skip',
            'title': 'Banna Graffiti T-Shirt',
            'slug': 'banna-merchandise-tee',
            'price': 799,
            'primary_image': 'https://example.com/shirt.png',
            'category': 'Merchandise',
            'in_stock': true,
          },
        ],
      };
    }
    return {'items': []};
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets(
      'TryItYourselfScreen renders TryAndSpray, Landscape launch, Recently Tried, and Range cards',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TryItYourselfScreen(apiClient: _FakeTryApiClient()),
      ),
    );
    await tester.pumpAndSettle();

    // 1 & 2. Create before you spray + TryAndSpray studio component
    await tester.scrollUntilVisible(
      find.textContaining('you spray', findRichText: true),
      300,
    );
    expect(find.byType(TryAndSpray), findsOneWidget);
    expect(find.text('Quick Spray Lab Guide'), findsOneWidget);
    expect(find.text('Landscape'), findsOneWidget);

    await tester.tap(find.text('Tap to Start Spraying'));
    await tester.pumpAndSettle();
    expect(find.text('Scroll Page'), findsOneWidget);

    // 3. Recently tried spray paints
    await tester.scrollUntilVisible(
      find.textContaining('spray paints', findRichText: true),
      300,
    );
    expect(find.text('ALL'), findsOneWidget);
    expect(
      find.text('Apricot - Art Series Acrylic Spray Paint by Banna'),
      findsOneWidget,
    );
    expect(find.text('Banna Graffiti T-Shirt'), findsNothing);

    // 4. Explore the Banna range (ShopByCategory)
    await tester.scrollUntilVisible(
      find.textContaining('range', findRichText: true),
      300,
    );
    expect(
      find.text('Find the right spray paint for every surface and project'),
      findsOneWidget,
    );
  });
}

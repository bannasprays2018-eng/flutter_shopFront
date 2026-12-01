import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_shopfront/core/api_client.dart';
import 'package:flutter_shopfront/screens/restore_wood_screen.dart';

class _FakeWoodApiClient extends ApiClient {
  @override
  Future<dynamic> get(String endpoint) async {
    if (endpoint.contains('/web/reviews/')) return [];
    return {
      'status': 'success',
      'data': [
        {
          'id': 'w1',
          'title': 'Walnut Wood Polish Spray Can',
          'slug': 'walnut-wood-polish-spray',
          'price': 349,
          'primary_image': 'https://example.com/walnut.jpg',
          'category': 'Wood Polish Sprays',
          'in_stock': true,
        },
        {
          'id': 'w2',
          'title': 'Sanding Sealer Base Coat for Wood',
          'slug': 'sanding-sealer-wood',
          'price': 299,
          'primary_image': 'https://example.com/sealer.jpg',
          'category': 'Wood Polish Sprays',
          'in_stock': true,
        },
      ],
    };
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('RestoreWoodScreen renders all website sections in order', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RestoreWoodScreen(apiClient: _FakeWoodApiClient()),
      ),
    );
    await tester.pumpAndSettle();

    // Wood Polish carousel & filter tabs
    expect(find.textContaining('Bring out', findRichText: true), findsOneWidget);
    expect(find.text('All Finishes'), findsOneWidget);
    expect(find.text('Sanding Sealer'), findsOneWidget);
    expect(find.text('Walnut Wood Polish Spray Can'), findsOneWidget);

    await tester.tap(find.text('Sanding Sealer'));
    await tester.pumpAndSettle();
    expect(find.text('Sanding Sealer Base Coat for Wood'), findsOneWidget);
    expect(find.text('Walnut Wood Polish Spray Can'), findsNothing);

    // 3 Wood Steps
    await tester.scrollUntilVisible(find.textContaining('made simple', findRichText: true), 300);
    expect(find.textContaining('Prepare the', findRichText: true), findsOneWidget);
    expect(find.textContaining('Lock in the Finish', findRichText: true), findsOneWidget);

    // Transformation Before/After slider
    await tester.scrollUntilVisible(find.textContaining('transformation', findRichText: true), 300);
    expect(find.text('RED BROWN FINISH'), findsOneWidget);
    expect(find.text('WATCH STEP BY STEP GUIDE'), findsOneWidget);

    await tester.tap(find.text('WALNUT WOOD POLISH'));
    await tester.pumpAndSettle();

    // WoodUGC via CustomerReviewsCarousel
    await tester.scrollUntilVisible(find.textContaining('What our', findRichText: true), 300);
    expect(find.textContaining('customers say', findRichText: true), findsOneWidget);
  });
}

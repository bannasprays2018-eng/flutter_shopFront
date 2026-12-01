import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_shopfront/core/api_client.dart';
import 'package:flutter_shopfront/screens/fix_car_scratch_screen.dart';

class _FakeFixCarApiClient extends ApiClient {
  @override
  Future<dynamic> get(String endpoint) async {
    if (endpoint.contains('/web/reviews/')) return [];
    return {
      'status': 'success',
      'data': [
        {
          'id': 'a1',
          'title': 'Ebony Black Hyundai Automotive Spray Paint',
          'slug': 'ebony-black-hyundai',
          'price': 399,
          'primary_image': 'https://example.com/can.jpg',
          'category': 'Automotive Sprays',
          'in_stock': true,
        },
        {
          'id': 'a2',
          'title': 'Taffeta White Honda Automotive Spray Paint',
          'slug': 'taffeta-white-honda',
          'price': 399,
          'primary_image': 'https://example.com/can2.jpg',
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

  testWidgets('FixCarScratchScreen renders all website sections in order', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FixCarScratchScreen(apiClient: _FakeFixCarApiClient()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Spray. Drive. Shine.', findRichText: true), findsOneWidget);
    expect(find.text('All Brands'), findsOneWidget);
    expect(find.text('Hyundai'), findsOneWidget);
    expect(find.text('Ebony Black Hyundai Automotive Spray Paint'), findsOneWidget);

    await tester.tap(find.text('Hyundai'));
    await tester.pumpAndSettle();
    expect(find.text('Ebony Black Hyundai Automotive Spray Paint'), findsOneWidget);
    expect(find.text('Taffeta White Honda Automotive Spray Paint'), findsNothing);

    await tester.scrollUntilVisible(find.textContaining('perfect finish', findRichText: true), 300);
    expect(find.textContaining('Exact Shade', findRichText: true), findsOneWidget);

    await tester.scrollUntilVisible(find.textContaining('like new', findRichText: true), 300);
    expect(find.text('BEFORE'), findsOneWidget);
    expect(find.text('AFTER'), findsOneWidget);

    await tester.scrollUntilVisible(find.textContaining('automobile sprays', findRichText: true), 300);
    expect(find.text('Fix a Car Scratch — step by step'), findsOneWidget);

    await tester.scrollUntilVisible(find.textContaining('people who use it', findRichText: true), 300);
    await tester.scrollUntilVisible(find.textContaining('Your colour.', findRichText: true), 300);
    await tester.scrollUntilVisible(find.textContaining('got answers', findRichText: true), 300);
    await tester.scrollUntilVisible(find.textContaining('Why choose Banna', findRichText: true), 300);
  });
}

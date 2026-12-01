import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_shopfront/core/api_client.dart';
import 'package:flutter_shopfront/screens/metal_protect_screen.dart';

class _FakeMetalApiClient extends ApiClient {
  @override
  Future<dynamic> get(String endpoint) async {
    if (endpoint.contains('/web/reviews/')) return [];
    if (endpoint.contains('metal-protection?')) {
      return {'status': 'success', 'data': []};
    }
    if (endpoint.endsWith('1b811b17-6265-4259-b87d-cd9897dda3df')) {
      return {
        'id': '1b811b17-6265-4259-b87d-cd9897dda3df',
        'title': 'TS 50 Anti Rust Spray 440ml',
        'slug': 'ts-50-anti-rust-spray-440ml',
        'price': 299,
        'primary_image': 'https://example.com/ts50-440.png',
        'category': 'Metal Protection',
        'in_stock': true,
      };
    }
    return {
      'status': 'success',
      'data': [
        {
          'id': 'm1',
          'title': 'TS 50 Anti Rust Spray 110ml',
          'slug': 'ts-50-anti-rust-spray-110ml',
          'price': 149,
          'primary_image': 'https://example.com/ts50-110.png',
          'category': 'Metal Protection',
          'in_stock': true,
        },
        {
          'id': 'hr1',
          'title': 'Heat Resistant Spray Black',
          'slug': 'heat-resistant-black',
          'price': 399,
          'primary_image': 'https://example.com/hr.png',
          'category': 'Heat Resistant',
          'in_stock': true,
        },
      ],
    };
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('MetalProtectScreen renders all website sections in order', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MetalProtectScreen(apiClient: _FakeMetalApiClient()),
      ),
    );
    await tester.pumpAndSettle();

    // 1 & 2. Hero + MetalCarousel
    expect(find.textContaining('Stop rust', findRichText: true), findsWidgets);
    expect(find.text('TS 50 Anti Rust Spray 110ml'), findsOneWidget);
    expect(find.text('TS 50 Anti Rust Spray 440ml'), findsOneWidget);
    expect(find.text('Heat Resistant Spray Black'), findsNothing);

    // 3. MetalFeatures
    await tester.scrollUntilVisible(find.textContaining('protect longer', findRichText: true), 300);
    expect(
      find.text('Fight rust & help prevent future corrosion with Banna Anti-Rust Sprays'),
      findsOneWidget,
    );

    // 4. MetalSteps
    await tester.scrollUntilVisible(find.textContaining('2 simple steps', findRichText: true), 300);
    expect(find.text('Check the surface'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Protective Barrier'), 300);
    expect(find.text('Locks Out Moisture'), findsOneWidget);

    // 5. MetalUGC
    await tester.scrollUntilVisible(find.textContaining('See it', findRichText: true), 300);
    expect(find.textContaining('in action', findRichText: true), findsOneWidget);
  });
}

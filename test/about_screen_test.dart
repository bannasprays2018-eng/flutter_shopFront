import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_shopfront/core/api_client.dart';
import 'package:flutter_shopfront/screens/about_screen.dart';

class _FakeAboutApiClient extends ApiClient {
  @override
  Future<dynamic> get(String endpoint) async => {'sections': []};
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('AboutScreen renders all active website sections', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AboutScreen(apiClient: _FakeAboutApiClient()),
      ),
    );
    await tester.pumpAndSettle();

    // 1 & 2. AboutHero + AboutFounder
    await tester.scrollUntilVisible(
      find.textContaining('behind Banna', findRichText: true),
      300,
    );
    expect(find.text('FOUNDER & CREATOR'), findsOneWidget);
    expect(find.text('Amogh Vishwanath'), findsOneWidget);
    expect(
      find.textContaining('Technosprayon', findRichText: true),
      findsOneWidget,
    );

    // 3. AboutStoryCards
    await tester.scrollUntilVisible(
      find.textContaining('go further', findRichText: true),
      300,
    );
    expect(find.text('COLOUR FOR\nEVERY KIND\nOF CREATION'), findsOneWidget);

    // 4. AboutCultureCards
    await tester.scrollUntilVisible(
      find.textContaining('creative culture', findRichText: true),
      300,
    );
    expect(find.text('Brands, Events & Creative Collaborations'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Artist Collaborations'),
      300,
    );

    // 5. AboutVideo
    await tester.scrollUntilVisible(find.text('This is Banna.'), 300);
    expect(find.text('BRAND FILM'), findsOneWidget);
    expect(find.text('Colour, creativity, community.'), findsOneWidget);
  });
}

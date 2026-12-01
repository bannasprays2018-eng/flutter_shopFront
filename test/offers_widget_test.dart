import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_shopfront/core/api_client.dart';
import 'package:flutter_shopfront/core/constants.dart';
import 'package:flutter_shopfront/models/public_coupon.dart';
import 'package:flutter_shopfront/widgets/home/coupon_card.dart';
import 'package:flutter_shopfront/widgets/home/offers_drawer.dart';
import 'package:flutter_shopfront/widgets/home/sticky_offers_button.dart';

class _FakeApiClient extends ApiClient {
  final Future<dynamic> Function(String endpoint) handler;

  _FakeApiClient(this.handler);

  @override
  Future<dynamic> get(String endpoint) => handler(endpoint);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('StickyOffersButton', () {
    testWidgets('renders vertical Offers label and scalloped % badge when visible', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StickyOffersButton(
              visible: true,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Offers'), findsOneWidget);
      expect(find.byType(ScallopPercentBadge), findsOneWidget);

      await tester.tap(find.text('Offers'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('hides completely when visible is false', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StickyOffersButton(
              visible: false,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Offers'), findsNothing);
      expect(find.byType(ScallopPercentBadge), findsNothing);
    });

    testWidgets('vertical drag repositions button and persists topPct', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 800,
              child: StickyOffersButton(
                visible: true,
                onTap: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final initialCenter = tester.getCenter(find.text('Offers'));
      await tester.drag(find.text('Offers'), const Offset(0, -160));
      await tester.pumpAndSettle();

      final nextCenter = tester.getCenter(find.text('Offers'));
      expect(nextCenter.dy, lessThan(initialCenter.dy));

      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getDouble(AppConstants.keyOffersButtonYPct);
      expect(saved, isNotNull);
      expect(saved!, lessThan(74.0));
    });
  });

  group('CouponCard', () {
    const sampleCoupon = PublicCoupon(
      id: '1',
      code: 'BANNA10',
      type: 'percentage',
      value: 10,
      minOrderAmount: 499,
      maxDiscountAmount: 300,
      title: '10% off upto ₹300',
      description: 'Valid on orders above ₹499',
      expiresOn: '17 Oct 2026',
      terms: [
        'Minimum cart value must be ₹499 or higher.',
        'Maximum discount is capped at ₹300.',
      ],
    );

    testWidgets('displays details, copies code on tap, and toggles T&C', (tester) async {
      String? copiedClipboard;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedClipboard = (call.arguments as Map)['text'] as String?;
        }
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CouponCard(coupon: sampleCoupon),
            ),
          ),
        ),
      );

      expect(find.text('BANNA10'), findsOneWidget);
      expect(find.text('10% off upto ₹300'), findsOneWidget);
      expect(find.text('Valid on orders above ₹499'), findsOneWidget);
      expect(find.text('COPY'), findsOneWidget);
      expect(find.text('View T&C'), findsOneWidget);

      await tester.tap(find.text('COPY'));
      await tester.pump();

      expect(copiedClipboard, 'BANNA10');
      expect(find.text('COPIED!'), findsOneWidget);

      await tester.tap(find.text('View T&C'));
      await tester.pumpAndSettle();

      expect(find.text('Hide T&C'), findsOneWidget);
      expect(find.text('Terms & Conditions:'), findsOneWidget);
      expect(find.text('Minimum cart value must be ₹499 or higher.'), findsOneWidget);

      // Advance past copy reset timer so no pending timers fail the test
      await tester.pump(const Duration(seconds: 3));
    });
  });

  group('OffersDrawerPanel', () {
    testWidgets('fetches and renders coupons from /web/catalog/coupons', (tester) async {
      final fakeApi = _FakeApiClient((endpoint) async {
        expect(endpoint, AppConstants.catalogCouponsEndpoint);
        return {
          'status': 'success',
          'total': 1,
          'data': [
            {
              'id': 'c1',
              'code': 'FLAT100',
              'type': 'flat',
              'value': 100,
              'min_order_amount': 499,
              'title': 'Flat ₹100 off',
              'description': 'Valid on orders above ₹499',
              'expires_on': '31 Dec 2026',
              'terms': ['Applicable once per user per order.'],
            },
          ],
        };
      });

      var closed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: OffersDrawerPanel(
            apiClient: fakeApi,
            onClose: () => closed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Available Coupons (1)', findRichText: true), findsOneWidget);
      expect(find.text('FLAT100'), findsOneWidget);
      expect(find.text('Flat ₹100 off'), findsOneWidget);

      await tester.tap(find.byTooltip('Close offers drawer'));
      expect(closed, isTrue);
    });

    testWidgets('shows empty state and retry button when API errors', (tester) async {
      var calls = 0;
      final fakeApi = _FakeApiClient((_) async {
        calls++;
        throw Exception('Network unavailable');
      });

      await tester.pumpWidget(
        MaterialApp(
          home: OffersDrawerPanel(
            apiClient: fakeApi,
            onClose: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No active coupons right now'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(calls, 1);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(calls, 2);
    });
  });
}

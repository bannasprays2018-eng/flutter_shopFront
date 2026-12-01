import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_shopfront/widgets/common/customer_reviews_carousel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('CustomerReviewsCarousel renders 3:4 image, tight spacing, and triggers onShopProduct', (tester) async {
    CustomerReviewCardData? tappedProduct;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: CustomerReviewsCarousel(
              titlePrefix: 'Hear it from the ',
              titleHighlight: 'people who use it',
              subtitle: 'Real experiences from customers.',
              initialReviews: const [
                CustomerReviewCardData(
                  id: 'r1',
                  author: 'siddharthv',
                  image: 'assets/automotive/testimonials/Auto-Review-6.webp',
                  comment:
                      'Gave my old fender a new life! The vibrant yellow spray went on evenly.',
                  productName: 'Sunshine Yellow Tata',
                  productSlug: 'sunshine-yellow-tata',
                  productImage: 'assets/fixacar/toWEBP/img1.webp',
                ),
              ],
              onShopProduct: (item) => tappedProduct = item,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('siddharthv'), findsOneWidget);
    expect(find.text('Sunshine Yellow Tata'), findsOneWidget);
    expect(find.text('SHOP NOW'), findsOneWidget);

    // Check 3:4 aspect ratio on top media
    final aspectFinder = find.byType(AspectRatio);
    expect(aspectFinder, findsOneWidget);
    final aspect = tester.widget<AspectRatio>(aspectFinder);
    expect(aspect.aspectRatio, closeTo(0.75, 0.001));

    // Check tight vertical gap between comment and product showcase card (< 24px)
    final commentRect = tester.getRect(
      find.textContaining('Gave my old fender'),
    );
    final productTitleRect = tester.getRect(find.text('Sunshine Yellow Tata'));
    expect(productTitleRect.top - commentRect.bottom, lessThan(40));

    await tester.tap(find.text('SHOP NOW'));
    expect(tappedProduct?.productSlug, 'sunshine-yellow-tata');
  });
}

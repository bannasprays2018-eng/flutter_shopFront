import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../widgets/pdp/pdp_accordions.dart';
import '../../widgets/pdp/pdp_data.dart';
import '../../widgets/pdp/pdp_feature_badges.dart';
import '../../widgets/pdp/pdp_features_section.dart';
import '../../widgets/pdp/pdp_promo_banner.dart';
import '../../widgets/pdp/pdp_related_carousel.dart';
import '../../widgets/pdp/pdp_reviews_faqs_recs.dart';
import '../../widgets/pdp/pdp_shell.dart';
import '../../widgets/pdp/pdp_steps_section.dart';
import 'pdp_common_state.dart';

class AntiRustPdpPage extends StatefulWidget {
  final PdpPageData data;
  const AntiRustPdpPage({super.key, required this.data});

  @override
  State<AntiRustPdpPage> createState() => _AntiRustPdpPageState();
}

class _AntiRustPdpPageState extends State<AntiRustPdpPage>
    with PdpActionsMixin<AntiRustPdpPage> {
  @override
  Product get currentProduct => widget.data.product;

  @override
  Widget build(BuildContext context) {
    final p = currentProduct;
    final otherSizes = PdpData.antiRustSizesCatalog
        .where((s) => s.slug != p.slug && s.id != p.id)
        .toList();

    return buildPdpScaffold([
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PdpHeaderBlock(product: p, selectedVariant: activeVariant),

            // Other Sizes
            PdpRelatedCarousel(
              title: 'Other Sizes',
              badgeText: '${otherSizes.length} available',
              products: otherSizes,
              onAddToCart: (item) => showAddedSnackbar(item.title),
            ),

            // 3 Feature Badges: Multi Purpose / Easy to Spray / Stops Rust
            const PdpFeatureBadges(pdpType: ProductPdpType.antiRust),

            // Accordions
            PdpAccordions(product: p, selectedVariant: activeVariant),
          ],
        ),
      ),

      // Promo Banner
      const SizedBox(height: 24),
      const PdpPromoBanner(pdpType: ProductPdpType.antiRust),

      // Metal Steps
      const SizedBox(height: 26),
      const PdpStepsSection(pdpType: ProductPdpType.antiRust),

      // Metal Features
      const SizedBox(height: 24),
      const PdpFeaturesSection(pdpType: ProductPdpType.antiRust),

      // Customer Reviews
      PdpReviewsSection(product: p, reviews: widget.data.reviews),

      // Anti-Rust FAQs
      const PdpFaqsSection(faqs: PdpData.antiRustFaqs),

      // Recommendations
      PdpRecommendationsSection(
        recentlyViewed: widget.data.recentlyViewed,
        bestSellers: widget.data.bestSellers,
        youMightLike: widget.data.youMightLike,
        onAddToCart: (item) => showAddedSnackbar(item.title),
      ),
    ]);
  }
}

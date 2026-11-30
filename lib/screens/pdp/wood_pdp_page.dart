import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../widgets/pdp/pdp_accordions.dart';
import '../../widgets/pdp/pdp_addons_section.dart';
import '../../widgets/pdp/pdp_before_after.dart';
import '../../widgets/pdp/pdp_data.dart';
import '../../widgets/pdp/pdp_feature_badges.dart';
import '../../widgets/pdp/pdp_promo_banner.dart';
import '../../widgets/pdp/pdp_related_carousel.dart';
import '../../widgets/pdp/pdp_reviews_faqs_recs.dart';
import '../../widgets/pdp/pdp_shell.dart';
import 'pdp_common_state.dart';

class WoodPdpPage extends StatefulWidget {
  final PdpPageData data;
  const WoodPdpPage({super.key, required this.data});

  @override
  State<WoodPdpPage> createState() => _WoodPdpPageState();
}

class _WoodPdpPageState extends State<WoodPdpPage>
    with PdpActionsMixin<WoodPdpPage> {
  @override
  Product get currentProduct => widget.data.product;

  @override
  Widget build(BuildContext context) {
    final p = currentProduct;
    final shades = widget.data.sameColorShades.isNotEmpty
        ? widget.data.sameColorShades
        : widget.data.diyCategoryColors;

    return buildPdpScaffold([
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PdpHeaderBlock(product: p, selectedVariant: activeVariant),

            // Wood Polish Shades
            if (shades.isNotEmpty)
              PdpRelatedCarousel(
                title: 'Wood Polish Shades',
                badgeText: '${shades.length} finishes',
                products: shades,
                onAddToCart: (item) => showAddedSnackbar(item.title),
              ),

            // 3 Feature Badges: Quick Dry / Weather Resistant / Long Lasting
            const PdpFeatureBadges(pdpType: ProductPdpType.wood),

            // Add-On Accessories (WOOD_ADDONS)
            PdpAddonsSection(
              title: 'Add-On Accessories',
              addons: PdpData.woodAddons,
              onAddAddon: handleAddAddon,
            ),

            // Accordions
            PdpAccordions(product: p, selectedVariant: activeVariant),
          ],
        ),
      ),

      // Promo Banner
      const SizedBox(height: 24),
      PdpPromoBanner(pdpType: ProductPdpType.wood, productSlug: p.slug),

      // Wood Transformation Before/After Slider
      const SizedBox(height: 26),
      WoodTransformationSection(product: p),

      // Customer Reviews
      PdpReviewsSection(product: p, reviews: widget.data.reviews),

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

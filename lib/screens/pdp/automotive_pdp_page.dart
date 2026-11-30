import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../widgets/pdp/pdp_accordions.dart';
import '../../widgets/pdp/pdp_addons_section.dart';
import '../../widgets/pdp/pdp_before_after.dart';
import '../../widgets/pdp/pdp_data.dart';
import '../../widgets/pdp/pdp_feature_badges.dart';
import '../../widgets/pdp/pdp_features_section.dart';
import '../../widgets/pdp/pdp_promo_banner.dart';
import '../../widgets/pdp/pdp_related_carousel.dart';
import '../../widgets/pdp/pdp_reviews_faqs_recs.dart';
import '../../widgets/pdp/pdp_shell.dart';
import '../../widgets/pdp/pdp_steps_section.dart';
import 'pdp_common_state.dart';

class AutomotivePdpPage extends StatefulWidget {
  final PdpPageData data;
  const AutomotivePdpPage({super.key, required this.data});

  @override
  State<AutomotivePdpPage> createState() => _AutomotivePdpPageState();
}

class _AutomotivePdpPageState extends State<AutomotivePdpPage>
    with PdpActionsMixin<AutomotivePdpPage> {
  @override
  Product get currentProduct => widget.data.product;

  @override
  Widget build(BuildContext context) {
    final p = currentProduct;
    final shades = widget.data.automotiveShades.isNotEmpty
        ? widget.data.automotiveShades
        : widget.data.sameColorShades;
    final preCoats = widget.data.preCoats.isNotEmpty
        ? widget.data.preCoats
        : PdpData.preCoatCatalog;

    return buildPdpScaffold([
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PdpHeaderBlock(product: p, selectedVariant: activeVariant),

            // Other Shades
            if (shades.isNotEmpty)
              PdpRelatedCarousel(
                title: 'Other Shades',
                badgeText: '${shades.length} options',
                products: shades,
                onAddToCart: (item) => showAddedSnackbar(item.title),
              ),

            // Choose your Pre-Coat
            PdpRelatedCarousel(
              title: 'Choose your Pre-Coat',
              badgeText: '${preCoats.length} options',
              products: preCoats,
              onAddToCart: (item) => showAddedSnackbar(item.title),
            ),

            // Choose your Top Coat (Lacquer)
            PdpRelatedCarousel(
              title: 'Choose your Top Coat',
              badgeText: '1 option',
              products: [PdpData.lacquerTopCoat],
              onAddToCart: (item) => showAddedSnackbar(item.title),
            ),

            // 3 Feature Badges
            const PdpFeatureBadges(pdpType: ProductPdpType.automotive),

            // Other Add-ons
            PdpAddonsSection(
              title: 'Other Add-ons',
              addons: PdpData.automotiveAddons,
              onAddAddon: handleAddAddon,
            ),

            // Accordions
            PdpAccordions(product: p, selectedVariant: activeVariant),
          ],
        ),
      ),

      // Promo Banner
      const SizedBox(height: 24),
      const PdpPromoBanner(pdpType: ProductPdpType.automotive),

      // Automotive Before/After Slider
      const SizedBox(height: 26),
      const AutomotiveBeforeAfterSection(),

      // DIY Steps
      const SizedBox(height: 26),
      const PdpStepsSection(pdpType: ProductPdpType.automotive),

      // Why choose Banna automotive (horizontal 3-card scroller)
      const SizedBox(height: 24),
      const PdpFeaturesSection(pdpType: ProductPdpType.automotive),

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

import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../widgets/pdp/pdp_accordions.dart';
import '../../widgets/pdp/pdp_addons_section.dart';
import '../../widgets/pdp/pdp_data.dart';
import '../../widgets/pdp/pdp_feature_badges.dart';
import '../../widgets/pdp/pdp_features_section.dart';
import '../../widgets/pdp/pdp_finish_dropdown.dart';
import '../../widgets/pdp/pdp_promo_banner.dart';
import '../../widgets/pdp/pdp_related_carousel.dart';
import '../../widgets/pdp/pdp_reviews_faqs_recs.dart';
import '../../widgets/pdp/pdp_shell.dart';
import '../../widgets/pdp/pdp_steps_section.dart';
import 'pdp_common_state.dart';

class DiyPdpPage extends StatefulWidget {
  final PdpPageData data;
  const DiyPdpPage({super.key, required this.data});

  @override
  State<DiyPdpPage> createState() => _DiyPdpPageState();
}

class _DiyPdpPageState extends State<DiyPdpPage>
    with PdpActionsMixin<DiyPdpPage> {
  @override
  Product get currentProduct => widget.data.product;

  @override
  Widget build(BuildContext context) {
    final p = currentProduct;
    final colors = widget.data.diyCategoryColors.isNotEmpty
        ? widget.data.diyCategoryColors
        : widget.data.sameColorShades;

    return buildPdpScaffold([
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PdpHeaderBlock(product: p, selectedVariant: activeVariant),

            // Other Colors
            if (colors.isNotEmpty)
              PdpRelatedCarousel(
                title: 'Other Colors',
                badgeText: '${colors.length} finishes',
                products: colors,
                onAddToCart: (item) => showAddedSnackbar(item.title),
              ),

            // Other Finishes Dropdown + Finishes on <Finish>
            PdpFinishDropdown(
              pdpType: ProductPdpType.diy,
              onAddToCart: (item) => showAddedSnackbar(item.title),
            ),

            // 4 Feature Badges
            const PdpFeatureBadges(pdpType: ProductPdpType.diy),

            // Add-On Accessories (DIY_ADDONS — Gloves)
            PdpAddonsSection(
              title: 'Add-On Accessories',
              addons: PdpData.diyAddons,
              onAddAddon: handleAddAddon,
            ),

            // Accordions
            PdpAccordions(product: p, selectedVariant: activeVariant),
          ],
        ),
      ),

      // Promo Banner
      const SizedBox(height: 24),
      const PdpPromoBanner(pdpType: ProductPdpType.diy),

      // DIY Steps
      const SizedBox(height: 26),
      const PdpStepsSection(pdpType: ProductPdpType.diy),

      // DIY Features
      const SizedBox(height: 24),
      const PdpFeaturesSection(pdpType: ProductPdpType.diy),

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

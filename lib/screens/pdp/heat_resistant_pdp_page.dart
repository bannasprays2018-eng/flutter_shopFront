import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../widgets/pdp/pdp_accordions.dart';
import '../../widgets/pdp/pdp_feature_badges.dart';
import '../../widgets/pdp/pdp_features_section.dart';
import '../../widgets/pdp/pdp_finish_dropdown.dart';
import '../../widgets/pdp/pdp_promo_banner.dart';
import '../../widgets/pdp/pdp_reviews_faqs_recs.dart';
import '../../widgets/pdp/pdp_shell.dart';
import '../../widgets/pdp/pdp_steps_section.dart';
import 'pdp_common_state.dart';

class HeatResistantPdpPage extends StatefulWidget {
  final PdpPageData data;
  const HeatResistantPdpPage({super.key, required this.data});

  @override
  State<HeatResistantPdpPage> createState() => _HeatResistantPdpPageState();
}

class _HeatResistantPdpPageState extends State<HeatResistantPdpPage>
    with PdpActionsMixin<HeatResistantPdpPage> {
  @override
  Product get currentProduct => widget.data.product;

  @override
  Widget build(BuildContext context) {
    final p = currentProduct;

    return buildPdpScaffold([
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PdpHeaderBlock(product: p, selectedVariant: activeVariant),

            // Other Finishes Dropdown (no Other Colors & no Add-Ons per website blueprint)
            PdpFinishDropdown(
              pdpType: ProductPdpType.heatResistant,
              onAddToCart: (item) => showAddedSnackbar(item.title),
            ),

            // 3 Feature Badges: Heat Resistant / Quick Drying / Weather Resistant
            const PdpFeatureBadges(pdpType: ProductPdpType.heatResistant),

            // Accordions
            PdpAccordions(product: p, selectedVariant: activeVariant),
          ],
        ),
      ),

      // Promo Banner
      const SizedBox(height: 24),
      const PdpPromoBanner(pdpType: ProductPdpType.heatResistant),

      // Heat Steps
      const SizedBox(height: 26),
      const PdpStepsSection(pdpType: ProductPdpType.heatResistant),

      // Heat Features
      const SizedBox(height: 24),
      const PdpFeaturesSection(pdpType: ProductPdpType.heatResistant),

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

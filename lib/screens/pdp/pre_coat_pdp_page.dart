import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../widgets/pdp/pdp_accordions.dart';
import '../../widgets/pdp/pdp_addons_section.dart';
import '../../widgets/pdp/pdp_before_after.dart';
import '../../widgets/pdp/pdp_car_brand_dropdown.dart';
import '../../widgets/pdp/pdp_data.dart';
import '../../widgets/pdp/pdp_feature_badges.dart';
import '../../widgets/pdp/pdp_promo_banner.dart';
import '../../widgets/pdp/pdp_related_carousel.dart';
import '../../widgets/pdp/pdp_reviews_faqs_recs.dart';
import '../../widgets/pdp/pdp_shell.dart';
import 'pdp_common_state.dart';

class PreCoatPdpPage extends StatefulWidget {
  final PdpPageData data;
  const PreCoatPdpPage({super.key, required this.data});

  @override
  State<PreCoatPdpPage> createState() => _PreCoatPdpPageState();
}

class _PreCoatPdpPageState extends State<PreCoatPdpPage>
    with PdpActionsMixin<PreCoatPdpPage> {
  @override
  Product get currentProduct => widget.data.product;

  @override
  Widget build(BuildContext context) {
    final p = currentProduct;
    final allPreCoats = widget.data.preCoats.isNotEmpty
        ? widget.data.preCoats
        : PdpData.preCoatCatalog;
    final otherPreCoats =
        allPreCoats.where((c) => c.slug != p.slug && c.id != p.id).toList();

    return buildPdpScaffold([
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PdpHeaderBlock(
              product: p,
              selectedVariant: activeVariant,
              quantityOverride: '440 ML',
            ),

            // Other Pre-Coats
            if (otherPreCoats.isNotEmpty)
              PdpRelatedCarousel(
                title: 'Other Pre-Coats',
                badgeText: '${otherPreCoats.length} options',
                products: otherPreCoats,
                onAddToCart: (item) => showAddedSnackbar(item.title),
              ),

            // Choose your car brand to touch up
            PdpCarBrandDropdown(
              onAddToCart: (item) => showAddedSnackbar(item.title),
            ),

            // 3 Feature Badges: Fast-Drying Formula / Enhanced Paint Adhesion / Smooth Matte Finish
            const PdpFeatureBadges(pdpType: ProductPdpType.preCoat),

            // Other Add-ons (PRE_COAT_ADDONS — Lacquer & Gloves)
            PdpAddonsSection(
              title: 'Other Add-ons',
              addons: PdpData.preCoatAddons,
              onAddAddon: handleAddAddon,
            ),

            // Accordions
            PdpAccordions(product: p, selectedVariant: activeVariant),
          ],
        ),
      ),

      // Promo Banner
      const SizedBox(height: 24),
      const PdpPromoBanner(pdpType: ProductPdpType.preCoat),

      // Automotive Before/After Slider
      const SizedBox(height: 26),
      const AutomotiveBeforeAfterSection(),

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

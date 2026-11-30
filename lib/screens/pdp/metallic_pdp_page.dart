import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../widgets/pdp/pdp_accordions.dart';
import '../../widgets/pdp/pdp_addons_section.dart';
import '../../widgets/pdp/pdp_data.dart';
import '../../widgets/pdp/pdp_feature_badges.dart';
import '../../widgets/pdp/pdp_features_section.dart';
import '../../widgets/pdp/pdp_promo_banner.dart';
import '../../widgets/pdp/pdp_related_carousel.dart';
import '../../widgets/pdp/pdp_reviews_faqs_recs.dart';
import '../../widgets/pdp/pdp_shell.dart';
import 'pdp_common_state.dart';

class MetallicPdpPage extends StatefulWidget {
  final PdpPageData data;
  const MetallicPdpPage({super.key, required this.data});

  @override
  State<MetallicPdpPage> createState() => _MetallicPdpPageState();
}

class _MetallicPdpPageState extends State<MetallicPdpPage>
    with PdpActionsMixin<MetallicPdpPage> {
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

            // Metallic Finishes Carousel
            if (shades.isNotEmpty)
              PdpRelatedCarousel(
                title: 'Metallic Finishes',
                badgeText: '${shades.length} finishes',
                products: shades,
                onAddToCart: (item) => showAddedSnackbar(item.title),
              ),

            // 4 Feature Badges: Quick Dry / Weather Resistant / Long Lasting / Multi Surface
            const PdpFeatureBadges(pdpType: ProductPdpType.metallic),

            // Add-On Accessories (DEFAULT_ADDONS)
            PdpAddonsSection(
              title: 'Add-On Accessories',
              addons: PdpData.defaultStackAddons,
              onAddAddon: handleAddAddon,
            ),

            // Accordions
            PdpAccordions(product: p, selectedVariant: activeVariant),
          ],
        ),
      ),

      // Promo Banner
      const SizedBox(height: 24),
      const PdpPromoBanner(pdpType: ProductPdpType.metallic),

      // Metallic Features
      const SizedBox(height: 26),
      const PdpFeaturesSection(pdpType: ProductPdpType.metallic),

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

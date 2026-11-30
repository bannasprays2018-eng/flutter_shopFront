import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../widgets/pdp/pdp_accordions.dart';
import '../../widgets/pdp/pdp_addons_section.dart';
import '../../widgets/pdp/pdp_data.dart';
import '../../widgets/pdp/pdp_feature_badges.dart';
import '../../widgets/pdp/pdp_promo_banner.dart';
import '../../widgets/pdp/pdp_related_carousel.dart';
import '../../widgets/pdp/pdp_reviews_faqs_recs.dart';
import '../../widgets/pdp/pdp_shell.dart';
import 'pdp_common_state.dart';

class CapsPdpPage extends StatefulWidget {
  final PdpPageData data;
  const CapsPdpPage({super.key, required this.data});

  @override
  State<CapsPdpPage> createState() => _CapsPdpPageState();
}

class _CapsPdpPageState extends State<CapsPdpPage>
    with PdpActionsMixin<CapsPdpPage> {
  @override
  Product get currentProduct => widget.data.product;

  @override
  Widget build(BuildContext context) {
    final p = currentProduct;
    final allCaps = widget.data.powerCraftCaps.isNotEmpty
        ? widget.data.powerCraftCaps
        : PdpData.capsCatalog;
    final otherCaps =
        allCaps.where((c) => c.slug != p.slug && c.id != p.id).toList();

    return buildPdpScaffold([
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PdpHeaderBlock(
              product: p,
              selectedVariant: activeVariant,
              quantityOverride:
                  activeVariant?.label.isNotEmpty == true
                      ? activeVariant!.label
                      : 'Default',
            ),

            // Other Caps Carousel
            PdpRelatedCarousel(
              title: 'Other Caps',
              badgeText: '${otherCaps.length} available',
              products: otherCaps,
              onAddToCart: (item) => showAddedSnackbar(item.title),
            ),

            // 3 Feature Badges: Precision Control / Universal Fit / Clog Resistant
            const PdpFeatureBadges(pdpType: ProductPdpType.caps),

            // Other Add Ons: Declogger & Gloves
            PdpAddonsSection(
              title: 'Other Add Ons',
              addons: PdpData.capsAddons,
              onAddAddon: handleAddAddon,
            ),

            // Accordions
            PdpAccordions(product: p, selectedVariant: activeVariant),
          ],
        ),
      ),

      // Promo Banner
      const SizedBox(height: 24),
      const PdpPromoBanner(pdpType: ProductPdpType.caps),

      // Customer Reviews
      PdpReviewsSection(product: p, reviews: widget.data.reviews),

      // Recommendations (You might like these only, matching website Caps PDP)
      PdpRecommendationsSection(
        recentlyViewed: widget.data.recentlyViewed,
        bestSellers: widget.data.bestSellers,
        youMightLike: widget.data.youMightLike,
        showRecentlyViewed: false,
        showBestSellers: false,
        onAddToCart: (item) => showAddedSnackbar(item.title),
      ),
    ]);
  }
}

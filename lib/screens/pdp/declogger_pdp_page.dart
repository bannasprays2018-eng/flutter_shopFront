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

class DecloggerPdpPage extends StatefulWidget {
  final PdpPageData data;
  const DecloggerPdpPage({super.key, required this.data});

  @override
  State<DecloggerPdpPage> createState() => _DecloggerPdpPageState();
}

class _DecloggerPdpPageState extends State<DecloggerPdpPage>
    with PdpActionsMixin<DecloggerPdpPage> {
  @override
  Product get currentProduct => widget.data.product;

  @override
  Widget build(BuildContext context) {
    final p = currentProduct;
    final caps = widget.data.powerCraftCaps.isNotEmpty
        ? widget.data.powerCraftCaps
        : PdpData.capsCatalog;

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

            // Pair it with spray caps
            PdpRelatedCarousel(
              title: 'Pair it with spray caps',
              badgeText: '${caps.length} available',
              products: caps,
              onAddToCart: (item) => showAddedSnackbar(item.title),
            ),

            // 3 Feature Badges: Eliminates Glue Residue, Unclogs Spray Caps, Removes Overspray
            const PdpFeatureBadges(pdpType: ProductPdpType.declogger),

            // Other Add Ons: Desi Flow Gloves V2
            PdpAddonsSection(
              title: 'Other Add Ons',
              addons: PdpData.decloggerAddons,
              onAddAddon: handleAddAddon,
            ),

            // Accordions
            PdpAccordions(product: p, selectedVariant: activeVariant),
          ],
        ),
      ),

      // Promo Banner
      const SizedBox(height: 24),
      const PdpPromoBanner(pdpType: ProductPdpType.declogger),

      // Customer Reviews
      PdpReviewsSection(product: p, reviews: widget.data.reviews),

      // Declogger FAQs
      const PdpFaqsSection(faqs: PdpData.decloggerFaqs),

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

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/constants.dart';
import '../../models/product.dart';
import '../../widgets/pdp/pdp_accordions.dart';
import '../../widgets/pdp/pdp_addons_section.dart';
import '../../widgets/pdp/pdp_data.dart';
import '../../widgets/pdp/pdp_features_section.dart';
import '../../widgets/pdp/pdp_promo_banner.dart';
import '../../widgets/pdp/pdp_related_carousel.dart';
import '../../widgets/pdp/pdp_reviews_faqs_recs.dart';
import '../../widgets/pdp/pdp_shell.dart';
import 'pdp_common_state.dart';

class GraffitiPdpPage extends StatefulWidget {
  final PdpPageData data;
  const GraffitiPdpPage({super.key, required this.data});

  @override
  State<GraffitiPdpPage> createState() => _GraffitiPdpPageState();
}

class _GraffitiPdpPageState extends State<GraffitiPdpPage>
    with PdpActionsMixin<GraffitiPdpPage> {
  @override
  Product get currentProduct => widget.data.product;

  String get _shadesTitle {
    final lower = currentProduct.title.toLowerCase();
    for (final family in [
      'Orange',
      'Red',
      'Blue',
      'Green',
      'Yellow',
      'Pink',
      'Purple',
      'Black',
      'White',
      'Grey',
      'Brown',
      'Apricot',
    ]) {
      if (lower.contains(family.toLowerCase())) {
        return family == 'Apricot' ? 'Orange Shades' : '$family Shades';
      }
    }
    return 'Related Shades';
  }

  @override
  Widget build(BuildContext context) {
    final p = currentProduct;
    final variants = p.variants;
    final caps = widget.data.powerCraftCaps.isNotEmpty
        ? widget.data.powerCraftCaps
        : PdpData.capsCatalog;

    return buildPdpScaffold([
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PdpHeaderBlock(product: p, selectedVariant: activeVariant),

            // Variant Cards (uniform small price text across all variants)
            if (variants.isNotEmpty) ...[
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Variant',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Selected: ${activeVariant?.label ?? variants.first.label}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFA3A3A3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: List.generate(variants.length, (idx) {
                  final v = variants[idx];
                  final isSelected = selectedVariantIdx == idx;
                  final int disc = (v.compareAt != null && v.compareAt! > v.price)
                      ? (((v.compareAt! - v.price) / v.compareAt!) * 100)
                          .round()
                      : 0;
                  final img = p.primaryImage ??
                      (p.images.isNotEmpty ? p.images.first : '');

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => selectedVariantIdx = idx),
                      child: Container(
                        margin: EdgeInsets.only(
                            right: idx < variants.length - 1 ? 10 : 0),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E0E11),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : Colors.white.withValues(alpha: 0.14),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: img.isNotEmpty
                                        ? Image.network(img, fit: BoxFit.cover)
                                        : Container(
                                            color: AppColors.surfaceElevated),
                                  ),
                                ),
                                if (isSelected)
                                  Positioned(
                                    top: 6,
                                    left: 6,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'SELECTED',
                                        style: TextStyle(
                                          fontSize: 8.5,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                if (disc > 0)
                                  Positioned(
                                    top: 6,
                                    right: 6,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.black
                                            .withValues(alpha: 0.78),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '-$disc%',
                                        style: const TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              v.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Text(
                                  '₹${v.price.toInt()}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                if (v.compareAt != null &&
                                    v.compareAt! > v.price) ...[
                                  const SizedBox(width: 5),
                                  Text(
                                    '₹${v.compareAt!.toInt()}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF737373),
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.white.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Text(
                                isSelected ? 'Selected' : 'Select',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],

            // Open Spray Lab CTA
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Spray Lab™ Virtual Color Trial'),
                  backgroundColor: AppColors.surfaceElevated,
                  duration: Duration(seconds: 1),
                ),
              ),
              child: Container(
                width: double.infinity,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: AppColors.primary.withValues(alpha: 0.45)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.palette,
                        size: 16, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text(
                      'Open Spray Lab™ (Virtual Color Trial)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Same-Color Shades
            if (widget.data.sameColorShades.isNotEmpty)
              PdpRelatedCarousel(
                title: _shadesTitle,
                badgeText: '${widget.data.sameColorShades.length} available',
                products: widget.data.sameColorShades,
                onAddToCart: (item) => showAddedSnackbar(item.title),
              ),

            // Power Your Craft (Caps)
            PdpRelatedCarousel(
              title: 'Power Your Craft',
              subtitle: 'Pro caps, spray adapters & craft accessories',
              products: caps,
              onAddToCart: (item) => showAddedSnackbar(item.title),
            ),

            // Build Your Stack
            PdpAddonsSection(
              title: 'Build Your Stack',
              addons: PdpData.defaultStackAddons,
              onAddAddon: handleAddAddon,
            ),

            // Accordions
            PdpAccordions(product: p, selectedVariant: activeVariant),
          ],
        ),
      ),

      // Graffiti Promo Banner
      const SizedBox(height: 24),
      const PdpPromoBanner(pdpType: ProductPdpType.graffiti),

      // Make your Mark, Make it Last (horizontal 3-card scroller)
      const SizedBox(height: 26),
      const PdpFeaturesSection(pdpType: ProductPdpType.graffiti),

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

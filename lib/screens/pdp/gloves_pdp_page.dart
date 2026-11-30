import 'package:flutter/material.dart';
import '../../core/constants.dart';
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

class GlovesPdpPage extends StatefulWidget {
  final PdpPageData data;
  const GlovesPdpPage({super.key, required this.data});

  @override
  State<GlovesPdpPage> createState() => _GlovesPdpPageState();
}

class _GlovesPdpPageState extends State<GlovesPdpPage>
    with PdpActionsMixin<GlovesPdpPage> {
  static final List<ProductVariant> _fallbackVariants = [
    ProductVariant(
        id: 'gloves-single',
        label: 'Single',
        price: 75,
        compareAt: 99,
        inStock: true),
    ProductVariant(
        id: 'gloves-pack-5',
        label: 'Pack of 5',
        price: 349,
        compareAt: 375,
        inStock: true),
    ProductVariant(
        id: 'gloves-pack-10',
        label: 'Pack of 10',
        price: 699,
        compareAt: 750,
        inStock: true),
  ];

  @override
  Product get currentProduct => widget.data.product;

  List<ProductVariant> get _variants => currentProduct.variants.isNotEmpty
      ? currentProduct.variants
      : _fallbackVariants;

  @override
  ProductVariant? get activeVariant =>
      _variants[selectedVariantIdx.clamp(0, _variants.length - 1)];

  @override
  Widget build(BuildContext context) {
    final p = currentProduct;
    final caps = widget.data.powerCraftCaps.isNotEmpty
        ? widget.data.powerCraftCaps
        : PdpData.capsCatalog;

    return buildPdpScaffold(
      [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PdpHeaderBlock(
                product: p,
                selectedVariant: activeVariant,
                quantityOverride: activeVariant?.label ?? 'Single',
              ),

              // Variant Pills (Single / Pack of 5 / Pack of 10)
              const SizedBox(height: 18),
              const Text(
                'Select Pack',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(_variants.length, (i) {
                  final v = _variants[i];
                  final selected = i == selectedVariantIdx;
                  return ChoiceChip(
                    label: Text('${v.label} • ₹${v.price.toInt()}'),
                    selected: selected,
                    onSelected: (_) => setState(() => selectedVariantIdx = i),
                    selectedColor: AppColors.primary,
                    backgroundColor: const Color(0xFF141416),
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : const Color(0xFFD4D4D8),
                    ),
                    side: BorderSide(
                      color: selected
                          ? AppColors.primary
                          : Colors.white.withValues(alpha: 0.14),
                    ),
                  );
                }),
              ),

              // Pair it with spray caps
              PdpRelatedCarousel(
                title: 'Pair it with spray caps',
                badgeText: '${caps.length} available',
                products: caps,
                onAddToCart: (item) => showAddedSnackbar(item.title),
              ),

              // 3 Feature Badges
              const PdpFeatureBadges(pdpType: ProductPdpType.gloves),

              // Other Add Ons (Declogger)
              PdpAddonsSection(
                title: 'Other Add Ons',
                addons: PdpData.glovesAddons,
                onAddAddon: handleAddAddon,
              ),

              // Accordions
              PdpAccordions(product: p, selectedVariant: activeVariant),
            ],
          ),
        ),

        // Promo Banner
        const SizedBox(height: 24),
        const PdpPromoBanner(pdpType: ProductPdpType.gloves),

        // Customer Reviews
        PdpReviewsSection(product: p, reviews: widget.data.reviews),

        // Gloves FAQs
        const PdpFaqsSection(faqs: PdpData.glovesFaqs),

        // Recommendations
        PdpRecommendationsSection(
          recentlyViewed: widget.data.recentlyViewed,
          bestSellers: widget.data.bestSellers,
          youMightLike: widget.data.youMightLike,
          onAddToCart: (item) => showAddedSnackbar(item.title),
        ),
      ],
      variantOverride: activeVariant,
    );
  }
}

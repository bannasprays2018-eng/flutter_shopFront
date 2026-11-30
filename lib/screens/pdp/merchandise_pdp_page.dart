import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/constants.dart';
import '../../models/product.dart';
import '../../widgets/pdp/pdp_accordions.dart';
import '../../widgets/pdp/pdp_feature_badges.dart';
import '../../widgets/pdp/pdp_promo_banner.dart';
import '../../widgets/pdp/pdp_related_carousel.dart';
import '../../widgets/pdp/pdp_reviews_faqs_recs.dart';
import '../../widgets/pdp/pdp_shell.dart';
import 'pdp_common_state.dart';

class MerchandisePdpPage extends StatefulWidget {
  final PdpPageData data;
  const MerchandisePdpPage({super.key, required this.data});

  @override
  State<MerchandisePdpPage> createState() => _MerchandisePdpPageState();
}

class _MerchandisePdpPageState extends State<MerchandisePdpPage>
    with PdpActionsMixin<MerchandisePdpPage> {
  static const List<String> _sizes = ['XS', 'S', 'M', 'L', 'XL'];
  String _selectedSize = 'M';

  @override
  Product get currentProduct => widget.data.product;

  ProductVariant? get _sizeVariant {
    for (final v in currentProduct.variants) {
      if (v.label.toUpperCase().trim() == _selectedSize) return v;
    }
    return activeVariant;
  }

  void _openSizeChart() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141416),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        const rows = [
          ['XS', '40"', '27"', '20"'],
          ['S', '42"', '28"', '21"'],
          ['M', '44"', '29"', '22"'],
          ['L', '46"', '30"', '23"'],
          ['XL', '48"', '31"', '24"'],
        ];
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Oversized Fit Size Chart (Inches)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Table(
                border: TableBorder.all(
                    color: Colors.white.withValues(alpha: 0.12)),
                children: [
                  const TableRow(
                    decoration: BoxDecoration(color: Color(0xFF1E1E22)),
                    children: [
                      Padding(
                        padding: EdgeInsets.all(10),
                        child: Text('Size',
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(10),
                        child: Text('Chest',
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(10),
                        child: Text('Length',
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(10),
                        child: Text('Shoulder',
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                      ),
                    ],
                  ),
                  ...rows.map(
                    (r) => TableRow(
                      children: r
                          .map((cell) => Padding(
                                padding: const EdgeInsets.all(10),
                                child: Text(
                                  cell,
                                  style: const TextStyle(
                                      color: Color(0xFFD4D4D8), fontSize: 13),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = currentProduct;
    final otherColours = widget.data.sameColorShades;

    return buildPdpScaffold(
      [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PdpHeaderBlock(
                product: p,
                selectedVariant: _sizeVariant,
                quantityOverride: _selectedSize,
              ),

              // Other Colours
              if (otherColours.isNotEmpty)
                PdpRelatedCarousel(
                  title: 'Other Colours',
                  badgeText: '${otherColours.length} options',
                  products: otherColours,
                  onAddToCart: (item) => showAddedSnackbar(item.title),
                ),

              // Select Size + Size Chart Link
              Container(
                margin: const EdgeInsets.only(top: 18),
                padding: const EdgeInsets.only(top: 16),
                decoration: BoxDecoration(
                  border: Border(
                    top:
                        BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Text(
                              'SELECT SIZE',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 6),
                            Text(
                              '(Fit: Oversized)',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFFA3A3A3),
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: _openSizeChart,
                          child: const Row(
                            children: [
                              Icon(LucideIcons.ruler,
                                  size: 14, color: Color(0xFFFB923C)),
                              SizedBox(width: 5),
                              Text(
                                'Size Chart',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFFB923C),
                                  decoration: TextDecoration.underline,
                                  decorationColor: Color(0xFFFB923C),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _sizes.map((sz) {
                        final selected = _selectedSize == sz;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedSize = sz),
                          child: Container(
                            width: 52,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primary
                                  : const Color(0xFF101216),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primary
                                    : Colors.white.withValues(alpha: 0.15),
                              ),
                            ),
                            child: Text(
                              sz,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              // 3 Feature Badges: Premium Cotton / Oversized Drop Fit / Bold Graffiti Print
              const PdpFeatureBadges(pdpType: ProductPdpType.merchandise),

              // Accordions (Merch specs)
              PdpAccordions(product: p, selectedVariant: _sizeVariant),
            ],
          ),
        ),

        // Promo Banner
        const SizedBox(height: 24),
        const PdpPromoBanner(pdpType: ProductPdpType.merchandise),

        // Customer Reviews
        PdpReviewsSection(product: p, reviews: widget.data.reviews),

        // Recommendations
        PdpRecommendationsSection(
          recentlyViewed: widget.data.recentlyViewed,
          bestSellers: widget.data.bestSellers,
          youMightLike: widget.data.youMightLike,
          onAddToCart: (item) => showAddedSnackbar(item.title),
        ),
      ],
      variantOverride: _sizeVariant,
    );
  }
}

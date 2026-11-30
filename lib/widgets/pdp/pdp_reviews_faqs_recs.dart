import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/constants.dart';
import '../../models/product.dart';
import '../../screens/product_detail_screen.dart';
import 'pdp_data.dart';
import 'pdp_product_card.dart';

class PdpReviewsSection extends StatelessWidget {
  final Product product;
  final List<Map<String, dynamic>> reviews;

  const PdpReviewsSection({
    super.key,
    required this.product,
    required this.reviews,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'CUSTOMER REVIEWS',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.4,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            reviews.isEmpty
                ? 'Be the first to write a review'
                : '${product.rating.toStringAsFixed(1)} out of 5 stars',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (s) {
              final bool filled =
                  reviews.isNotEmpty && s < product.rating.round();
              return Icon(
                filled ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 22,
                color: filled
                    ? AppColors.starGold
                    : AppColors.primary.withValues(alpha: 0.75),
              );
            }),
          ),
          const SizedBox(height: 6),
          Text(
            '${reviews.length} ${reviews.length == 1 ? 'review' : 'reviews'}',
            style: const TextStyle(fontSize: 12, color: Color(0xFFA3A3A3)),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Sign in to write a review'),
                  backgroundColor: AppColors.surfaceElevated,
                  duration: Duration(seconds: 1),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text(
              'WRITE A REVIEW',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
          ),
          if (reviews.isNotEmpty) ...[
            const SizedBox(height: 16),
            for (final rev in reviews.take(3))
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E0E11),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (rev['author_name'] ?? 'Verified Buyer').toString(),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    if (rev['body'] != null &&
                        rev['body'].toString().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        rev['body'].toString(),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFA3A3A3),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class PdpFaqsSection extends StatefulWidget {
  final List<PdpFaqItem> faqs;
  const PdpFaqsSection({super.key, required this.faqs});

  @override
  State<PdpFaqsSection> createState() => _PdpFaqsSectionState();
}

class _PdpFaqsSectionState extends State<PdpFaqsSection> {
  int _openFaq = -1;

  @override
  Widget build(BuildContext context) {
    if (widget.faqs.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'FREQUENTLY ASKED QUESTIONS',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(widget.faqs.length, (i) {
            final faq = widget.faqs[i];
            final isOpen = _openFaq == i;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0E0E11),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _openFaq = isOpen ? -1 : i),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              faq.question,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Icon(
                            isOpen
                                ? LucideIcons.chevronUp
                                : LucideIcons.chevronDown,
                            size: 16,
                            color: const Color(0xFFA3A3A3),
                          ),
                        ],
                      ),
                      if (isOpen) ...[
                        const SizedBox(height: 8),
                        Text(
                          faq.answer,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFFA3A3A3),
                            height: 1.45,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class PdpRecommendationsSection extends StatelessWidget {
  final List<Product> recentlyViewed;
  final List<Product> bestSellers;
  final List<Product> youMightLike;
  final bool showRecentlyViewed;
  final bool showBestSellers;
  final void Function(Product product)? onAddToCart;

  const PdpRecommendationsSection({
    super.key,
    required this.recentlyViewed,
    required this.bestSellers,
    required this.youMightLike,
    this.showRecentlyViewed = true,
    this.showBestSellers = true,
    this.onAddToCart,
  });

  Widget _buildRow(
      BuildContext context, String title, List<Product> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 26, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 236,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, idx) {
                final item = items[idx];
                return PdpProductCard(
                  product: item,
                  width: 145,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(product: item),
                    ),
                  ),
                  onAddToCart:
                      onAddToCart != null ? () => onAddToCart!(item) : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showRecentlyViewed)
          _buildRow(context, 'Recently Viewed', recentlyViewed),
        if (showBestSellers) _buildRow(context, 'Best Sellers', bestSellers),
        _buildRow(context, 'You might like these', youMightLike),
      ],
    );
  }
}

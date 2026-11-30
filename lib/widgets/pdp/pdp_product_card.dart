import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/constants.dart';
import '../../models/product.dart';

class PdpProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;
  final double width;

  const PdpProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCart,
    this.width = 145,
  });

  @override
  Widget build(BuildContext context) {
    final String? img = (product.primaryImage != null &&
            product.primaryImage!.isNotEmpty)
        ? product.primaryImage
        : (product.images.isNotEmpty ? product.images.first : null);

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Square 1:1 borderless image with rounded-xl corners
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  color: const Color(0xFF171717),
                  child: img != null && img.isNotEmpty
                      ? Image.network(
                          img,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(
                              LucideIcons.image,
                              size: 28,
                              color: Color(0xFF525252),
                            ),
                          ),
                        )
                      : const Center(
                          child: Icon(
                            LucideIcons.package,
                            size: 28,
                            color: Color(0xFF525252),
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Single-line truncated title directly on black background
            Text(
              product.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 4),

            // Price row (no % OFF badge, matching RelatedProductCard)
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '₹${product.price.toInt()}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                if (product.compareAt != null &&
                    product.compareAt! > product.price) ...[
                  const SizedBox(width: 6),
                  Text(
                    '₹${product.compareAt!.toInt()}',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFFA3A3A3),
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),

            // Outlined pill "+ Add" button matching website SharedCartControl
            SizedBox(
              width: double.infinity,
              height: 32,
              child: product.inStock
                  ? OutlinedButton.icon(
                      onPressed: onAddToCart,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                        shape: const StadiumBorder(),
                        padding: EdgeInsets.zero,
                      ),
                      icon: const Icon(LucideIcons.plus,
                          size: 13, color: Colors.white),
                      label: const Text(
                        'Add',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      child: const Text(
                        'Sold Out',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

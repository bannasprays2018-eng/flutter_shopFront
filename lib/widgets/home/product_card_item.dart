import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wishlist_provider.dart';

class ProductCardItem extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;
  final VoidCallback? onToggleWishlist;
  final bool isWishlisted;
  final double width;

  const ProductCardItem({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCart,
    this.onToggleWishlist,
    this.isWishlisted = false,
    this.width = 160,
  });

  WishlistProvider? _maybeWishlist(BuildContext context) {
    try {
      return Provider.of<WishlistProvider>(context);
    } catch (_) {
      return null;
    }
  }

  bool _isUserAuthenticated(BuildContext context) {
    try {
      return Provider.of<AuthProvider>(context, listen: false).isAuthenticated;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final wishlistProvider = _maybeWishlist(context);
    final bool wishlisted =
        onToggleWishlist != null
            ? isWishlisted
            : (wishlistProvider?.contains(product.id) ?? isWishlisted);
    final VoidCallback? handleWishlistTap = onToggleWishlist ??
        (wishlistProvider == null
            ? null
            : () {
                wishlistProvider.toggle(
                  product.id,
                  isAuthenticated: _isUserAuthenticated(context),
                  product: product,
                );
              });

    return GestureDetector(
      onTap: onTap,
      child: Container(
      width: width,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Image Container with Wishlist Heart
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Container(
                  color: const Color(0xFF161616),
                  child: product.primaryImage != null && product.primaryImage!.isNotEmpty
                      ? Image.network(
                          product.primaryImage!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(LucideIcons.sprayCan, color: AppColors.textMuted, size: 32),
                          ),
                        )
                      : const Center(
                          child: Icon(LucideIcons.sprayCan, color: AppColors.textMuted, size: 32),
                        ),
                ),
              ),

              // Wishlist Heart Button
              Positioned(
                top: 8,
                right: 8,
                child: InkWell(
                  onTap: handleWishlistTap,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                    ),
                    child: Center(
                      child: Icon(
                        wishlisted ? Icons.favorite : LucideIcons.heart,
                        size: 14,
                        color: wishlisted ? AppColors.primary : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // 2. Product Details
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Title
                Text(
                  product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),

                // Subtitle
                Text(
                  product.category ?? '440ml • Matte Finish',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),

                // Price Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '₹${product.price.toInt()}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (product.compareAt != null && product.compareAt! > product.price) ...[
                      const SizedBox(width: 4),
                      Text(
                        '₹${product.compareAt!.toInt()}',
                        style: const TextStyle(
                          fontSize: 10,
                          decoration: TextDecoration.lineThrough,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${product.discountPercentage}% OFF',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.discountGreen,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),

                // 3. Quick Action Button
                SizedBox(
                  width: double.infinity,
                  height: 32,
                  child: product.inStock
                      ? ElevatedButton(
                          onPressed: onAddToCart,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF5500),
                            foregroundColor: Colors.black,
                            elevation: 0,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(LucideIcons.shoppingBag, size: 13, color: Colors.black),
                              SizedBox(width: 4),
                              Text(
                                'Add',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                          ),
                          child: const Center(
                            child: Text(
                              'Sold Out',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/constants.dart';
import '../../models/product.dart';
import '../common/shopfront_bottom_nav.dart';
import '../common/shopfront_footer.dart';

class PdpPageData {
  final Product product;
  final List<Product> sameColorShades;
  final List<Product> powerCraftCaps;
  final List<Product> diyCategoryColors;
  final List<Product> automotiveShades;
  final List<Product> preCoats;
  final List<Product> recentlyViewed;
  final List<Product> bestSellers;
  final List<Product> youMightLike;
  final List<Map<String, dynamic>> reviews;

  const PdpPageData({
    required this.product,
    this.sameColorShades = const [],
    this.powerCraftCaps = const [],
    this.diyCategoryColors = const [],
    this.automotiveShades = const [],
    this.preCoats = const [],
    this.recentlyViewed = const [],
    this.bestSellers = const [],
    this.youMightLike = const [],
    this.reviews = const [],
  });
}

class PdpPageShell extends StatefulWidget {
  final Product product;
  final ProductVariant? selectedVariant;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;
  final bool isWishlisted;
  final VoidCallback onToggleWishlist;
  final List<Widget> sections;

  const PdpPageShell({
    super.key,
    required this.product,
    this.selectedVariant,
    required this.quantity,
    required this.onQuantityChanged,
    required this.onAddToCart,
    required this.onBuyNow,
    required this.isWishlisted,
    required this.onToggleWishlist,
    required this.sections,
  });

  @override
  State<PdpPageShell> createState() => _PdpPageShellState();
}

class _PdpPageShellState extends State<PdpPageShell> {
  final PageController _galleryController = PageController();
  int _currentImage = 0;

  @override
  void dispose() {
    _galleryController.dispose();
    super.dispose();
  }

  List<String> get _images {
    final imgs = <String>[];
    if (widget.product.primaryImage != null &&
        widget.product.primaryImage!.isNotEmpty) {
      imgs.add(widget.product.primaryImage!);
    }
    for (final img in widget.product.images) {
      if (img.isNotEmpty && !imgs.contains(img)) imgs.add(img);
    }
    if (imgs.isEmpty) {
      imgs.add(
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/dca43a41-d853-4fde-addf-0188a638ac19.jpg');
    }
    return imgs;
  }

  @override
  Widget build(BuildContext context) {
    final images = _images;
    final bool inStock =
        (widget.selectedVariant?.inStock ?? true) && widget.product.inStock;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Edge-to-edge, borderless 4:5 mobile gallery (starts cleanly below status bar)
              Container(
                color: Colors.black,
                child: Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 4 / 5,
                      child: PageView.builder(
                        controller: _galleryController,
                        itemCount: images.length,
                        onPageChanged: (i) =>
                            setState(() => _currentImage = i),
                        itemBuilder: (_, idx) => Image.network(
                          images[idx],
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppColors.surfaceElevated,
                            child: const Icon(LucideIcons.image,
                                size: 48, color: Color(0xFF525252)),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 14,
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2)),
                          ),
                          child: const Icon(
                            LucideIcons.arrowLeft,
                            size: 17,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 14,
                      child: InkWell(
                        onTap: widget.onToggleWishlist,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2)),
                          ),
                          child: Icon(
                            widget.isWishlisted
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 17,
                            color: widget.isWishlisted
                                ? AppColors.primary
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (images.length > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(images.length, (i) {
                      final active = _currentImage == i;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: active ? 18 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.primary
                              : Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                ),

              // All PDP sections
              ...widget.sections,

              const SizedBox(height: 28),
              const ShopfrontFooter(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            decoration: BoxDecoration(
              color: const Color(0xFF0A0A0C),
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: inStock ? widget.onAddToCart : null,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        side: BorderSide.none,
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(LucideIcons.shoppingCart, size: 16),
                      label: Text(
                        inStock ? 'Add to Cart' : 'Out of Stock',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: inStock ? widget.onBuyNow : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(LucideIcons.zap, size: 16),
                      label: const Text(
                        'Buy Now',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          ShopfrontBottomNav(
            currentIndex: 1,
            onTabSelected: (idx) {
              if (idx == 0) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
          ),
        ],
      ),
    );
  }
}

class PdpHeaderBlock extends StatelessWidget {
  final Product product;
  final ProductVariant? selectedVariant;
  final String? quantityOverride;

  const PdpHeaderBlock({
    super.key,
    required this.product,
    this.selectedVariant,
    this.quantityOverride,
  });

  @override
  Widget build(BuildContext context) {
    final double price = selectedVariant?.price ?? product.price;
    final double? compareAt = selectedVariant?.compareAt ?? product.compareAt;
    final double savings =
        (compareAt != null && compareAt > price) ? compareAt - price : 0;

    final String qtyText = quantityOverride ??
        ((selectedVariant?.label.isNotEmpty ?? false)
            ? selectedVariant!.label
            : '440 ML');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1.2,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              'Quantity: $qtyText',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFFD4D4D8),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Text('•', style: TextStyle(color: Color(0xFF737373))),
            ),
            ...List.generate(5, (i) {
              final filled = i < product.rating.round();
              return Icon(
                filled ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 16,
                color: AppColors.starGold,
              );
            }),
            const SizedBox(width: 5),
            Text(
              '${product.rating.toStringAsFixed(1)} (${product.reviewCount})',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFA3A3A3),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '₹${price.toInt()}',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            if (compareAt != null && compareAt > price) ...[
              const SizedBox(width: 10),
              Text(
                '₹${compareAt.toInt()}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF737373),
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.35)),
                ),
                child: Text(
                  'Save ₹${savings.toInt()}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Inclusive of all taxes',
          style: TextStyle(fontSize: 11.5, color: Color(0xFFA3A3A3)),
        ),
      ],
    );
  }
}

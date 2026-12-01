import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/product.dart';
import '../widgets/common/customer_reviews_carousel.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/common/shopfront_bottom_nav.dart';
import '../widgets/common/shopfront_footer.dart';
import '../widgets/home/product_card_item.dart';
import '../widgets/home/view_all_card_item.dart';
import 'collection_catalog_screen.dart';
import 'product_detail_screen.dart';
import 'search_screen.dart';

/// Mobile storefront page matching `banna-sprays/app/metallic-range/page.tsx`,
/// `MetallicCarousel`, `MetallicFeatures`, and `MetallicUgc`.
class MetallicRangeScreen extends StatefulWidget {
  final ApiClient? apiClient;

  const MetallicRangeScreen({super.key, this.apiClient});

  @override
  State<MetallicRangeScreen> createState() => _MetallicRangeScreenState();
}

class _MetallicRangeScreenState extends State<MetallicRangeScreen> {
  static const String _defaultProductSlug =
      'krayon-gold-finish-spray-paint-metallic-finish';
  static const String _defaultProductImage =
      'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/e637a8ce-40fe-4b9d-b263-510d57068fde.png';

  bool _isLoading = true;
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _loadMetallicProducts();
  }

  TextStyle _metallicGradientTextStyle({double width = 260}) {
    final shader = const LinearGradient(
      colors: [
        Color(0xFFA3A3A3), // neutral-400
        Color(0xFFF5F5F5), // neutral-100
        Color(0xFF737373), // neutral-500
      ],
    ).createShader(Rect.fromLTWH(0, 0, width, 44));
    return TextStyle(foreground: Paint()..shader = shader);
  }

  Future<void> _loadMetallicProducts() async {
    setState(() => _isLoading = true);
    final client = widget.apiClient ?? ApiClient();

    try {
      final res = await client
          .get(
            '${AppConstants.catalogProductsEndpoint}?category_slug=metallic-finish&limit=40',
          )
          .catchError((_) => null);

      final dataList =
          (res is Map && res['data'] is List) ? res['data'] as List : [];

      final products = <Product>[];
      for (final item in dataList) {
        if (item is Map) {
          final prod = Product.fromJson(Map<String, dynamic>.from(item));
          if (prod.hasValidImage && !prod.isPlaceholder) {
            products.add(prod);
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<CustomerReviewCardData> _mapMetallicApiReviews(
    List<dynamic> raw,
    List<CustomerReviewCardData> fallback,
  ) {
    final mapped = <CustomerReviewCardData>[];
    for (int i = 0; i < raw.length; i++) {
      final item = raw[i];
      if (item is! Map) continue;
      final photos = item['photos'] is List ? (item['photos'] as List) : [];
      final firstPhoto = photos.isNotEmpty ? photos.first.toString() : '';
      mapped.add(
        CustomerReviewCardData(
          id: item['id']?.toString() ?? 'metallic-$i',
          author: (item['author_name']?.toString() ?? 'gold.creator')
              .replaceFirst(RegExp(r'^@'), ''),
          image: firstPhoto,
          comment: (item['body']?.toString().isNotEmpty == true)
              ? item['body'].toString()
              : (item['title']?.toString() ?? ''),
          productName: item['product_name']?.toString().isNotEmpty == true
              ? item['product_name'].toString()
              : 'Metallic Range Spray',
          productSlug: item['product_slug']?.toString().isNotEmpty == true
              ? item['product_slug'].toString()
              : _defaultProductSlug,
          productImage: item['product_image']?.toString().isNotEmpty == true
              ? item['product_image'].toString()
              : _defaultProductImage,
        ),
      );
    }
    return mapped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020202),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(52),
        child: SafeArea(
          bottom: false,
          child: ShopfrontAppBar(
            leading: IconButton(
              icon: const Icon(
                LucideIcons.arrowLeft,
                color: Colors.white,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadMetallicProducts,
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Mobile Hero Banner (1125x1710)
              AspectRatio(
                aspectRatio: 1125 / 1710,
                child: Image.asset(
                  'assets/home/mobile/hero/Krayon_Chrome_1125x1710.webp',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, __, ___) =>
                      Container(color: AppColors.surfaceElevated),
                ),
              ),

              // 2. MetallicCarousel: "A bold metallic finish"
              if (_isLoading || _products.isNotEmpty) ...[
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: RichText(
                    text: TextSpan(
                      style: GoogleFonts.bricolageGrotesque(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        height: 1.08,
                        letterSpacing: -0.8,
                        color: Colors.white,
                      ),
                      children: [
                        const TextSpan(text: 'A bold '),
                        TextSpan(
                          text: 'metallic finish',
                          style: _metallicGradientTextStyle(width: 220),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_isLoading)
                  const SizedBox(
                    height: 260,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 278,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _products.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, idx) {
                        if (idx == _products.length) {
                          return ViewAllCardItem(
                            label: 'View All',
                            sublabel: 'All Metallic Shades',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CollectionCatalogScreen(
                                    title: 'Metallic Range',
                                    subtitle:
                                        'Sparkling metallic flake finishes for metals & accents',
                                    categorySlug: 'metallic-finish',
                                    fallbackKeyword: 'metallic',
                                  ),
                                ),
                              );
                            },
                          );
                        }
                        final prod = _products[idx];
                        return ProductCardItem(
                          product: prod,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductDetailScreen(product: prod),
                              ),
                            );
                          },
                          onAddToCart: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Added "${prod.title}" to cart'),
                                backgroundColor: AppColors.surfaceElevated,
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
              ],

              // 3. MetallicFeatures: "Make every surface stand out"
              const SizedBox(height: 36),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Center(
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: GoogleFonts.bricolageGrotesque(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            height: 1.08,
                            letterSpacing: -0.7,
                            color: Colors.white,
                          ),
                          children: [
                            const TextSpan(text: 'Make every surface '),
                            TextSpan(
                              text: 'stand out',
                              style: _metallicGradientTextStyle(width: 180),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Smooth metallic shine with a premium finish',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFA3A3A3),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 410,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: 3,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (_, idx) {
                    const assets = [
                      'assets/range/cards/1.webp',
                      'assets/range/cards/2.webp',
                      'assets/range/cards/3.webp',
                    ];
                    return Container(
                      width: 274,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                        color: const Color(0xFF020202),
                      ),
                      child: Image.asset(
                        assets[idx],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(color: AppColors.surfaceElevated),
                      ),
                    );
                  },
                ),
              ),

              // 4. MetallicUgc: "Shine like metal. Finish like perfection."
              const SizedBox(height: 44),
              CustomerReviewsCarousel(
                titlePrefix: 'Shine like metal.\n',
                titleHighlight: 'Finish like perfection.',
                titleHighlightStyle: _metallicGradientTextStyle(width: 290),
                subtitle:
                    'From decor to custom builds, our Metallic Finish Sprays deliver a brilliant, mirror-like shine that elevates every surface.',
                initialReviews: const [],
                apiEndpoint:
                    '/web/reviews/?category_slug=metallic-range&need_slug=metallic',
                apiClient: widget.apiClient,
                mapApiResponse: _mapMetallicApiReviews,
                onShopProduct: (item) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(
                        product: Product(
                          id: item.productSlug,
                          title: item.productName,
                          slug: item.productSlug,
                          price: 349,
                          primaryImage: item.productImage,
                          category: 'Metallic Range',
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 36),
              const ShopfrontFooter(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ShopfrontBottomNav(
        currentIndex: 1,
        activeRoute: '/metallic-range',
        onTabSelected: (idx) {
          if (idx == 0) {
            Navigator.of(context).popUntil((r) => r.isFirst);
          } else if (idx == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            );
          }
        },
      ),
    );
  }
}

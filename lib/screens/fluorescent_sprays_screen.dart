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

class _FluoStepBullet {
  final IconData icon;
  final String title;
  final String description;

  const _FluoStepBullet({
    required this.icon,
    required this.title,
    required this.description,
  });
}

/// Mobile storefront page matching `banna-sprays/app/fluorescent-sprays/page.tsx`,
/// `FluorescentCarousel`, `FluorescentFeatures`, `DiySteps`, and `FluorescentUGC`.
class FluorescentSpraysScreen extends StatefulWidget {
  final ApiClient? apiClient;

  const FluorescentSpraysScreen({super.key, this.apiClient});

  @override
  State<FluorescentSpraysScreen> createState() =>
      _FluorescentSpraysScreenState();
}

class _FluorescentSpraysScreenState extends State<FluorescentSpraysScreen> {
  static const Color _neonAccent = Color(0xFF39FF5A);

  static const List<_FluoStepBullet> _step1Bullets = [
    _FluoStepBullet(
      icon: LucideIcons.sparkles,
      title: 'WHITE BASE',
      description: 'Boosts neon brightness and vibrancy.',
    ),
    _FluoStepBullet(
      icon: LucideIcons.layers,
      title: 'EVEN COVERAGE',
      description: 'Creates a smooth base for uniform colour.',
    ),
  ];

  static const List<_FluoStepBullet> _step2Bullets = [
    _FluoStepBullet(
      icon: LucideIcons.sprayCan,
      title: 'THIN, EVEN PASSES',
      description: 'Build smooth, vibrant colour without runs.',
    ),
    _FluoStepBullet(
      icon: LucideIcons.timer,
      title: '10-MINUTE DRY TIME',
      description: 'Let each coat dry before adding the next.',
    ),
  ];

  static const List<_FluoStepBullet> _step3Bullets = [
    _FluoStepBullet(
      icon: LucideIcons.sun,
      title: 'UV & WEATHER PROTECTION',
      description: 'Helps protect colour from fading outdoors.',
    ),
    _FluoStepBullet(
      icon: LucideIcons.shield,
      title: 'ADDED DURABILITY',
      description: 'Helps resist scratches and everyday wear.',
    ),
  ];

  static const List<CustomerReviewCardData> _curatedFluorescentReviews = [
    CustomerReviewCardData(
      id: 'flou-1',
      author: 'art_by_aarav',
      image: 'assets/flou/FluorescentSprays/Fluorescent-testim-1.webp',
      comment:
          'Created this textured neon canvas art using Fluorescent Green! The vibrance and depth under lighting is incredible. 💚',
      productName: 'Fluorescent Green',
      productSlug: 'krayon-fluorescent-green-spray-paint-400ml',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/b5fcfcf5-f381-4e81-b9a4-2a4cc17c0cc9.png',
    ),
    CustomerReviewCardData(
      id: 'flou-2',
      author: 'pink_palette_art',
      image: 'assets/flou/FluorescentSprays/Fluorescent-testim-2.webp',
      comment:
          'Hand-painted this concentric heart canvas using Fluorescent Pink! That radiant neon pop is absolutely gorgeous. 💕',
      productName: 'Fluorescent Pink',
      productSlug: 'krayon-fluorescent-pink-spray-paint-400ml',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/600ac398-11d2-45f4-abd0-b68095623b26.png',
    ),
    CustomerReviewCardData(
      id: 'flou-3',
      author: 'decor.diaries',
      image: 'assets/flou/FluorescentSprays/Fluorescent-testim-3.webp',
      comment:
          'Upcycled this glass bottle vase with Fluorescent Orange! The bold neon finish completely transforms the space. 🧡',
      productName: 'Fluorescent Orange',
      productSlug: 'krayon-fluorescent-orange-spray-paint-400ml',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/2f9c1ed7-f28d-4104-9ad3-19cb749785a5.png',
    ),
    CustomerReviewCardData(
      id: 'flou-4',
      author: 'botanical.glow',
      image: 'assets/flou/FluorescentSprays/Fluorescent-testim-4.webp',
      comment:
          'Spruced up this indoor flower planter with Fluorescent Green! Gives the room such a lively, high-visibility pop. 🌿💚',
      productName: 'Fluorescent Green',
      productSlug: 'krayon-fluorescent-green-spray-paint-400ml',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/b5fcfcf5-f381-4e81-b9a4-2a4cc17c0cc9.png',
    ),
    CustomerReviewCardData(
      id: 'flou-5',
      author: 'crafty_corner',
      image: 'assets/flou/FluorescentSprays/Fluorescent-testim-5.webp',
      comment:
          'Brightened up our display pieces with Fluorescent Yellow! Brilliant sunny radiance in daytime and glowing pop at night. 💛',
      productName: 'Fluorescent Yellow',
      productSlug: 'krayon-fluorescent-yellow-spray-paint-400ml',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/8e88e667-5d7a-49a5-89d7-e1fe8920f804.png',
    ),
  ];

  bool _isLoading = true;
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _loadFluorescentProducts();
  }

  Future<void> _loadFluorescentProducts() async {
    setState(() => _isLoading = true);
    final client = widget.apiClient ?? ApiClient();

    try {
      final res = await client
          .get(
            '${AppConstants.catalogProductsEndpoint}?category_slug=fluorescent-shades&limit=40',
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

  List<CustomerReviewCardData> _mapFluorescentApiReviews(
    List<dynamic> raw,
    List<CustomerReviewCardData> fallback,
  ) {
    final mapped = <CustomerReviewCardData>[];
    for (int i = 0; i < raw.length; i++) {
      final item = raw[i];
      if (item is! Map) continue;
      final photos = item['photos'] is List ? (item['photos'] as List) : [];
      final rawPhoto =
          photos.isNotEmpty ? photos.first.toString().toLowerCase() : '';

      CustomerReviewCardData matchedCurated = fallback[i % fallback.length];
      for (final candidate in fallback) {
        final match = RegExp(r'testim-(\d+)', caseSensitive: false)
            .firstMatch(candidate.image);
        if (match != null && rawPhoto.contains('testim-${match.group(1)}')) {
          matchedCurated = candidate;
          break;
        }
      }

      mapped.add(
        CustomerReviewCardData(
          id: item['id']?.toString() ?? matchedCurated.id,
          author: matchedCurated.author,
          image: matchedCurated.image,
          comment: matchedCurated.comment,
          productName: matchedCurated.productName,
          productSlug: matchedCurated.productSlug,
          productImage: matchedCurated.productImage,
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
        onRefresh: _loadFluorescentProducts,
        color: _neonAccent,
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
                  'assets/home/mobile/hero/Krayon_Fluorescent_Hero_1125x1710.webp',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, __, ___) =>
                      Container(color: AppColors.surfaceElevated),
                ),
              ),

              // 2. FluorescentCarousel: "Go Bold, Go Neon"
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
                      children: const [
                        TextSpan(
                          text: 'Go Bold, ',
                          style: TextStyle(color: _neonAccent),
                        ),
                        TextSpan(text: 'Go Neon'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_isLoading)
                  const SizedBox(
                    height: 260,
                    child: Center(
                      child: CircularProgressIndicator(color: _neonAccent),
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
                            sublabel: 'All Neon Shades',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CollectionCatalogScreen(
                                    title: 'Flourescent Sprays',
                                    subtitle:
                                        'High-visibility neon colours that glow under UV light',
                                    categorySlug: 'fluorescent-shades',
                                    fallbackKeyword: 'fluorescent',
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

              // 3. FluorescentFeatures: "Why choose Krayon fluorescent?"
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
                          children: const [
                            TextSpan(text: 'Why choose Krayon '),
                            TextSpan(
                              text: 'fluorescent?',
                              style: TextStyle(color: _neonAccent),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Bright, high-impact colours that make every project stand out',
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
                      'assets/flou/cards/1.webp',
                      'assets/flou/cards/2.webp',
                      'assets/flou/cards/3.webp',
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

              // 4. DiySteps: "Get the brightest neon finish"
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: GoogleFonts.bricolageGrotesque(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        height: 1.08,
                        letterSpacing: -0.8,
                        color: Colors.white,
                      ),
                      children: const [
                        TextSpan(text: 'Get the '),
                        TextSpan(
                          text: 'brightest',
                          style: TextStyle(color: _neonAccent),
                        ),
                        TextSpan(text: ' neon finish'),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              const _FluoStepPanel(
                imageAsset: 'assets/flou/steps/1.webp',
                titleSpans: [
                  TextSpan(text: 'Start with a '),
                  TextSpan(
                    text: 'White Base',
                    style: TextStyle(color: _neonAccent),
                  ),
                ],
                body:
                    'Fluorescent colours look brighter over a solid white base',
                bullets: _step1Bullets,
              ),
              const SizedBox(height: 28),
              const _FluoStepPanel(
                imageAsset: 'assets/flou/steps/2.webp',
                titleSpans: [
                  TextSpan(text: 'Apply Light '),
                  TextSpan(
                    text: 'Neon',
                    style: TextStyle(color: _neonAccent),
                  ),
                  TextSpan(text: ' Coats'),
                ],
                body:
                    'Shake well and apply 2-3 thin coats from 8-10 inches away. Allow 10 minutes between coats',
                bullets: _step2Bullets,
              ),
              const SizedBox(height: 28),
              const _FluoStepPanel(
                imageAsset: 'assets/flou/steps/3.webp',
                titleSpans: [
                  TextSpan(
                    text: 'Finish',
                    style: TextStyle(color: _neonAccent),
                  ),
                  TextSpan(text: ' With Clear Lacquer'),
                ],
                body:
                    'Seal the neon colour with Banna Lacquer Spray for added protection and lasting vibrancy',
                bullets: _step3Bullets,
              ),

              // 5. FluorescentUGC: "See neon in action"
              const SizedBox(height: 44),
              CustomerReviewsCarousel(
                titlePrefix: 'See ',
                titleHighlight: 'neon',
                titleSuffix: ' in action',
                accentColor: _neonAccent,
                subtitle:
                    'Real creations made brighter with Krayon Fluorescent Sprays',
                initialReviews: _curatedFluorescentReviews,
                apiEndpoint:
                    '/web/reviews/?category_slug=fluorescent-sprays&need_slug=fluorescent',
                apiClient: widget.apiClient,
                mapApiResponse: _mapFluorescentApiReviews,
                onShopProduct: (item) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(
                        product: Product(
                          id: item.productSlug,
                          title: item.productName,
                          slug: item.productSlug,
                          price: 299,
                          primaryImage: item.productImage,
                          category: 'Fluorescent Sprays',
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
        activeRoute: '/fluorescent-sprays',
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

class _FluoStepPanel extends StatelessWidget {
  final String imageAsset;
  final List<InlineSpan> titleSpans;
  final String body;
  final List<_FluoStepBullet> bullets;

  const _FluoStepPanel({
    required this.imageAsset,
    required this.titleSpans,
    required this.body,
    required this.bullets,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Image.asset(
            imageAsset,
            fit: BoxFit.cover,
            width: double.infinity,
            errorBuilder: (_, __, ___) =>
                Container(color: AppColors.surfaceElevated),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  style: GoogleFonts.bricolageGrotesque(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                    letterSpacing: -0.6,
                    color: Colors.white,
                  ),
                  children: titleSpans,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                body,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: Color(0xFFA3A3A3),
                ),
              ),
              const SizedBox(height: 20),
              for (int i = 0; i < bullets.length; i++) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF39FF5A).withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF39FF5A).withValues(alpha: 0.20),
                        ),
                      ),
                      child: Icon(
                        bullets[i].icon,
                        size: 22,
                        color: const Color(0xFF39FF5A),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bullets[i].title,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.2,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            bullets[i].description,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.45,
                              color: Color(0xFFA3A3A3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (i < bullets.length - 1) const SizedBox(height: 18),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

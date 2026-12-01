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

class _HeatStepBullet {
  final IconData icon;
  final String title;
  final String description;

  const _HeatStepBullet({
    required this.icon,
    required this.title,
    required this.description,
  });
}

/// Mobile storefront page matching `banna-sprays/app/heat-resistant/page.tsx`,
/// `HeatCarousel`, `HeatFeatures`, `HeatSteps`, and `HeatUGC`.
class HeatResistantScreen extends StatefulWidget {
  final ApiClient? apiClient;

  const HeatResistantScreen({super.key, this.apiClient});

  @override
  State<HeatResistantScreen> createState() => _HeatResistantScreenState();
}

class _HeatResistantScreenState extends State<HeatResistantScreen> {
  static const List<_HeatStepBullet> _step1Bullets = [
    _HeatStepBullet(
      icon: LucideIcons.sparkles,
      title: 'Clean the surface',
      description: 'Remove dust, dirt, oil and grease completely.',
    ),
    _HeatStepBullet(
      icon: LucideIcons.brush,
      title: 'Remove rust & old coatings',
      description:
          'Use a wire brush or sandpaper to clear rust and loose paint.',
    ),
    _HeatStepBullet(
      icon: LucideIcons.sun,
      title: 'Dry thoroughly',
      description:
          'Make sure the surface is clean and completely dry before spraying.',
    ),
  ];

  static const List<_HeatStepBullet> _step2Bullets = [
    _HeatStepBullet(
      icon: LucideIcons.sprayCan,
      title: 'Spray in light coats',
      description: 'Shake well and spray from 20–30 cm away.',
    ),
    _HeatStepBullet(
      icon: LucideIcons.flame,
      title: 'Built for high heat',
      description:
          'Withstands temperatures up to 800°C for reliable protection.',
    ),
    _HeatStepBullet(
      icon: LucideIcons.shieldCheck,
      title: 'Helps prevent corrosion',
      description:
          'Creates a protective layer against moisture, oxidation and heat.',
    ),
  ];

  static const List<CustomerReviewCardData> _curatedHeatReviews = [
    CustomerReviewCardData(
      id: 'heat-1',
      author: 'bbq.master',
      image: 'assets/heatregistant/testimonials/heat-res-testim-1.webp',
      comment: 'Grill grates stay rust-free and ready for the next BBQ! 🥩',
      productName: 'Heat Resistant Matte Black',
      productSlug: 'krayon-heat-resistant-spray-paint-matte-black-400ml',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/ef63750d-825f-418f-a073-cea10c40c123.png',
    ),
    CustomerReviewCardData(
      id: 'heat-2',
      author: 'engine.care',
      image: 'assets/heatregistant/testimonials/heat-res-testim-2.webp',
      comment:
          'Handles extreme heat like a pro. Keeps my engine looking fresh. 💯',
      productName: 'Heat Resistant Matte Black',
      productSlug: 'krayon-heat-resistant-spray-paint-matte-black-400ml',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/ef63750d-825f-418f-a073-cea10c40c123.png',
    ),
    CustomerReviewCardData(
      id: 'heat-3',
      author: 'exhaust.king',
      image: 'assets/heatregistant/testimonials/heat-res-testim-3.webp',
      comment:
          'Perfect for my bike exhaust! No more discoloration or burn marks. 🔥',
      productName: 'Heat Resistant Glossy Black',
      productSlug: 'krayon-heat-resistant-spray-paint-glossy-black-400ml',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/5a1fbd40-3bba-40f1-b236-2c0283195ec7.png',
    ),
    CustomerReviewCardData(
      id: 'heat-4',
      author: 'kitchen.gear',
      image: 'assets/heatregistant/testimonials/heat-res-testim-4.webp',
      comment: 'Used on my stove burner, looks clean and stays protected! ✨',
      productName: 'Heat Resistant Matte Black',
      productSlug: 'krayon-heat-resistant-spray-paint-matte-black-400ml',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/ef63750d-825f-418f-a073-cea10c40c123.png',
    ),
    CustomerReviewCardData(
      id: 'heat-5',
      author: 'industry.pro',
      image: 'assets/heatregistant/testimonials/heat-res-testim-5.webp',
      comment: 'Great for high heat pipes and industrial applications. 💪',
      productName: 'Heat Resistant Silver',
      productSlug: 'krayon-heat-resistant-spray-paint-silver-400ml',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/cc81c2ff-7432-4843-98f8-ac700faac9c3.png',
    ),
  ];

  bool _isLoading = true;
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _loadHeatProducts();
  }

  Future<void> _loadHeatProducts() async {
    setState(() => _isLoading = true);
    final client = widget.apiClient ?? ApiClient();

    try {
      dynamic res = await client
          .get('${AppConstants.catalogProductsEndpoint}?search=heat&limit=20')
          .catchError((_) => null);

      List<dynamic> dataList =
          (res is Map && res['data'] is List) ? res['data'] as List : [];

      // Fallback matching heat-resistant/page.tsx
      if (dataList.isEmpty) {
        res = await client
            .get(
              '${AppConstants.catalogProductsEndpoint}?category_slug=high-temperature-resistant&limit=20',
            )
            .catchError((_) => null);
        if (res is Map && res['data'] is List) {
          dataList = res['data'] as List;
        }
      }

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

  List<CustomerReviewCardData> _mapHeatApiReviews(
    List<dynamic> raw,
    List<CustomerReviewCardData> fallback,
  ) {
    final mapped = <CustomerReviewCardData>[];
    for (int i = 0; i < raw.length; i++) {
      final item = raw[i];
      if (item is! Map) continue;
      final photos = item['photos'] is List ? (item['photos'] as List) : [];
      final firstPhoto = photos.isNotEmpty ? photos.first.toString() : '';
      final curated = fallback[i % fallback.length];
      mapped.add(
        CustomerReviewCardData(
          id: item['id']?.toString() ?? curated.id,
          author: (item['author_name']?.toString() ?? curated.author)
              .replaceFirst(RegExp(r'^@'), ''),
          image: firstPhoto.isNotEmpty ? firstPhoto : curated.image,
          comment: (item['body']?.toString().isNotEmpty == true)
              ? item['body'].toString()
              : (item['title']?.toString().isNotEmpty == true
                  ? item['title'].toString()
                  : curated.comment),
          productName: item['product_name']?.toString().isNotEmpty == true
              ? item['product_name'].toString()
              : curated.productName,
          productSlug: item['product_slug']?.toString().isNotEmpty == true
              ? item['product_slug'].toString()
              : curated.productSlug,
          productImage: item['product_image']?.toString().isNotEmpty == true
              ? item['product_image'].toString()
              : curated.productImage,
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
        onRefresh: _loadHeatProducts,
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
                  'assets/home/mobile/hero/Krayon_Heat_Resistant_Hero_1125x1710.webp',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, __, ___) =>
                      Container(color: AppColors.surfaceElevated),
                ),
              ),

              // 2. HeatCarousel: "Heat Resistant Sprays"
              if (_isLoading || _products.isNotEmpty) ...[
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Heat Resistant Sprays',
                    style: GoogleFonts.bricolageGrotesque(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      height: 1.08,
                      letterSpacing: -0.8,
                      color: Colors.white,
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
                            sublabel: 'All Heat Sprays',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CollectionCatalogScreen(
                                    title: 'Heat Resistant',
                                    subtitle:
                                        'Engine block & silencer paint withstands up to 800°C',
                                    categorySlug: 'high-temperature-resistant',
                                    fallbackKeyword: 'heat',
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

              // 3. HeatFeatures: "Why choose Krayon heat resistant"
              const SizedBox(height: 36),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: GoogleFonts.bricolageGrotesque(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                          letterSpacing: -0.7,
                          color: Colors.white,
                        ),
                        children: const [
                          TextSpan(text: 'Why choose Krayon '),
                          TextSpan(
                            text: 'heat resistant',
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Built to handle high temperatures with reliable, lasting protection',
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
                      'assets/heatregistant/cards/1.webp',
                      'assets/heatregistant/cards/2.webp',
                      'assets/heatregistant/cards/3.webp',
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

              // 4. HeatSteps: "Build a heat-resistant finish"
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
                        TextSpan(text: 'Build a '),
                        TextSpan(
                          text: 'heat-resistant finish',
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              const _HeatStepPanel(
                imageAsset: 'assets/heatregistant/steps/1.webp',
                titlePrefix: '',
                highlightWord: 'Prepare',
                titleSuffix: ' the Surface',
                highlightFirst: true,
                body:
                    'A clean, dry surface helps the coating adhere evenly & perform better under heat.',
                bullets: _step1Bullets,
              ),
              const SizedBox(height: 28),
              const _HeatStepPanel(
                imageAsset: 'assets/heatregistant/steps/2.webp',
                titlePrefix: 'Spray for Even\n',
                highlightWord: 'Heat Protection',
                titleSuffix: '',
                highlightFirst: false,
                body:
                    'Apply light, even coats to build a durable heat-resistant finish',
                bullets: _step2Bullets,
              ),

              // 5. HeatUGC: "Built for extreme heat" via reusable CustomerReviewsCarousel
              const SizedBox(height: 44),
              CustomerReviewsCarousel(
                titlePrefix: 'Built for ',
                titleHighlight: 'extreme heat',
                subtitle:
                    'Real stories from builders and automotive enthusiasts who trust Krayon High-Temp Sprays',
                initialReviews: _curatedHeatReviews,
                apiEndpoint:
                    '/web/reviews/?category_slug=heat-resistant-sprays&need_slug=heat-resistant',
                apiClient: widget.apiClient,
                mapApiResponse: _mapHeatApiReviews,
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
                          category: 'Heat Resistant',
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
        activeRoute: '/heat-resistant',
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

class _HeatStepPanel extends StatelessWidget {
  final String imageAsset;
  final String titlePrefix;
  final String highlightWord;
  final String titleSuffix;
  final bool highlightFirst;
  final String body;
  final List<_HeatStepBullet> bullets;

  const _HeatStepPanel({
    required this.imageAsset,
    required this.titlePrefix,
    required this.highlightWord,
    required this.titleSuffix,
    required this.highlightFirst,
    required this.body,
    required this.bullets,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Full-bleed square step image (order-1 on mobile)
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
                  children: highlightFirst
                      ? [
                          TextSpan(
                            text: highlightWord,
                            style: const TextStyle(color: AppColors.primary),
                          ),
                          TextSpan(text: titleSuffix),
                        ]
                      : [
                          TextSpan(text: titlePrefix),
                          TextSpan(
                            text: highlightWord,
                            style: const TextStyle(color: AppColors.primary),
                          ),
                          if (titleSuffix.isNotEmpty)
                            TextSpan(text: titleSuffix),
                        ],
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
                        color: AppColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.20),
                        ),
                      ),
                      child: Icon(
                        bullets[i].icon,
                        size: 22,
                        color: AppColors.primary,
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

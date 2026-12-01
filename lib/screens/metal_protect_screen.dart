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

class _MetalStepBullet {
  final IconData icon;
  final String title;
  final String description;

  const _MetalStepBullet({
    required this.icon,
    required this.title,
    required this.description,
  });
}

/// Mobile storefront page matching `banna-sprays/app/metal-protect/page.tsx`,
/// `MetalCarousel`, `MetalFeatures`, `MetalSteps`, and `MetalUGC`.
class MetalProtectScreen extends StatefulWidget {
  final ApiClient? apiClient;

  const MetalProtectScreen({super.key, this.apiClient});

  @override
  State<MetalProtectScreen> createState() => _MetalProtectScreenState();
}

class _MetalProtectScreenState extends State<MetalProtectScreen> {
  static const List<String> _ts50ProductIds = [
    '1b811b17-6265-4259-b87d-cd9897dda3df',
    '2b811b17-6265-4259-b87d-cd9897dda3df',
  ];

  static const List<_MetalStepBullet> _step1Bullets = [
    _MetalStepBullet(
      icon: LucideIcons.search,
      title: 'Check the surface',
      description: 'Look for rust, flaking, corrosion or weak spots.',
    ),
    _MetalStepBullet(
      icon: LucideIcons.target,
      title: 'Identify the issue',
      description: 'Know the level of damage to choose the right protection.',
    ),
    _MetalStepBullet(
      icon: LucideIcons.clipboardCheck,
      title: 'Plan your protection',
      description: 'The right assessment helps you get long lasting results.',
    ),
  ];

  static const List<_MetalStepBullet> _step2Bullets = [
    _MetalStepBullet(
      icon: LucideIcons.shieldCheck,
      title: 'Protective Barrier',
      description: 'Creates a tough layer that blocks moisture and air.',
    ),
    _MetalStepBullet(
      icon: LucideIcons.droplet,
      title: 'Locks Out Moisture',
      description: 'Prevents water from reaching the metal and causing corrosion.',
    ),
    _MetalStepBullet(
      icon: LucideIcons.clock,
      title: 'Long Lasting Protection',
      description: 'Extends the life of metal surfaces and keeps them looking new.',
    ),
  ];

  static const List<CustomerReviewCardData> _curatedMetalReviews = [
    CustomerReviewCardData(
      id: 'metal-1',
      author: 'garage.fixdiaries',
      image: 'assets/metal/testimonials/rusttestim1.webp',
      comment:
          'Freed jammed balcony gate hinges in under 30 seconds and stopped monsoon rust cold.',
      productName: 'TS 50 Anti Rust Spray',
      productSlug: 'ts-50-anti-rust-spray-anti-corrosion-metal-protection-aerosol',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/1b8c4f7d-3f82-4a7d-809c-17eaec641a26.png',
    ),
    CustomerReviewCardData(
      id: 'metal-2',
      author: 'vikram_tools',
      image: 'assets/metal/testimonials/rusttestim2.webp',
      comment:
          'Kept my workshop pliers and garden shears squeak-free and rust-resistant all season.',
      productName: 'TS 50 Anti Rust Spray',
      productSlug: 'ts-50-anti-rust-spray-anti-corrosion-metal-protection-aerosol',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/1b8c4f7d-3f82-4a7d-809c-17eaec641a26.png',
    ),
    CustomerReviewCardData(
      id: 'metal-3',
      author: 'deepak_rides',
      image: 'assets/metal/testimonials/rusttestim3.webp',
      comment:
          'Works like magic on bike bolts, stands, and damp wiring harnesses.',
      productName: 'TS 50 Anti Rust Spray',
      productSlug: 'ts-50-anti-rust-spray-anti-corrosion-metal-protection-aerosol',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/1b8c4f7d-3f82-4a7d-809c-17eaec641a26.png',
    ),
    CustomerReviewCardData(
      id: 'metal-4',
      author: 'arun_homecare',
      image: 'assets/metal/testimonials/rusttestim4.webp',
      comment:
          'Applied once on sliding window tracks and iron grills — smooth and rust-free.',
      productName: 'TS 50 Anti Rust Spray',
      productSlug: 'ts-50-anti-rust-spray-anti-corrosion-metal-protection-aerosol',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/1b8c4f7d-3f82-4a7d-809c-17eaec641a26.png',
    ),
    CustomerReviewCardData(
      id: 'metal-5',
      author: 'ravi_auto',
      image: 'assets/metal/testimonials/rusttestim5.webp',
      comment:
          'Loosened seized caliper bolts quickly without messy dripping.',
      productName: 'TS 50 Anti Rust Spray',
      productSlug: 'ts-50-anti-rust-spray-anti-corrosion-metal-protection-aerosol',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/1b8c4f7d-3f82-4a7d-809c-17eaec641a26.png',
    ),
    CustomerReviewCardData(
      id: 'metal-6',
      author: 'sanjay_builds',
      image: 'assets/metal/testimonials/rusttestim6.webp',
      comment:
          'Essential can for every home toolbox — great penetration and protective finish.',
      productName: 'TS 50 Anti Rust Spray',
      productSlug: 'ts-50-anti-rust-spray-anti-corrosion-metal-protection-aerosol',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/1b8c4f7d-3f82-4a7d-809c-17eaec641a26.png',
    ),
  ];

  bool _isLoading = true;
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _loadMetalProducts();
  }

  Future<void> _loadMetalProducts() async {
    setState(() => _isLoading = true);
    final client = widget.apiClient ?? ApiClient();

    try {
      final res = await client
          .get('${AppConstants.catalogProductsEndpoint}?category_slug=metal-protection&limit=40')
          .catchError((_) => null);

      final rawItems = <Map<String, dynamic>>[];
      if (res is Map && res['data'] is List) {
        for (final item in res['data'] as List) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            final slug = (map['slug'] ?? '').toString().toLowerCase();
            final title = (map['name'] ?? map['title'] ?? '').toString().toLowerCase();
            final cat = (map['category'] ?? '').toString().toLowerCase();
            if (!slug.contains('heat-resistant') &&
                !title.contains('heat resistant') &&
                !cat.contains('heat')) {
              rawItems.add(map);
            }
          }
        }
      }

      // Direct TS-50 product fallback matching metal-protect/page.tsx
      for (final tsId in _ts50ProductIds) {
        final alreadyPresent = rawItems.any((p) => p['id']?.toString() == tsId);
        if (!alreadyPresent) {
          try {
            final tsRes = await client
                .get('${AppConstants.catalogProductsEndpoint}/$tsId')
                .catchError((_) => null);
            if (tsRes is Map && tsRes['id'] != null) {
              rawItems.add(Map<String, dynamic>.from(tsRes));
            }
          } catch (_) {}
        }
      }

      final seenIds = <String>{};
      final seenSlugs = <String>{};
      final deduped = <Product>[];

      for (final map in rawItems) {
        final idKey = (map['id'] ?? '').toString();
        final slugKey = (map['slug'] ?? '').toString().toLowerCase();
        if (slugKey == 'rust-protection-kit' || idKey == 'rust-protection-kit') {
          continue;
        }
        if (idKey.contains('-duplicate')) continue;
        if (idKey.isNotEmpty && seenIds.contains(idKey)) continue;
        if (slugKey.isNotEmpty && seenSlugs.contains(slugKey)) continue;
        if (idKey.isNotEmpty) seenIds.add(idKey);
        if (slugKey.isNotEmpty) seenSlugs.add(slugKey);

        final prod = Product.fromJson(map);
        if (prod.hasValidImage && !prod.isPlaceholder) {
          deduped.add(prod);
        }
      }

      // Sort 440ml first, then 110ml (descending price)
      deduped.sort((a, b) => b.price.compareTo(a.price));

      if (!mounted) return;
      setState(() {
        _products = deduped;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<CustomerReviewCardData> _mapMetalApiReviews(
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
        onRefresh: _loadMetalProducts,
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
                  'assets/home/mobile/hero/TS50_Anti_Rust_Hero_1125x1710.webp',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, __, ___) =>
                      Container(color: AppColors.surfaceElevated),
                ),
              ),

              // 2. MetalCarousel: "Stop rust before it starts"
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
                        text: 'Stop rust',
                        style: TextStyle(color: AppColors.primary),
                      ),
                      TextSpan(text: ' before it starts'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              if (_isLoading)
                const SizedBox(
                  height: 260,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (_products.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    decoration: BoxDecoration(
                      color: const Color(0xFF020202),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'No anti-rust sprays found.',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFA3A3A3),
                        ),
                      ),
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
                          sublabel: 'All Metal Sprays',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CollectionCatalogScreen(
                                  title: 'Anti-Rust',
                                  subtitle:
                                      'Heavy-duty corrosion barrier for exterior metals',
                                  categorySlug: 'metal-protection',
                                  fallbackKeyword: 'rust',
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
                              builder: (_) => ProductDetailScreen(product: prod),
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

              // 3. MetalFeatures: "Stop rust, shield metal, protect longer"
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
                          TextSpan(text: 'Stop rust, shield metal, '),
                          TextSpan(
                            text: 'protect longer',
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Fight rust & help prevent future corrosion with Banna Anti-Rust Sprays',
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
                      'assets/metal/feature/1.webp',
                      'assets/metal/feature/2.webp',
                      'assets/metal/feature/3.webp',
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

              // 4. MetalSteps: "Protect metal in 2 simple steps"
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
                        TextSpan(text: 'Protect metal in '),
                        TextSpan(
                          text: '2 simple steps',
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              const _MetalStepPanel(
                imageAsset: 'assets/metal/steps/1.webp',
                highlightWord: 'Assess',
                titleRest: ' the Surface',
                body: 'Rust, corrosion or wear? Start by assessing the damage.',
                bullets: _step1Bullets,
              ),
              const SizedBox(height: 28),
              const _MetalStepPanel(
                imageAsset: 'assets/metal/steps/2.webp',
                highlightWord: 'Sealing',
                titleRest: ' the Surface',
                body: 'Lock out moisture to prevent future rusting.',
                bullets: _step2Bullets,
              ),

              // 5. MetalUGC: "See it in action" via reusable CustomerReviewsCarousel
              const SizedBox(height: 44),
              CustomerReviewsCarousel(
                titlePrefix: 'See it ',
                titleHighlight: 'in action',
                subtitle:
                    'Real customer experiences with Banna Anti-Rust Spray on everyday metal surfaces',
                initialReviews: _curatedMetalReviews,
                apiEndpoint:
                    '/web/reviews/?category_slug=metal-protect&need_slug=protect-metal',
                apiClient: widget.apiClient,
                mapApiResponse: _mapMetalApiReviews,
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
                          category: 'Metal Protection',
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
        activeRoute: '/metal-protect',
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

class _MetalStepPanel extends StatelessWidget {
  final String imageAsset;
  final String highlightWord;
  final String titleRest;
  final String body;
  final List<_MetalStepBullet> bullets;

  const _MetalStepPanel({
    required this.imageAsset,
    required this.highlightWord,
    required this.titleRest,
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
                  children: [
                    TextSpan(
                      text: highlightWord,
                      style: const TextStyle(color: AppColors.primary),
                    ),
                    TextSpan(text: titleRest),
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

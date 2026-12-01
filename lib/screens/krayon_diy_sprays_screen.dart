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
import 'all_diy_sprays_screen.dart';
import 'fluorescent_sprays_screen.dart';
import 'heat_resistant_screen.dart';
import 'metallic_range_screen.dart';
import 'product_detail_screen.dart';
import 'search_screen.dart';

class _DiyTabItem {
  final String key;
  final String label;

  const _DiyTabItem({required this.key, required this.label});
}

class _DiyStepBullet {
  final IconData icon;
  final String title;
  final String description;

  const _DiyStepBullet({
    required this.icon,
    required this.title,
    required this.description,
  });
}

class _DiySurfaceItem {
  final String title;
  final String description;

  const _DiySurfaceItem({required this.title, required this.description});
}

/// Mobile storefront page matching `banna-sprays/app/krayon-diy-sprays/page.tsx`,
/// `DiyRangeCarousel`, `DiyFeatures`, `DiySteps`, and `DiyUGC`.
class KrayonDiySpraysScreen extends StatefulWidget {
  final ApiClient? apiClient;

  const KrayonDiySpraysScreen({super.key, this.apiClient});

  @override
  State<KrayonDiySpraysScreen> createState() => _KrayonDiySpraysScreenState();
}

class _KrayonDiySpraysScreenState extends State<KrayonDiySpraysScreen> {
  static const Color _diyAccent = Color(0xFFFFB703);

  static const String _defaultUgcImage =
      'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/ranges/diy/b2ba2be0-6d3f-44c6-8ed0-81d61507de6d.jpg';
  static const String _defaultProductSlug =
      'krayon-heat-resistant-spray-paint-matte-black-400ml';
  static const String _defaultProductImage =
      'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/ef63750d-825f-418f-a073-cea10c40c123.png';

  static const List<_DiyTabItem> _tabs = [
    _DiyTabItem(key: 'diy', label: 'DIY'),
    _DiyTabItem(key: 'metallic', label: 'METALLIC'),
    _DiyTabItem(key: 'fluorescent', label: 'FLUORESCENT'),
    _DiyTabItem(key: 'heat-resistant', label: 'HEAT RESISTANT'),
  ];

  static const List<_DiyStepBullet> _step1Bullets = [
    _DiyStepBullet(
      icon: LucideIcons.sparkles,
      title: 'Instant refresh',
      description: 'Revive faded, worn or outdated surfaces.',
    ),
    _DiyStepBullet(
      icon: LucideIcons.palette,
      title: 'Create your way',
      description: 'Perfect for DIY, décor and creative projects.',
    ),
    _DiyStepBullet(
      icon: LucideIcons.home,
      title: 'Transform anything',
      description: 'From furniture to accents, give it a new finish.',
    ),
  ];

  static const List<_DiySurfaceItem> _step2Surfaces = [
    _DiySurfaceItem(
      title: 'Rubber',
      description: 'Great for tyres, mats and more.',
    ),
    _DiySurfaceItem(
      title: 'Glass',
      description: 'Refresh bottles, jars and décor.',
    ),
    _DiySurfaceItem(
      title: 'Clay',
      description: 'Perfect for pots and terracotta.',
    ),
    _DiySurfaceItem(
      title: 'Wood',
      description: 'Revamp furniture, frames and crafts.',
    ),
    _DiySurfaceItem(
      title: 'Metal',
      description: 'Refresh tools, rails and décor.',
    ),
    _DiySurfaceItem(
      title: 'Walls',
      description: 'Touch up or get creative.',
    ),
    _DiySurfaceItem(
      title: 'Plastic',
      description: 'Give old plastic a fresh finish.',
    ),
  ];

  final ScrollController _carouselController = ScrollController();

  bool _isLoading = true;
  String _activeTab = 'diy';
  List<Product> _allProducts = [];
  Map<String, List<Product>> _krayonData = {};

  @override
  void initState() {
    super.initState();
    _loadDiyData();
  }

  @override
  void dispose() {
    _carouselController.dispose();
    super.dispose();
  }

  List<Product> _parseProductList(dynamic rawList) {
    if (rawList is! List) return [];
    final out = <Product>[];
    for (final item in rawList) {
      if (item is Map) {
        final prod = Product.fromJson(Map<String, dynamic>.from(item));
        if (prod.hasValidImage && !prod.isPlaceholder) {
          out.add(prod);
        }
      }
    }
    return out;
  }

  Future<void> _loadDiyData() async {
    setState(() => _isLoading = true);
    final client = widget.apiClient ?? ApiClient();

    try {
      final results = await Future.wait([
        client
            .get(
              '${AppConstants.catalogProductsEndpoint}?category_slug=diy-sprays&limit=40',
            )
            .catchError((_) => null),
        client
            .get('${AppConstants.catalogBestsellersEndpoint}?need=krayon&per_tab=10')
            .catchError((_) => null),
      ]);

      final productsRes = results[0];
      final krayonRes = results[1];

      final allProducts = (productsRes is Map)
          ? _parseProductList(productsRes['data'])
          : <Product>[];

      final grouped = <String, List<Product>>{};
      if (krayonRes is Map && krayonRes['data'] is Map) {
        final rawMap = krayonRes['data'] as Map;
        rawMap.forEach((key, value) {
          final parsed = _parseProductList(value);
          if (parsed.isNotEmpty) {
            grouped[key.toString()] = parsed;
          }
        });
      }

      if (!mounted) return;
      setState(() {
        _allProducts = allProducts;
        _krayonData = grouped;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Product> get _displayProducts {
    final tabItems = _krayonData[_activeTab];
    if (tabItems != null && tabItems.isNotEmpty) {
      return tabItems;
    }

    if (_allProducts.isEmpty) return const [];
    if (_activeTab == 'diy') return _allProducts;

    return _allProducts.where((p) {
      final name = p.title.toLowerCase();
      final cat = (p.category ?? '').toLowerCase();
      if (_activeTab == 'metallic') {
        return cat.contains('metallic') ||
            name.contains('metallic') ||
            name.contains('gold') ||
            name.contains('chrome') ||
            name.contains('brass');
      }
      if (_activeTab == 'fluorescent') {
        return cat.contains('fluorescent') || name.contains('fluorescent');
      }
      if (_activeTab == 'heat-resistant') {
        return cat.contains('heat') || name.contains('heat');
      }
      return true;
    }).toList();
  }

  void _openViewAllForActiveTab() {
    switch (_activeTab) {
      case 'metallic':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MetallicRangeScreen()),
        );
        return;
      case 'fluorescent':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FluorescentSpraysScreen()),
        );
        return;
      case 'heat-resistant':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HeatResistantScreen()),
        );
        return;
      case 'diy':
      default:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AllDiySpraysScreen()),
        );
        return;
    }
  }

  List<CustomerReviewCardData> _mapDiyApiReviews(
    List<dynamic> raw,
    List<CustomerReviewCardData> fallback,
  ) {
    final mapped = <CustomerReviewCardData>[];
    for (int i = 0; i < raw.length; i++) {
      final item = raw[i];
      if (item is! Map) continue;
      final photos = item['photos'] is List ? (item['photos'] as List) : [];
      final firstPhoto =
          photos.isNotEmpty ? photos.first.toString() : _defaultUgcImage;
      mapped.add(
        CustomerReviewCardData(
          id: item['id']?.toString() ?? 'diy-$i',
          author: (item['author_name']?.toString() ?? 'diy.creator')
              .replaceFirst(RegExp(r'^@'), ''),
          image: firstPhoto.isNotEmpty ? firstPhoto : _defaultUgcImage,
          comment: (item['body']?.toString().isNotEmpty == true)
              ? item['body'].toString()
              : (item['title']?.toString() ?? ''),
          productName: item['product_name']?.toString().isNotEmpty == true
              ? item['product_name'].toString()
              : 'Krayon DIY Spray Paint',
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
    final products = _displayProducts;
    final hasAnyData = _allProducts.isNotEmpty || _krayonData.isNotEmpty;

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
        onRefresh: _loadDiyData,
        color: _diyAccent,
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
                  'assets/home/mobile/hero/Krayon_DIY_Hero_1125x1710.webp',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, __, ___) =>
                      Container(color: AppColors.surfaceElevated),
                ),
              ),

              // 2. DiyRangeCarousel: "Make more with every spray"
              if (_isLoading || hasAnyData) ...[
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
                          text: 'Make more ',
                          style: TextStyle(color: _diyAccent),
                        ),
                        TextSpan(text: 'with every spray'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Horizontal filter pills matching diy-range-carousel.tsx mobile styles
                SizedBox(
                  height: 32,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _tabs.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (_, idx) {
                      final tabItem = _tabs[idx];
                      final isSelected = _activeTab == tabItem.key;
                      return GestureDetector(
                        onTap: () {
                          setState(() => _activeTab = tabItem.key);
                          if (_carouselController.hasClients) {
                            _carouselController.animateTo(
                              0,
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOut,
                            );
                          }
                        },
                        child: Container(
                          height: 28,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.20),
                            ),
                          ),
                          child: Text(
                            tabItem.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isSelected
                                  ? Colors.black
                                  : const Color(0xFFD4D4D4),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                if (_isLoading)
                  const SizedBox(
                    height: 260,
                    child: Center(
                      child: CircularProgressIndicator(color: _diyAccent),
                    ),
                  )
                else
                  SizedBox(
                    height: 278,
                    child: ListView.separated(
                      controller: _carouselController,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: products.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, idx) {
                        if (idx == products.length) {
                          return ViewAllCardItem(
                            label: 'View All',
                            sublabel:
                                'All ${_activeTab.toUpperCase()} Sprays',
                            onTap: _openViewAllForActiveTab,
                          );
                        }
                        final prod = products[idx];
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

              // 3. DiyFeatures: "One spray, more possibilities"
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
                            TextSpan(text: 'One spray, '),
                            TextSpan(
                              text: 'more possibilities',
                              style: TextStyle(color: _diyAccent),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Versatile spray paints for home projects, touch-ups and creative DIY',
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
                      'assets/diy/cards/1.webp',
                      'assets/diy/cards/2.webp',
                      'assets/diy/cards/3.webp',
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

              // 4. DiySteps: "Refresh. Restore. Recreate."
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
                        TextSpan(text: 'Refresh. Restore. '),
                        TextSpan(
                          text: 'Recreate.',
                          style: TextStyle(color: _diyAccent),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Step 1: Refresh. Restore. Reimagine.
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: Image.asset(
                      'assets/diy/steps/1.webp',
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
                            children: const [
                              TextSpan(text: 'Refresh. Restore. '),
                              TextSpan(
                                text: 'Reimagine.',
                                style: TextStyle(color: _diyAccent),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Give old and everyday items a fresh new look with Krayon DIY Spray Paints',
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.5,
                            color: Color(0xFFA3A3A3),
                          ),
                        ),
                        const SizedBox(height: 20),
                        for (int i = 0; i < _step1Bullets.length; i++) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: _diyAccent.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: _diyAccent.withValues(alpha: 0.20),
                                  ),
                                ),
                                child: Icon(
                                  _step1Bullets[i].icon,
                                  size: 22,
                                  color: _diyAccent,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _step1Bullets[i].title,
                                      style: const TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.2,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      _step1Bullets[i].description,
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
                          if (i < _step1Bullets.length - 1)
                            const SizedBox(height: 18),
                        ],
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Step 2: One Spray. Many Surfaces.
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: Image.asset(
                      'assets/diy/steps/2.webp',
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
                            children: const [
                              TextSpan(text: 'One Spray. '),
                              TextSpan(
                                text: 'Many Surfaces.',
                                style: TextStyle(color: _diyAccent),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Versatile DIY spray paint for projects big and small',
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.5,
                            color: Color(0xFFA3A3A3),
                          ),
                        ),
                        const SizedBox(height: 20),
                        for (int i = 0; i < _step2Surfaces.length; i++) ...[
                          Text(
                            _step2Surfaces[i].title,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.2,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _step2Surfaces[i].description,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.45,
                              color: Color(0xFFA3A3A3),
                            ),
                          ),
                          if (i < _step2Surfaces.length - 1)
                            const SizedBox(height: 18),
                        ],
                      ],
                    ),
                  ),
                ],
              ),

              // 5. DiyUGC: "Real projects. Real results."
              const SizedBox(height: 44),
              CustomerReviewsCarousel(
                titlePrefix: 'Real projects. ',
                titleHighlight: 'Real results.',
                accentColor: _diyAccent,
                subtitle:
                    'Real DIY things brought to life with Krayon DIY Spray paints',
                initialReviews: const [],
                apiEndpoint:
                    '/web/reviews/?category_slug=krayon-diy-sprays&need_slug=diy',
                apiClient: widget.apiClient,
                mapApiResponse: _mapDiyApiReviews,
                onShopProduct: (item) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(
                        product: Product(
                          id: item.productSlug,
                          title: item.productName,
                          slug: item.productSlug,
                          price: 249,
                          primaryImage: item.productImage,
                          category: 'Krayon DIY Sprays',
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
        activeRoute: '/krayon-diy-sprays',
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

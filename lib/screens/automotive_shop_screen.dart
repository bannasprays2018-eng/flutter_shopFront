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
import '../widgets/pdp/pdp_before_after.dart';
import 'collection_catalog_screen.dart';
import 'fix_car_scratch_screen.dart';
import 'product_detail_screen.dart';
import 'search_screen.dart';

class _AutoFilterTab {
  final String name;
  final String slug;
  final List<String> keywords;

  const _AutoFilterTab({
    required this.name,
    required this.slug,
    required this.keywords,
  });
}

class _AutoBrandBubble {
  final String name;
  final String slug;
  final String imageAsset;
  final String keyword;

  const _AutoBrandBubble({
    required this.name,
    required this.slug,
    required this.imageAsset,
    required this.keyword,
  });
}

/// Mobile storefront page matching `banna-sprays/app/automotive/page.tsx`:
/// 1. AutoBrandsGrid ("Your car. Your colour.")
/// 2. AutoPrimers ("Find your car's finish")
/// 3. AutoFeatures ("Why choose Banna automotive")
/// 4. Video ("Watch automobile sprays in work")
/// 5. Before/After ("From scratched to like new")
/// 6. AutoUGC ("Real projects. Real results.") via `CustomerReviewsCarousel`
/// 7. Footer
class AutomotiveShopScreen extends StatefulWidget {
  final ApiClient? apiClient;

  const AutomotiveShopScreen({super.key, this.apiClient});

  @override
  State<AutomotiveShopScreen> createState() => _AutomotiveShopScreenState();
}

class _AutomotiveShopScreenState extends State<AutomotiveShopScreen> {
  static const List<_AutoBrandBubble> _brandBubbles = [
    _AutoBrandBubble(
      name: 'Pre Coat',
      slug: 'pre-coat',
      imageAsset: 'assets/automotive/logo/pre-coat.png',
      keyword: 'primer',
    ),
    _AutoBrandBubble(
      name: 'Lacquer',
      slug: 'lacquer',
      imageAsset: 'assets/automotive/logo/lacquer.png',
      keyword: 'lacquer',
    ),
    _AutoBrandBubble(
      name: 'Maruti Suzuki',
      slug: 'maruthi-suzuki',
      imageAsset: 'assets/automotive/logo/Suzuki-webp.webp',
      keyword: 'maruti',
    ),
    _AutoBrandBubble(
      name: 'Hyundai',
      slug: 'hyundai',
      imageAsset: 'assets/automotive/logo/Hyundai-Logo.png',
      keyword: 'hyundai',
    ),
    _AutoBrandBubble(
      name: 'Tata Motors',
      slug: 'tata',
      imageAsset: 'assets/automotive/logo/Tata-Logo.png',
      keyword: 'tata',
    ),
    _AutoBrandBubble(
      name: 'Mahindra',
      slug: 'mahindra',
      imageAsset: 'assets/automotive/logo/Mahindra-&-Mahindra-logo.png',
      keyword: 'mahindra',
    ),
    _AutoBrandBubble(
      name: 'Honda',
      slug: 'honda',
      imageAsset: 'assets/automotive/logo/Honda-Logo.png',
      keyword: 'honda',
    ),
    _AutoBrandBubble(
      name: 'Toyota',
      slug: 'toyota',
      imageAsset: 'assets/automotive/logo/Toyota-Logo.png',
      keyword: 'toyota',
    ),
    _AutoBrandBubble(
      name: 'Ford',
      slug: 'ford',
      imageAsset: 'assets/automotive/logo/ford.png',
      keyword: 'ford',
    ),
    _AutoBrandBubble(
      name: 'Chevrolet',
      slug: 'chevrolet-103',
      imageAsset: 'assets/automotive/logo/chevrolet.png',
      keyword: 'chevrolet',
    ),
  ];

  static const List<_AutoFilterTab> _filterTabs = [
    _AutoFilterTab(
      name: 'Pre Coat',
      slug: 'pre-coat',
      keywords: ['primer', 'base coat', 'pre-coat'],
    ),
    _AutoFilterTab(
      name: 'Lacquer',
      slug: 'lacquer',
      keywords: ['lacquer', 'clear coat', 'top coat'],
    ),
    _AutoFilterTab(
      name: 'Maruti Suzuki',
      slug: 'maruthi-suzuki',
      keywords: ['maruti', 'maruthi', 'suzuki'],
    ),
    _AutoFilterTab(name: 'Hyundai', slug: 'hyundai', keywords: ['hyundai']),
    _AutoFilterTab(name: 'Tata Motors', slug: 'tata', keywords: ['tata']),
    _AutoFilterTab(name: 'Mahindra', slug: 'mahindra', keywords: ['mahindra']),
    _AutoFilterTab(name: 'Honda', slug: 'honda', keywords: ['honda']),
    _AutoFilterTab(name: 'Toyota', slug: 'toyota', keywords: ['toyota']),
    _AutoFilterTab(name: 'Ford', slug: 'ford', keywords: ['ford']),
    _AutoFilterTab(
      name: 'Chevrolet',
      slug: 'chevrolet-103',
      keywords: ['chevrolet'],
    ),
  ];

  static final List<Product> _fallbackPreCoatProducts = [
    Product(
      id: '6138b2a7-f358-4b2f-8359-0dc9353ab2a2',
      slug: 'grey-primer-high-performance-base-coat-by-banna',
      title: 'Grey Primer - High-Performance Base Coat',
      price: 199,
      compareAt: 320,
      primaryImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/ec47ea38-c9c7-4a50-bc57-4c741e7ed017.png',
      category: 'Pre-Coat - Primer',
      finish: 'Matte Finish',
      accentHex: '#7A7A7A',
      rating: 4.8,
      reviewCount: 42,
    ),
    Product(
      id: '90ba43a3-d99e-4c3c-a150-6eff08d387c9',
      slug: 'white-primer-high-performance-base-coat-by-banna',
      title: 'White Primer - High-Performance Base Coat',
      price: 199,
      compareAt: 320,
      primaryImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/1e155acb-a92c-4dbd-909c-6d5a47db68f6.png',
      category: 'Pre-Coat - Primer',
      finish: 'Matte Finish',
      accentHex: '#F5F5F0',
      rating: 4.7,
      reviewCount: 38,
    ),
    Product(
      id: '9ae2a50e-74a9-440e-9370-aa0151fa0421',
      slug: 'black-primer-high-performance-base-coat-by-banna',
      title: 'Black Primer - High-Performance Base Coat',
      price: 199,
      compareAt: 320,
      primaryImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/5d4d5846-9cde-46b0-92e5-4496ac717d35.png',
      category: 'Pre-Coat - Primer',
      finish: 'Matte Finish',
      accentHex: '#15171A',
      rating: 4.9,
      reviewCount: 56,
    ),
  ];

  static final List<Product> _fallbackLacquerProducts = [
    Product(
      id: '9846170a-77b4-4f7a-9a83-819d067be7e1',
      slug: 'lacquer-premium-clear-coat-spray-by-banna',
      title: 'Lacquer - Premium Clear Coat Spray',
      price: 199,
      compareAt: 349,
      primaryImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/5027e0a7-4347-4086-a128-591cb3ac2dee.png',
      category: 'Top Coat - Lacquer',
      finish: 'High Gloss',
      accentHex: '#FFFFFF',
      rating: 4.9,
      reviewCount: 64,
    ),
  ];

  static const List<CustomerReviewCardData> _curatedAutoUgc = [
    CustomerReviewCardData(
      id: 'auto-1',
      author: 'rohanm',
      image: 'assets/automotive/testimonials/Auto-Review-1.webp',
      comment:
          'Transformed my alloy wheels in minutes! The spray delivered a flawless finish.',
      productName: 'Ebony Black Hyundai',
      productSlug: 'ebony-black-hyundai-automotive-spray-paint',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/6a57d1e2-e36a-42c4-8301-e733f567a5b0.jpg',
    ),
    CustomerReviewCardData(
      id: 'auto-2',
      author: 'rahul',
      image: 'assets/automotive/testimonials/Auto-Review-2.webp',
      comment:
          "Touching up my side mirror was incredibly easy with Banna's auto paint.",
      productName: 'Ebony Black Hyundai',
      productSlug: 'ebony-black-hyundai-automotive-spray-paint',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/6a57d1e2-e36a-42c4-8301-e733f567a5b0.jpg',
    ),
    CustomerReviewCardData(
      id: 'auto-4',
      author: 'arjunk',
      image: 'assets/automotive/testimonials/Auto-Review-4.webp',
      comment: 'Restored my scratched bumper right in my garage!',
      productName: 'New Wine Red Maruti',
      productSlug: 'new-wine-red-maruti-spray-paint',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/592aaf10-338d-45b0-86a2-cfd0173d173c.jpg',
    ),
    CustomerReviewCardData(
      id: 'auto-6',
      author: 'siddharthv',
      image: 'assets/automotive/testimonials/Auto-Review-6.webp',
      comment:
          'Gave my old fender a new life! The vibrant yellow spray went on evenly with a brilliant finish.',
      productName: 'Sunshine Yellow Tata',
      productSlug: 'sunshine-yellow-tata-automotive-spray-paint',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/2b2fb0b7-2d3c-432a-b189-59e1ed894694.jpg',
    ),
    CustomerReviewCardData(
      id: 'auto-7',
      author: 'viveks',
      image: 'assets/automotive/testimonials/Auto-Review-7.webp',
      comment:
          'Completely transformed the hood of my car with this pristine blue!',
      productName: 'Pristine Blue Hyundai',
      productSlug: 'pristine-blue-hyundai-automotive-spray-paint',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/bd242b64-84d4-40c2-a533-a83a4f1d9d27.jpg',
    ),
    CustomerReviewCardData(
      id: 'auto-3',
      author: 'aditya',
      image: 'assets/automotive/testimonials/Auto-Review-3.webp',
      comment:
          "I used Banna's automotive paint on my old zen, and the car shines differently in the sun now.",
      productName: 'Papaya Orange Tata',
      productSlug: 'papaya-orange-tata-automotive-spray-paint',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/4cad480a-f0df-43ad-9f2a-b247e6483cb6.jpg',
    ),
    CustomerReviewCardData(
      id: 'auto-5',
      author: 'vikashs',
      image: 'assets/automotive/testimonials/Auto-Review-5.webp',
      comment:
          "The colour match was perfect! Banna nailed my car's factory shade. Smooth finish and awesome coverage.",
      productName: 'Taffeta White Honda',
      productSlug: 'taffeta-white-honda-automotive-sray-paint',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/944accaa-aeca-4d5f-b8a1-e62afd1c0af7.jpg',
    ),
  ];

  final ScrollController _productsScrollController = ScrollController();

  String _selectedSlug = 'pre-coat';
  bool _isLoadingCatalog = true;
  List<Product> _preCoatProducts = [];
  List<Product> _lacquerProducts = [];
  List<Product> _catalogProducts = [];

  @override
  void initState() {
    super.initState();
    _loadAutomotiveCatalog();
  }

  @override
  void dispose() {
    _productsScrollController.dispose();
    super.dispose();
  }

  List<Product> _parseProducts(dynamic res) {
    if (res is Map && res['data'] is List) {
      return (res['data'] as List)
          .whereType<Map>()
          .map((m) => Product.fromJson(Map<String, dynamic>.from(m)))
          .where((p) => p.hasValidImage && !p.isPlaceholder)
          .toList();
    }
    return [];
  }

  Future<void> _loadAutomotiveCatalog() async {
    setState(() => _isLoadingCatalog = true);
    final client = widget.apiClient ?? ApiClient();
    try {
      final results = await Future.wait([
        client
            .get('${AppConstants.catalogProductsEndpoint}?category_slug=pre-coat&limit=60')
            .catchError((_) => null),
        client
            .get('${AppConstants.catalogProductsEndpoint}?category_slug=lacquer&limit=60')
            .catchError((_) => null),
        client
            .get('${AppConstants.catalogProductsEndpoint}?category_slug=automotive-sprays&limit=100')
            .catchError((_) => null),
      ]);

      if (!mounted) return;
      setState(() {
        _preCoatProducts = _parseProducts(results[0]);
        _lacquerProducts = _parseProducts(results[1]);
        _catalogProducts = _parseProducts(results[2]);
        _isLoadingCatalog = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoadingCatalog = false);
    }
  }

  List<Product> get _displayProducts {
    if (_selectedSlug == 'pre-coat') {
      return _preCoatProducts.isNotEmpty
          ? _preCoatProducts
          : _fallbackPreCoatProducts;
    }
    if (_selectedSlug == 'lacquer') {
      return _lacquerProducts.isNotEmpty
          ? _lacquerProducts
          : _fallbackLacquerProducts;
    }

    final tab = _filterTabs.where((t) => t.slug == _selectedSlug).firstOrNull;
    if (tab == null) {
      return _preCoatProducts.isNotEmpty
          ? _preCoatProducts
          : _fallbackPreCoatProducts;
    }

    final matched = _catalogProducts.where((p) {
      if (p.matchesCategory(tab.slug, tab.name)) return true;
      final name = p.title.toLowerCase();
      final slug = p.slug.toLowerCase();
      final cat = (p.category ?? '').toLowerCase();
      return tab.keywords
          .any((kw) => name.contains(kw) || slug.contains(kw) || cat.contains(kw));
    }).toList();

    if (matched.isNotEmpty) return matched;
    return [
      ...(_preCoatProducts.isNotEmpty
          ? _preCoatProducts
          : _fallbackPreCoatProducts),
      ...(_lacquerProducts.isNotEmpty
          ? _lacquerProducts
          : _fallbackLacquerProducts),
    ];
  }

  void _navigateForSlug(String slug, String title, String keyword) {
    if (slug == 'pre-coat' || slug == 'lacquer') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const FixCarScratchScreen()),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CollectionCatalogScreen(
          title: title,
          subtitle: 'Colour-matched automotive paints & care for $title',
          categorySlug: slug,
          fallbackKeyword: keyword,
        ),
      ),
    );
  }

  List<CustomerReviewCardData> _mapAutoUgcApiReviews(
    List<dynamic> raw,
    List<CustomerReviewCardData> fallback,
  ) {
    final mapped = <CustomerReviewCardData>[];
    for (int i = 0; i < raw.length; i++) {
      final item = raw[i];
      if (item is! Map) continue;
      final rawPhotos = item['photos'] is List ? (item['photos'] as List) : [];
      final firstPhoto =
          rawPhotos.isNotEmpty ? rawPhotos.first.toString().toLowerCase() : '';
      var curated = fallback[i % fallback.length];
      for (final c in fallback) {
        final numMatch = RegExp(r'Auto-Review-(\d+)', caseSensitive: false)
            .firstMatch(c.image);
        if (numMatch != null &&
            firstPhoto.contains('auto-review-${numMatch.group(1)}')) {
          curated = c;
          break;
        }
      }
      final rawProdName = item['product_name']?.toString() ?? '';
      final cleanProdName = rawProdName.isNotEmpty
          ? rawProdName
              .replaceAll(' - ', ' ')
              .replaceAll(' Automotive Spray Paint', '')
              .replaceAll(' Spray Paint', '')
          : curated.productName;

      mapped.add(
        CustomerReviewCardData(
          id: item['id']?.toString() ?? curated.id,
          author: (item['author_name']?.toString() ?? curated.author)
              .toLowerCase()
              .replaceAll(RegExp(r'\s+'), '')
              .replaceFirst(RegExp(r'^@'), ''),
          image: curated.image,
          comment: (item['body']?.toString().isNotEmpty == true)
              ? item['body'].toString()
              : (item['title']?.toString().isNotEmpty == true
                  ? item['title'].toString()
                  : curated.comment),
          productName: cleanProdName,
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

  void _openVideoPreviewModal() {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF0E0E11),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Watch automobile sprays in work',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(LucideIcons.x, color: Colors.white, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/fixacar/steps/Step3.webp',
                        fit: BoxFit.cover,
                      ),
                      Container(
                        color: Colors.black.withValues(alpha: 0.45),
                        child: const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.playCircle,
                                size: 48,
                                color: AppColors.primary,
                              ),
                              SizedBox(height: 8),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  'Fix a Car Scratch — Step by Step\nDirect-to-metal primer, OEM colour match & Clear Lacquer',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = _displayProducts;
    final activeTab =
        _filterTabs.where((t) => t.slug == _selectedSlug).firstOrNull ??
            _filterTabs.first;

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
        onRefresh: _loadAutomotiveCatalog,
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. AutoBrandsGrid: "Your car. Your colour."
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: Column(
                    children: [
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: GoogleFonts.bricolageGrotesque(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            height: 1.05,
                            letterSpacing: -0.8,
                            color: Colors.white,
                          ),
                          children: const [
                            TextSpan(
                              text: 'Your car. ',
                              style: TextStyle(color: AppColors.primary),
                            ),
                            TextSpan(text: 'Your colour.'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Colour-matched paints by car manufacturer',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFA3A3A3),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _brandBubbles.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (_, idx) {
                    final b = _brandBubbles[idx];
                    return GestureDetector(
                      onTap: () => _navigateForSlug(b.slug, b.name, b.keyword),
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.04),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.12),
                                width: 2,
                              ),
                            ),
                            child: Image.asset(
                              b.imageAsset,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(
                                LucideIcons.car,
                                color: Colors.white54,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: 88,
                            child: Text(
                              b.name.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                                color: Color(0xFFA3A3A3),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // 2. AutoPrimers: "Find your car's finish"
              const SizedBox(height: 22),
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
                      TextSpan(text: 'Find your car’s '),
                      TextSpan(
                        text: 'finish',
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Compact white active mobile filter pills matching auto-primers.tsx
              SizedBox(
                height: 30,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filterTabs.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, idx) {
                    final tab = _filterTabs[idx];
                    final isSelected = _selectedSlug == tab.slug;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedSlug = tab.slug);
                        if (_productsScrollController.hasClients) {
                          _productsScrollController.animateTo(
                            0,
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.20),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            tab.name,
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
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              if (_isLoadingCatalog && products.isEmpty)
                const SizedBox(
                  height: 260,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else
                SizedBox(
                  height: 278,
                  child: ListView.separated(
                    controller: _productsScrollController,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: products.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, idx) {
                      if (idx == products.length) {
                        return ViewAllCardItem(
                          label: 'View All',
                          sublabel: 'All Finishes',
                          onTap: () => _navigateForSlug(
                            activeTab.slug,
                            activeTab.name,
                            activeTab.keywords.first,
                          ),
                        );
                      }
                      final prod = products[idx];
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

              // 3. AutoFeatures: "Why choose Banna automotive"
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
                          TextSpan(text: 'Why choose Banna '),
                          TextSpan(
                            text: 'automotive',
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Automotive spray paints made for India's diverse climate and driving conditions",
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
                      'assets/fixacar/toWEBP/img1.webp',
                      'assets/fixacar/toWEBP/img2.webp',
                      'assets/fixacar/toWEBP/img3.webp',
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

              // 4. Video Section: "Watch automobile sprays in work"
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: GoogleFonts.bricolageGrotesque(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          height: 1.08,
                          letterSpacing: -0.8,
                          color: Colors.white,
                        ),
                        children: const [
                          TextSpan(text: 'Watch '),
                          TextSpan(
                            text: 'automobile sprays',
                            style: TextStyle(color: AppColors.primary),
                          ),
                          TextSpan(text: ' in work'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: _openVideoPreviewModal,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.75),
                              blurRadius: 24,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                'https://img.youtube.com/vi/rB25MWE4xts/hqdefault.jpg',
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Image.asset(
                                  'assets/fixacar/steps/Step3.webp',
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withValues(alpha: 0.15),
                                      Colors.black.withValues(alpha: 0.80),
                                    ],
                                  ),
                                ),
                              ),
                              Center(
                                child: Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.95),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.4),
                                        blurRadius: 16,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    LucideIcons.play,
                                    color: Colors.black,
                                    size: 24,
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 12,
                                top: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Text(
                                    'PREVIEW · VIDEO',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const Positioned(
                                left: 16,
                                right: 16,
                                bottom: 14,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'WATCH HOW',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.2,
                                        color: Color(0xFFF5F5F5),
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Fix a Car Scratch — step by step',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 5. Before / After Slider: "From scratched to like new"
              const SizedBox(height: 40),
              const AutomotiveBeforeAfterSection(),

              // 6. AutoUGC: "Real projects. Real results."
              const SizedBox(height: 44),
              CustomerReviewsCarousel(
                titlePrefix: 'Real projects. ',
                titleHighlight: 'Real results.',
                subtitle:
                    'See how car & bike owners use Banna Automotive Spray Paints to restore, refresh and personalize their rides',
                initialReviews: _curatedAutoUgc,
                apiEndpoint:
                    '/web/reviews/?category_slug=automotive-sprays&need_slug=fix-a-car-scratch',
                apiClient: widget.apiClient,
                mapApiResponse: _mapAutoUgcApiReviews,
                onShopProduct: (item) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(
                        product: Product(
                          id: item.productSlug,
                          title: item.productName,
                          slug: item.productSlug,
                          price: 399,
                          primaryImage: item.productImage,
                          category: 'Automotive Sprays',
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
        activeRoute: '/automotive',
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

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
import 'product_detail_screen.dart';
import 'search_screen.dart';

class _AutoBrandTab {
  final String name;
  final String slug;
  final List<String> keywords;

  const _AutoBrandTab({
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

/// Mobile storefront page matching `banna-sprays/app/need/[slug]/page.tsx`
/// (`slug === "fix-a-car-scratch"`) and `IntentLanding` sections.
class FixCarScratchScreen extends StatefulWidget {
  final ApiClient? apiClient;

  const FixCarScratchScreen({super.key, this.apiClient});

  @override
  State<FixCarScratchScreen> createState() => _FixCarScratchScreenState();
}

class _FixCarScratchScreenState extends State<FixCarScratchScreen> {
  static const List<_AutoBrandTab> _autoBrands = [
    _AutoBrandTab(
      name: 'All Brands',
      slug: '',
      keywords: [
        'maruti',
        'maruthi',
        'hyundai',
        'tata',
        'mahindra',
        'honda',
        'toyota',
        'ford',
        'chevrolet',
        'kia',
        'volkswagen',
        'skoda',
        'mg',
        'renault',
        'nissan',
        'auto',
      ],
    ),
    _AutoBrandTab(
      name: 'Maruti Suzuki',
      slug: 'maruti-suzuki',
      keywords: ['maruti', 'maruthi', 'suzuki'],
    ),
    _AutoBrandTab(name: 'Hyundai', slug: 'hyundai', keywords: ['hyundai']),
    _AutoBrandTab(name: 'Tata Motors', slug: 'tata', keywords: ['tata']),
    _AutoBrandTab(name: 'Mahindra', slug: 'mahindra', keywords: ['mahindra']),
    _AutoBrandTab(name: 'Kia', slug: 'kia', keywords: ['kia']),
    _AutoBrandTab(name: 'Honda', slug: 'honda', keywords: ['honda']),
    _AutoBrandTab(name: 'Toyota', slug: 'toyota', keywords: ['toyota']),
    _AutoBrandTab(
      name: 'Volkswagen',
      slug: 'volkswagen',
      keywords: ['volkswagen', 'vw'],
    ),
    _AutoBrandTab(name: 'Škoda', slug: 'skoda', keywords: ['skoda', 'škoda']),
    _AutoBrandTab(name: 'MG', slug: 'mg', keywords: ['mg', 'morris']),
    _AutoBrandTab(name: 'Renault', slug: 'renault', keywords: ['renault']),
    _AutoBrandTab(name: 'Nissan', slug: 'nissan', keywords: ['nissan']),
    _AutoBrandTab(name: 'Ford', slug: 'ford', keywords: ['ford']),
    _AutoBrandTab(name: 'Fiat', slug: 'fiat', keywords: ['fiat']),
  ];

  static const List<CustomerReviewCardData> _curatedReviews = [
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

  static const List<Map<String, String>> _faqs = [
    {
      'q': 'What is Banna Automobile Spray Paint used for?',
      'a': 'Banna Automobile Spray Paint is formulated to touch up scratch damage, paint small panels, and restore color on car body parts, alloy wheels, and plastic trim panels.',
    },
    {
      'q': 'Is Banna Spray Paint suitable for all types of vehicles?',
      'a': 'Yes. It is fully compatible with cars, bikes, scooters, and commercial vehicles. It provides a professional acrylic-based paint layer matching automotive standards.',
    },
    {
      'q': 'How do I find the right colour match for my car?',
      'a': "You can check your car manufacturer's paint color code (often found on the VIN plate in the engine bay or door jamb) and search our OEM-model index, or upload a photo to our AI Color Match tool.",
    },
    {
      'q': 'Do I need to use a primer before applying the spray paint?',
      'a': 'Yes, especially if the scratch has gone down to the bare metal or plastic. Applying primer first fills micro-scratches, prevents rust, and ensures maximum paint adhesion.',
    },
    {
      'q': 'How many coats should I apply and how long does it take to dry?',
      'a': 'We recommend 2-3 thin, even coats, waiting 5-10 minutes between coats. It dries to touch in 15-20 minutes and fully cures in 24 hours.',
    },
    {
      'q': 'Does it come with a clear coat? Is it necessary?',
      'a': 'Clear coat lacquer should be applied as the final step. It is necessary to seal the base color, add glossy depth, and protect the paint from UV rays, fuel spills, and weather elements.',
    },
  ];

  bool _isLoadingProducts = true;
  String _selectedBrandSlug = '';
  List<Product> _allAutoProducts = [];
  int _openFaqIdx = -1;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoadingProducts = true);
    final client = widget.apiClient ?? ApiClient();

    try {
      final prodRes = await client
          .get('${AppConstants.catalogProductsEndpoint}?category_slug=automotive-sprays&limit=100')
          .catchError((_) => null);

      final parsed = <Product>[];
      if (prodRes is Map && prodRes['data'] is List) {
        for (final item in prodRes['data'] as List) {
          if (item is Map) {
            final prod = Product.fromJson(Map<String, dynamic>.from(item));
            if (prod.hasValidImage && !prod.isPlaceholder) {
              final name = prod.title.toLowerCase();
              final cat = (prod.category ?? '').toLowerCase();
              if (!cat.contains('graffiti') &&
                  !cat.contains('wood') &&
                  !name.contains('art series') &&
                  !cat.contains('merch')) {
                parsed.add(prod);
              }
            }
          }
        }
      }

      if (mounted) {
        setState(() {
          _allAutoProducts = parsed;
          _isLoadingProducts = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingProducts = false);
    }
  }

  List<CustomerReviewCardData> _mapAutoApiReviews(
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
      var matched = fallback[i % fallback.length];
      for (final c in fallback) {
        final numMatch = RegExp(r'Auto-Review-(\d+)', caseSensitive: false)
            .firstMatch(c.image);
        if (numMatch != null &&
            firstPhoto.contains('auto-review-${numMatch.group(1)}')) {
          matched = c;
          break;
        }
      }
      mapped.add(
        CustomerReviewCardData(
          id: item['id']?.toString() ?? matched.id,
          author: (item['author_name']?.toString() ?? matched.author)
              .replaceFirst(RegExp(r'^@'), ''),
          image: matched.image,
          comment: (item['body']?.toString().isNotEmpty == true)
              ? item['body'].toString()
              : matched.comment,
          productName: matched.productName,
          productSlug: matched.productSlug,
          productImage: matched.productImage,
        ),
      );
    }
    return mapped;
  }

  List<Product> get _filteredBrandProducts {
    final brand = _autoBrands.where((b) => b.slug == _selectedBrandSlug).firstOrNull ??
        _autoBrands.first;
    if (brand.slug.isEmpty) {
      return _allAutoProducts.take(8).toList();
    }
    return _allAutoProducts
        .where((p) {
          final name = p.title.toLowerCase();
          final slug = p.slug.toLowerCase();
          final cat = (p.category ?? '').toLowerCase();
          return brand.keywords
              .any((kw) => name.contains(kw) || slug.contains(kw) || cat.contains(kw));
        })
        .take(8)
        .toList();
  }

  void _openBrandCatalog(String title, String slug, String keyword) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CollectionCatalogScreen(
          title: title,
          subtitle: 'Colour-matched paints & care by $title',
          categorySlug: slug.isEmpty ? 'automotive-sprays' : slug,
          fallbackKeyword: keyword,
        ),
      ),
    );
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
                                  'Fix a Car Scratch — Step by Step\n1. Match OEM shade · 2. Prime scratch · 3. Spray & seal with Clear Lacquer',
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
    final brandItems = _filteredBrandProducts;
    final activeBrand =
        _autoBrands.where((b) => b.slug == _selectedBrandSlug).firstOrNull ??
            _autoBrands.first;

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
        onRefresh: _loadData,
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
                  'assets/home/mobile/banners/Banna_Automotive_Built_for_Speed_1125x1710.webp',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, __, ___) =>
                      Container(color: AppColors.surfaceElevated),
                ),
              ),

              // 2. AutoBestSellers: "Spray. Drive. Shine. Loved by car enthusiasts."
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
                      TextSpan(text: 'Spray. Drive. Shine.\n'),
                      TextSpan(
                        text: 'Loved by car enthusiasts.',
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Mobile Brand Filter Tabs (matching auto-brand-tabs-mobile.tsx)
              SizedBox(
                height: 30,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _autoBrands.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, idx) {
                    final b = _autoBrands[idx];
                    final isSelected = _selectedBrandSlug == b.slug;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedBrandSlug = b.slug),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color:
                              isSelected ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : const Color(0xFF262626),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            b.name,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFFA3A3A3),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Mobile Product Horizontal Scroller + View All Card
              if (_isLoadingProducts)
                const SizedBox(
                  height: 260,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (brandItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.02),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.10),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'No products currently available for ${activeBrand.name}.',
                        style: const TextStyle(
                          fontSize: 13,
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
                    itemCount: brandItems.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, idx) {
                      if (idx == brandItems.length) {
                        return ViewAllCardItem(
                          sublabel: _selectedBrandSlug.isNotEmpty
                              ? '${activeBrand.name} Colors'
                              : 'All Car Paints',
                          onTap: () => _openBrandCatalog(
                            activeBrand.slug.isEmpty
                                ? 'All Car Paints'
                                : activeBrand.name,
                            activeBrand.slug,
                            activeBrand.keywords.isNotEmpty
                                ? activeBrand.keywords.first
                                : 'auto',
                          ),
                        );
                      }
                      final prod = brandItems[idx];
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

              // 3. Steps Section: "How to get the perfect finish"
              const SizedBox(height: 36),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: RichText(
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
                        TextSpan(text: 'How to get the '),
                        TextSpan(
                          text: 'perfect finish',
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              const _FixCarStepCard(
                imageAsset: 'assets/fixacar/steps/Step1.webp',
                prefix: 'Find Your ',
                highlight: 'Exact Shade',
                body:
                    'Match your vehicle’s factory colour by OEM and model, or use AI Color Match for a seamless finish.',
              ),
              const SizedBox(height: 24),
              const _FixCarStepCard(
                imageAsset: 'assets/fixacar/steps/Step2.webp',
                prefix: 'Prepare the ',
                highlight: 'Surface',
                body:
                    'Clean, lightly sand, and prime the scratch for a smooth, flawless base.',
              ),
              const SizedBox(height: 24),
              const _FixCarStepCard(
                imageAsset: 'assets/fixacar/steps/Step3.webp',
                prefix: 'Spray ',
                highlight: '& Seal',
                body:
                    'Build the colour in thin coats, then seal with clear lacquer for a smooth, durable automotive finish.',
              ),

              // 4. Automotive Before / After Slider: "From scratched to like new"
              const SizedBox(height: 36),
              const AutomotiveBeforeAfterSection(),

              // 5. Dynamic Video Section: "Watch automobile sprays in work"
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
                                'https://img.youtube.com/vi/dxafPBfIDxQ/hqdefault.jpg',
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

              // 6. AutoReviews: "Hear it from the people who use it"
              const SizedBox(height: 44),
              CustomerReviewsCarousel(
                titlePrefix: 'Hear it from the ',
                titleHighlight: 'people who use it',
                subtitle:
                    'Real experiences from drivers, DIYers & car enthusiasts who trust Banna for their automotive touch-ups and repairs',
                initialReviews: _curatedReviews,
                apiEndpoint:
                    '/web/reviews/?category_slug=automotive-sprays&need_slug=fix-a-car-scratch',
                apiClient: widget.apiClient,
                mapApiResponse: _mapAutoApiReviews,
                onShopProduct: (r) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(
                        product: Product(
                          id: r.productSlug,
                          title: r.productName,
                          slug: r.productSlug,
                          price: 399,
                          primaryImage: r.productImage,
                          category: 'Automotive Sprays',
                        ),
                      ),
                    ),
                  );
                },
              ),

              // 7. AutoBrandsGrid: "Your car. Your colour."
              const SizedBox(height: 44),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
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
                        fontSize: 13,
                        color: Color(0xFFA3A3A3),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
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
                      onTap: () => _openBrandCatalog(b.name, b.slug, b.keyword),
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

              // 8. AutoFaqs: "Questions? We've got answers"
              const SizedBox(height: 44),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: GoogleFonts.bricolageGrotesque(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          height: 1.08,
                          letterSpacing: -0.8,
                          color: Colors.white,
                        ),
                        children: const [
                          TextSpan(text: 'Questions?\n'),
                          TextSpan(
                            text: 'We’ve got answers',
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Everything you need to know about choosing, applying & getting the best finish with Banna Automobile Spray Paints',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: Color(0xFFA3A3A3),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Image.asset(
                          'assets/fixacar/001.webp',
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (_, __, ___) =>
                              Container(color: AppColors.surfaceElevated),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (int i = 0; i < _faqs.length; i++)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF020202),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.06),
                          ),
                        ),
                        child: InkWell(
                          onTap: () => setState(
                            () => _openFaqIdx = _openFaqIdx == i ? -1 : i,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(18),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _faqs[i]['q']!.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          height: 1.35,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    AnimatedRotation(
                                      turns: _openFaqIdx == i ? 0.125 : 0.0,
                                      duration: const Duration(milliseconds: 220),
                                      child: const Text(
                                        '+',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w300,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_openFaqIdx == i)
                                Container(
                                  width: double.infinity,
                                  padding:
                                      const EdgeInsets.fromLTRB(18, 12, 18, 18),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                        color: Colors.white
                                            .withValues(alpha: 0.06),
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    _faqs[i]['a']!,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      height: 1.5,
                                      color: Color(0xFFA3A3A3),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.primary,
                              child: Icon(
                                LucideIcons.headphones,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Still have questions?',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  "We're here to help.",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFA3A3A3),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Contact support at info@bannasprays.com',
                                ),
                                backgroundColor: AppColors.surfaceElevated,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                          icon: const Icon(LucideIcons.mail, size: 14),
                          label: const Text(
                            'CONTACT SUPPORT',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 9. AutoFeatures: "Why choose Banna automotive" (2:3 poster cards)
              const SizedBox(height: 44),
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
                      "Automotive spray paints made for India's diverse climate & driving conditions",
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

              const SizedBox(height: 36),
              const ShopfrontFooter(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ShopfrontBottomNav(
        currentIndex: 1,
        activeRoute: '/need/fix-a-car-scratch',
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

class _FixCarStepCard extends StatelessWidget {
  final String imageAsset;
  final String prefix;
  final String highlight;
  final String body;

  const _FixCarStepCard({
    required this.imageAsset,
    required this.prefix,
    required this.highlight,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Full-bleed square image matching website mobile order-1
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
        const SizedBox(height: 14),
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
                    TextSpan(text: prefix),
                    TextSpan(
                      text: highlight,
                      style: const TextStyle(color: AppColors.primary),
                    ),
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
            ],
          ),
        ),
      ],
    );
  }
}

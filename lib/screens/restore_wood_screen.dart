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

class _WoodFinishTab {
  final String id;
  final String label;

  const _WoodFinishTab({required this.id, required this.label});
}

class _WoodTransformOption {
  final String key;
  final String label;
  final String imageAsset;

  const _WoodTransformOption({
    required this.key,
    required this.label,
    required this.imageAsset,
  });
}

/// Mobile storefront page matching `banna-sprays/app/need/[slug]/page.tsx`
/// (`slug === "restore-wood"`) and `IntentLanding` / `WoodUGC`.
class RestoreWoodScreen extends StatefulWidget {
  final ApiClient? apiClient;

  const RestoreWoodScreen({super.key, this.apiClient});

  @override
  State<RestoreWoodScreen> createState() => _RestoreWoodScreenState();
}

class _RestoreWoodScreenState extends State<RestoreWoodScreen> {
  static const Color _woodAccent = Color(0xFFE09F3E);

  static const List<_WoodFinishTab> _woodFinishTabs = [
    _WoodFinishTab(id: 'all', label: 'All Finishes'),
    _WoodFinishTab(id: 'sanding-sealer', label: 'Sanding Sealer'),
    _WoodFinishTab(id: 'oak-wood', label: 'Oak Wood'),
    _WoodFinishTab(id: 'red-brown', label: 'Red Brown'),
    _WoodFinishTab(id: 'walnut-wood', label: 'Walnut Wood'),
    _WoodFinishTab(id: 'rose-wood', label: 'Rose Wood'),
    _WoodFinishTab(id: 'teak-wood', label: 'Teak Wood'),
  ];

  static const List<_WoodTransformOption> _transformFinishes = [
    _WoodTransformOption(
      key: 'red-brown',
      label: 'RED BROWN FINISH',
      imageAsset: 'assets/woods/beforeAfter/RedBrown.webp',
    ),
    _WoodTransformOption(
      key: 'walnut',
      label: 'WALNUT WOOD POLISH',
      imageAsset: 'assets/woods/beforeAfter/Walnut.webp',
    ),
    _WoodTransformOption(
      key: 'oak',
      label: 'OAK WOOD',
      imageAsset: 'assets/woods/beforeAfter/Oak.webp',
    ),
    _WoodTransformOption(
      key: 'teak',
      label: 'TEAK WOOD',
      imageAsset: 'assets/woods/beforeAfter/TeakWood.webp',
    ),
    _WoodTransformOption(
      key: 'rose-wood',
      label: 'ROSE WOOD',
      imageAsset: 'assets/woods/beforeAfter/RoseWood.webp',
    ),
  ];

  static const List<CustomerReviewCardData> _curatedWoodReviews = [
    CustomerReviewCardData(
      id: 'wood-1',
      author: 'aravind_home',
      image: 'assets/woods/testimonials/wood-testim-1.webp',
      comment:
          'Brought our 15-year-old teak dining table back to life in just two coats!',
      productName: 'Walnut Wood Polish Spray',
      productSlug: 'walnut-wood-polish-convenient-spray-can-440ml',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/048039da-342a-4175-affa-a9dfe4a6b426.png',
    ),
    CustomerReviewCardData(
      id: 'wood-2',
      author: 'meera_interiors',
      image: 'assets/woods/testimonials/wood-testim-2.webp',
      comment:
          'Zero brush marks and super rich grain depth on our wardrobe doors.',
      productName: 'Teak Wood Polish Spray',
      productSlug: 'teak-wood-polish-convenient-spray-can-440ml',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/048039da-342a-4175-affa-a9dfe4a6b426.png',
    ),
    CustomerReviewCardData(
      id: 'wood-3',
      author: 'kiran_studio',
      image: 'assets/woods/testimonials/wood-testim-3.webp',
      comment:
          'So convenient compared to traditional spirit polish — dried evenly fast.',
      productName: 'Rose Wood Polish Spray',
      productSlug: 'rose-wood-polish-convenient-spray-can-440ml',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/048039da-342a-4175-affa-a9dfe4a6b426.png',
    ),
    CustomerReviewCardData(
      id: 'wood-4',
      author: 'rohit_diy',
      image: 'assets/woods/testimonials/wood-testim-4.webp',
      comment:
          'Used Sanding Sealer + Red Brown on vintage chairs and they look showroom fresh.',
      productName: 'Red Brown Wood Polish',
      productSlug: 'red-brown-wood-polish-convenient-spray-can-440ml',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/048039da-342a-4175-affa-a9dfe4a6b426.png',
    ),
    CustomerReviewCardData(
      id: 'wood-5',
      author: 'neha_craft',
      image: 'assets/woods/testimonials/wood-testim-5.webp',
      comment:
          'Oak Wood finish matched our Nordic shelving effortlessly. Love the satin glow!',
      productName: 'Oak Wood Polish Spray',
      productSlug: 'oak-wood-polish-convenient-spray-can-440ml',
      productImage:
          'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/048039da-342a-4175-affa-a9dfe4a6b426.png',
    ),
  ];

  final ScrollController _productScrollController = ScrollController();

  bool _isLoadingProducts = true;
  String _selectedWoodTab = 'all';
  String _activeTransformKey = 'red-brown';
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _loadWoodProducts();
  }

  @override
  void dispose() {
    _productScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadWoodProducts() async {
    setState(() => _isLoadingProducts = true);
    try {
      final client = widget.apiClient ?? ApiClient();
      final res = await client
          .get('${AppConstants.catalogProductsEndpoint}?category_slug=wood-polish-sprays&limit=100')
          .catchError((_) => null);

      final parsed = <Product>[];
      if (res is Map && res['data'] is List) {
        for (final item in res['data'] as List) {
          if (item is Map) {
            final prod = Product.fromJson(Map<String, dynamic>.from(item));
            if (prod.hasValidImage && !prod.isPlaceholder) {
              parsed.add(prod);
            }
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _products = parsed;
        _isLoadingProducts = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoadingProducts = false);
    }
  }

  bool _filterWoodProductByTab(Product p, String tabId) {
    if (tabId == 'all') return true;
    final title = p.title.toLowerCase();
    final slug = p.slug.toLowerCase();

    switch (tabId) {
      case 'sanding-sealer':
        return title.contains('sealer') ||
            title.contains('sanding') ||
            slug.contains('sealer') ||
            slug.contains('sanding');
      case 'oak-wood':
        return title.contains('oak') || slug.contains('oak');
      case 'red-brown':
        return title.contains('red brown') ||
            title.contains('red-brown') ||
            slug.contains('red-brown') ||
            slug.contains('red_brown');
      case 'walnut-wood':
        return title.contains('walnut') || slug.contains('walnut');
      case 'rose-wood':
        return title.contains('rose') || slug.contains('rose');
      case 'teak-wood':
        return title.contains('teak') || slug.contains('teak');
      default:
        return true;
    }
  }

  int _getWoodTabWeight(Product p) {
    final title = p.title.toLowerCase();
    final slug = p.slug.toLowerCase();
    if (title.contains('sealer') ||
        title.contains('sanding') ||
        slug.contains('sealer') ||
        slug.contains('sanding')) {
      return 1;
    }
    if (title.contains('oak') || slug.contains('oak')) return 2;
    if (title.contains('red brown') ||
        title.contains('red-brown') ||
        slug.contains('red-brown') ||
        slug.contains('red_brown')) {
      return 3;
    }
    if (title.contains('walnut') || slug.contains('walnut')) return 4;
    if (title.contains('rose') || slug.contains('rose')) return 5;
    if (title.contains('teak') || slug.contains('teak')) return 6;
    return 99;
  }

  List<Product> get _filteredWoodProducts {
    final filtered =
        _products.where((p) => _filterWoodProductByTab(p, _selectedWoodTab)).toList();
    if (_selectedWoodTab == 'all') {
      filtered.sort((a, b) => _getWoodTabWeight(a).compareTo(_getWoodTabWeight(b)));
    }
    return filtered;
  }

  List<CustomerReviewCardData> _mapWoodApiReviews(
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

  void _openStepGuideModal() {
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
                      'Wood Polish Step-by-Step Guide',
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
                        'assets/woods/steps/2.webp',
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
                                color: _woodAccent,
                              ),
                              SizedBox(height: 8),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  '1. Sand along the wood grain\n2. Spray light passes from 8–10 inches away\n3. Let cure 15 mins between coats',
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
    final woodProducts = _filteredWoodProducts;
    final activeTransform = _transformFinishes
            .where((f) => f.key == _activeTransformKey)
            .firstOrNull ??
        _transformFinishes.first;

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
        onRefresh: _loadWoodProducts,
        color: _woodAccent,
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
                  'assets/home/mobile/hero/Banna_Wood_Polish_Hero_1125x1710.webp',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, __, ___) =>
                      Container(color: AppColors.surfaceElevated),
                ),
              ),

              // 2. Wood Polish Sprays Carousel: "Bring out the beauty of wood"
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
                        text: 'Bring out',
                        style: TextStyle(color: _woodAccent),
                      ),
                      TextSpan(text: ' the beauty of wood'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Mobile Finish Filter Tabs (white active pill on mobile matching intent-landing.tsx)
              SizedBox(
                height: 30,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _woodFinishTabs.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, idx) {
                    final tab = _woodFinishTabs[idx];
                    final isSelected = _selectedWoodTab == tab.id;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedWoodTab = tab.id);
                        if (_productScrollController.hasClients) {
                          _productScrollController.animateTo(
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
                            tab.label,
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

              if (_isLoadingProducts)
                const SizedBox(
                  height: 260,
                  child: Center(
                    child: CircularProgressIndicator(color: _woodAccent),
                  ),
                )
              else if (woodProducts.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 44),
                    decoration: BoxDecoration(
                      color: const Color(0xFF020202),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'No wood polish products found.',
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
                    controller: _productScrollController,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: woodProducts.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, idx) {
                      if (idx == woodProducts.length) {
                        return ViewAllCardItem(
                          sublabel: 'Explore Wood Care',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CollectionCatalogScreen(
                                  title: 'Wood Polish',
                                  subtitle:
                                      'Restore natural shine & protect your wooden surfaces',
                                  categorySlug: 'wood-polish-sprays',
                                  fallbackKeyword: 'wood',
                                ),
                              ),
                            );
                          },
                        );
                      }
                      final prod = woodProducts[idx];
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

              // 3. Steps Section: "Your perfect wood finish, made simple"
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
                        TextSpan(text: 'Your perfect wood finish, '),
                        TextSpan(
                          text: 'made simple',
                          style: TextStyle(color: _woodAccent),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              const _WoodStepCard(
                imageAsset: 'assets/woods/steps/1.webp',
                prefix: 'Prepare the ',
                highlight: 'Surface',
                body:
                    'Clean away dust, grease and moisture, then lightly sand rough areas along the grain for a smooth base',
              ),
              const SizedBox(height: 24),
              const _WoodStepCard(
                imageAsset: 'assets/woods/steps/2.webp',
                prefix: 'Spray with Even,\n',
                highlight: 'Smooth Strokes',
                body:
                    'Shake well, hold 8–10 inches from the surface, and apply light coats along the natural wood grain.',
              ),
              const SizedBox(height: 24),
              const _WoodStepCard(
                imageAsset: 'assets/woods/steps/3.webp',
                prefix: 'Let it Cure.\n',
                highlight: 'Lock in the Finish',
                body:
                    'Allow 15 minutes between coats. Add a second coat for deeper shine and lasting protection against moisture and spills',
              ),

              // 4. Comparative Transformation Section: "See the transformation"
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
                        TextSpan(text: 'See the\n'),
                        TextSpan(
                          text: 'transformation',
                          style: TextStyle(color: _woodAccent),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Mobile Finish Selector Pills
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _transformFinishes.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final f = _transformFinishes[idx];
                    final active = _activeTransformKey == f.key;
                    return GestureDetector(
                      onTap: () => setState(() => _activeTransformKey = f.key),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: active
                              ? _woodAccent.withValues(alpha: 0.10)
                              : const Color(0x66171717),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: active
                                ? _woodAccent
                                : Colors.white.withValues(alpha: 0.10),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            f.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                              color: active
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
              const SizedBox(height: 18),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    BeforeAfterSlider(
                      beforeAsset: 'assets/woods/beforeAfter/before.webp',
                      afterAsset: activeTransform.imageAsset,
                      aspectRatio: 4 / 3,
                    ),
                    Positioned(
                      bottom: 14,
                      child: ElevatedButton.icon(
                        onPressed: _openStepGuideModal,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _woodAccent,
                          foregroundColor: Colors.white,
                          elevation: 8,
                          shadowColor: _woodAccent.withValues(alpha: 0.35),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        icon: const Icon(LucideIcons.play, size: 13),
                        label: const Text(
                          'WATCH STEP BY STEP GUIDE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 5. WoodUGC: "What our customers say" via reusable CustomerReviewsCarousel
              const SizedBox(height: 44),
              CustomerReviewsCarousel(
                titlePrefix: 'What our ',
                titleHighlight: 'customers say',
                subtitle:
                    'Real experiences from people using Banna Wood Polish to restore, refresh and care for their wooden surfaces',
                accentColor: _woodAccent,
                initialReviews: _curatedWoodReviews,
                apiEndpoint:
                    '/web/reviews/?category_slug=wood-polish-sprays&need_slug=restore-wood',
                apiClient: widget.apiClient,
                mapApiResponse: _mapWoodApiReviews,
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
                          category: 'Wood Polish Sprays',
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
        activeRoute: '/need/restore-wood',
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

class _WoodStepCard extends StatelessWidget {
  final String imageAsset;
  final String prefix;
  final String highlight;
  final String body;

  const _WoodStepCard({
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
                      style: const TextStyle(color: Color(0xFFE09F3E)),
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

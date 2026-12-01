import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/product.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/common/shopfront_bottom_nav.dart';
import '../widgets/common/shopfront_footer.dart';
import '../widgets/home/product_card_item.dart';
import '../widgets/spray_lab/try_and_spray.dart';
import 'all_diy_sprays_screen.dart';
import 'automotive_shop_screen.dart';
import 'graffiti_shop_screen.dart';
import 'product_detail_screen.dart';
import 'restore_wood_screen.dart';
import 'search_screen.dart';

class _RangeCategoryCard {
  final String title;
  final String asset;
  final String route;

  const _RangeCategoryCard({
    required this.title,
    required this.asset,
    required this.route,
  });
}

/// Mobile storefront page matching `banna-sprays/app/try-it-yourself/page.tsx`:
/// Hero Banner -> Interactive `TryAndSpray` Studio -> `RecentlyTriedSection`
/// -> `ShopByCategory` (`Explore the Banna range`).
class TryItYourselfScreen extends StatefulWidget {
  final ApiClient? apiClient;

  const TryItYourselfScreen({super.key, this.apiClient});

  @override
  State<TryItYourselfScreen> createState() => _TryItYourselfScreenState();
}

class _TryItYourselfScreenState extends State<TryItYourselfScreen> {
  static const List<_RangeCategoryCard> _categoryCards = [
    _RangeCategoryCard(
      title: 'Graffiti',
      asset: 'assets/ranges/Graffiti.webp',
      route: '/graffiti/shop',
    ),
    _RangeCategoryCard(
      title: 'DIY',
      asset: 'assets/ranges/DIY.webp',
      route: '/all-diy-sprays',
    ),
    _RangeCategoryCard(
      title: 'Automobile',
      asset: 'assets/ranges/Automotive.webp',
      route: '/automotive',
    ),
    _RangeCategoryCard(
      title: 'Wood Polishes',
      asset: 'assets/ranges/WoodPolish.webp',
      route: '/wood-care',
    ),
  ];

  final GlobalKey _studioKey = GlobalKey();
  final List<SprayLabShade> _recentShades = [TryAndSpray.fallbackCatalog.first];

  List<Product> _graffitiProducts = [];
  String _activeColorFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadGraffitiProducts();
  }

  Future<void> _loadGraffitiProducts() async {
    final client = widget.apiClient ?? ApiClient();
    try {
      final res = await client
          .get(
            '${AppConstants.catalogProductsEndpoint}?category_slug=graffiti-series-sprays&limit=100',
          )
          .catchError((_) => null);

      if (res is Map && res['data'] is List) {
        final clean = <Product>[];
        for (final item in res['data'] as List) {
          if (item is! Map) continue;
          final map = Map<String, dynamic>.from(item);
          final name = (map['name'] ?? map['title'] ?? '')
              .toString()
              .toLowerCase();
          final slug = (map['slug'] ?? '').toString().toLowerCase();
          final catMap = map['category_details'] is Map
              ? map['category_details'] as Map
              : const {};
          final catSlug = (catMap['slug'] ?? '').toString().toLowerCase();

          if (name.contains('t-shirt') ||
              name.contains('declogger') ||
              name.contains('glove') ||
              name.contains('cap') ||
              catSlug.contains('merchandise') ||
              catSlug.contains('caps') ||
              slug.contains('merchandise')) {
            continue;
          }

          clean.add(Product.fromJson(map));
        }

        if (!mounted) return;
        setState(() => _graffitiProducts = clean);
      }
    } catch (_) {}
  }

  void _onShadeTried(SprayLabShade shade) {
    setState(() {
      _recentShades.removeWhere(
        (s) => s.code == shade.code || (s.id == shade.id && shade.id.isNotEmpty),
      );
      _recentShades.insert(0, shade);
      if (_recentShades.length > 20) {
        _recentShades.removeRange(20, _recentShades.length);
      }
    });
  }

  ({String key, String label}) _colorFamilyFor(Product p) {
    final name = p.title.toLowerCase();
    final cat = (p.category ?? '').toLowerCase();

    if (cat.contains('green') ||
        name.contains('green') ||
        name.contains('pista') ||
        name.contains('sage') ||
        name.contains('emerald') ||
        name.contains('kiwi')) {
      return (key: 'greens', label: 'Greens');
    }
    if (cat.contains('black') ||
        name.contains('black') ||
        name.contains('anthracite')) {
      if (name.contains('grey') || name.contains('gray')) {
        return (key: 'greys', label: 'Greys');
      }
      return (key: 'blacks', label: 'Blacks');
    }
    if (cat.contains('white') ||
        name.contains('white') ||
        name.contains('ivory') ||
        name.contains('cream')) {
      return (key: 'whites', label: 'Whites');
    }
    if (cat.contains('purple') ||
        cat.contains('violet') ||
        name.contains('violet') ||
        name.contains('purple') ||
        name.contains('magenta') ||
        name.contains('lavender') ||
        name.contains('erica')) {
      return (key: 'purples', label: 'Purples');
    }
    if (cat.contains('blue') ||
        name.contains('blue') ||
        name.contains('cyan') ||
        name.contains('turquoise') ||
        name.contains('azure') ||
        name.contains('navy')) {
      return (key: 'blues', label: 'Blues');
    }
    if (cat.contains('red') ||
        name.contains('red') ||
        name.contains('pink') ||
        name.contains('babe') ||
        name.contains('rose') ||
        name.contains('ruby') ||
        name.contains('crimson')) {
      return (key: 'reds', label: 'Reds & Pinks');
    }
    if (cat.contains('yellow') ||
        name.contains('yellow') ||
        name.contains('acid') ||
        name.contains('lemon') ||
        name.contains('gold') ||
        name.contains('honey')) {
      return (key: 'yellows', label: 'Yellows');
    }
    if (cat.contains('orange') ||
        name.contains('orange') ||
        name.contains('apricot') ||
        name.contains('peach') ||
        name.contains('amber')) {
      return (key: 'oranges', label: 'Oranges');
    }
    if (cat.contains('brown') ||
        name.contains('brown') ||
        name.contains('walnut') ||
        name.contains('chocolate')) {
      return (key: 'browns', label: 'Browns');
    }
    return (key: 'greys', label: 'Greys');
  }

  List<Product> get _triedProducts {
    if (_graffitiProducts.isEmpty) return const [];

    final matched = <Product>[];
    final seenIds = <String>{};

    // 1. Prioritize live-tried shades newest first
    for (final shade in _recentShades) {
      final cleanShadeName =
          TryAndSpray.extractCleanColorName(shade.name).toLowerCase();
      final hit = _graffitiProducts.where((p) {
        if (p.id == shade.id) return true;
        if (shade.slug.isNotEmpty && p.slug == shade.slug) return true;
        return TryAndSpray.extractCleanColorName(p.title).toLowerCase() ==
            cleanShadeName;
      }).firstOrNull;

      if (hit != null && seenIds.add(hit.id)) {
        matched.add(hit);
      } else if (hit == null && shade.name.isNotEmpty) {
        final syntheticId =
            shade.id.isNotEmpty ? shade.id : 'tried-${shade.code}';
        if (seenIds.add(syntheticId)) {
          matched.add(
            Product(
              id: syntheticId,
              title: '${shade.name} - Art Series Acrylic Spray Paint by Banna',
              slug: shade.slug.isNotEmpty
                  ? shade.slug
                  : 'graffiti-spray-${shade.code.toLowerCase()}',
              price: shade.price,
              category: 'Graffiti Series Sprays',
              accentHex: shade.hex,
              inStock: true,
            ),
          );
        }
      }
    }

    // 2. Pad up to 8 products with official Graffiti products
    for (final p in _graffitiProducts) {
      if (seenIds.add(p.id)) {
        matched.add(p);
      }
      if (matched.length >= 8) break;
    }

    return matched;
  }

  void _openRangeCategory(String route) {
    switch (route) {
      case '/graffiti/shop':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const GraffitiShopScreen()),
        );
        return;
      case '/all-diy-sprays':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AllDiySpraysScreen()),
        );
        return;
      case '/automotive':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AutomotiveShopScreen()),
        );
        return;
      case '/wood-care':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RestoreWoodScreen()),
        );
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final triedAll = _triedProducts;

    // Build dynamic color family pills matching RecentlyTriedSection
    final filterMap = <String, String>{};
    for (final p in triedAll) {
      final fam = _colorFamilyFor(p);
      filterMap.putIfAbsent(fam.key, () => fam.label);
    }

    final filteredProducts = _activeColorFilter == 'all'
        ? triedAll
        : triedAll
            .where((p) => _colorFamilyFor(p).key == _activeColorFilter)
            .toList();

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
        onRefresh: _loadGraffitiProducts,
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Mobile Hero Banner (1125x1710) -> scrolls down to Spray Lab canvas
              GestureDetector(
                onTap: () {
                  final ctx = _studioKey.currentContext;
                  if (ctx != null) {
                    Scrollable.ensureVisible(
                      ctx,
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOut,
                    );
                  }
                },
                child: AspectRatio(
                  aspectRatio: 1125 / 1710,
                  child: Image.asset(
                    'assets/home/mobile/banners/Banna_Pro_Bold_Graffiti_Hero_1125x1710.webp',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (_, __, ___) =>
                        Container(color: AppColors.surfaceElevated),
                  ),
                ),
              ),

              // 2. CREATE BEFORE YOU SPRAY Canvas Section
              const SizedBox(height: 24),
              Padding(
                key: _studioKey,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Center(
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: GoogleFonts.bricolageGrotesque(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            height: 1.05,
                            letterSpacing: -0.8,
                            color: Colors.white,
                          ),
                          children: const [
                            TextSpan(text: 'Create before '),
                            TextSpan(
                              text: 'you spray',
                              style: TextStyle(color: AppColors.primary),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Try different Banna graffiti colours on a virtual canvas before you paint for real',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.45,
                        color: Color(0xFFA3A3A3),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Bounded landscape-proportioned Spray & Try studio component
                    Container(
                      height: 320,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: const Color(0xFF020202),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.65),
                            blurRadius: 24,
                          ),
                        ],
                      ),
                      child: TryAndSpray(
                        apiClient: widget.apiClient,
                        bounded: true,
                        onShadeTried: _onShadeTried,
                      ),
                    ),
                  ],
                ),
              ),

              // 3. RECENTLY TRIED SPRAY PAINTS Section
              if (_graffitiProducts.isNotEmpty || triedAll.isNotEmpty) ...[
                const SizedBox(height: 36),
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
                            height: 1.08,
                            letterSpacing: -0.8,
                            color: Colors.white,
                          ),
                          children: const [
                            TextSpan(
                              text: 'Recently tried',
                              style: TextStyle(color: AppColors.primary),
                            ),
                            TextSpan(text: ' spray paints'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 30,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _FilterPill(
                              label: 'ALL',
                              active: _activeColorFilter == 'all',
                              onTap: () =>
                                  setState(() => _activeColorFilter = 'all'),
                            ),
                            for (final entry in filterMap.entries) ...[
                              const SizedBox(width: 8),
                              _FilterPill(
                                label: entry.value,
                                active: _activeColorFilter == entry.key,
                                onTap: () => setState(
                                  () => _activeColorFilter = entry.key,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            minimumSize: const Size(0, 34),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const GraffitiShopScreen(),
                              ),
                            );
                          },
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'VIEW ALL',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(LucideIcons.arrowRight, size: 14),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (filteredProducts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 32,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'No tried spray paints found in this color category.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFFA3A3A3),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () =>
                                setState(() => _activeColorFilter = 'all'),
                            child: const Text(
                              'Show all tried spray paints',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 278,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredProducts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, idx) {
                        final prod = filteredProducts[idx];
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

              // 4. SHOP BY CATEGORY ("Explore the Banna range")
              const SizedBox(height: 40),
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
                          height: 1.05,
                          letterSpacing: -0.9,
                          color: Colors.white,
                        ),
                        children: const [
                          TextSpan(text: 'Explore the '),
                          TextSpan(
                            text: 'Banna',
                            style: TextStyle(color: AppColors.primary),
                          ),
                          TextSpan(text: ' range'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Find the right spray paint for every surface and project',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFA3A3A3),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (int i = 0; i < _categoryCards.length; i++) ...[
                      GestureDetector(
                        onTap: () => _openRangeCategory(_categoryCards[i].route),
                        child: Container(
                          width: double.infinity,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.10),
                            ),
                            color: const Color(0xFF171717),
                          ),
                          child: AspectRatio(
                            aspectRatio: 4 / 5,
                            child: Image.asset(
                              _categoryCards[i].asset,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  Container(color: AppColors.surfaceElevated),
                            ),
                          ),
                        ),
                      ),
                      if (i < _categoryCards.length - 1)
                        const SizedBox(height: 18),
                    ],
                  ],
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
        activeRoute: '/try-it-yourself',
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

class _FilterPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active
                ? AppColors.primary
                : Colors.white.withValues(alpha: 0.20),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.w700 : FontWeight.w600,
            color: active ? Colors.white : const Color(0xFFD4D4D4),
          ),
        ),
      ),
    );
  }
}

import 'dart:async';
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
import 'fluorescent_sprays_screen.dart';
import 'heat_resistant_screen.dart';
import 'metallic_range_screen.dart';
import 'product_detail_screen.dart';
import 'search_screen.dart';

class _AllDiyHeroSlide {
  final String image;
  final String ctaLink;

  const _AllDiyHeroSlide({required this.image, required this.ctaLink});
}

class _DiyBubbleCategory {
  final String id;
  final String label;
  final String categoryName;
  final String imageAsset;

  const _DiyBubbleCategory({
    required this.id,
    required this.label,
    required this.categoryName,
    required this.imageAsset,
  });
}

class _DiySubfilterOption {
  final String key;
  final String label;
  final bool Function(Product product) matches;

  const _DiySubfilterOption({
    required this.key,
    required this.label,
    required this.matches,
  });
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

/// Mobile storefront page matching `banna-sprays/app/all-diy-sprays/page.tsx`,
/// `DiyCatalog`, and `DiySteps`.
class AllDiySpraysScreen extends StatefulWidget {
  final ApiClient? apiClient;
  final String? initialCategoryId;

  const AllDiySpraysScreen({
    super.key,
    this.apiClient,
    this.initialCategoryId,
  });

  @override
  State<AllDiySpraysScreen> createState() => _AllDiySpraysScreenState();
}

class _AllDiySpraysScreenState extends State<AllDiySpraysScreen> {
  static const Color _diyAccent = Color(0xFFFFB703);

  static const List<_AllDiyHeroSlide> _heroSlides = [
    _AllDiyHeroSlide(
      image: 'assets/home/mobile/hero/Krayon_DIY_Hero_1125x1710.webp',
      ctaLink: '#products',
    ),
    _AllDiyHeroSlide(
      image: 'assets/home/mobile/hero/Krayon_Chrome_1125x1710.webp',
      ctaLink: '/metallic-range',
    ),
    _AllDiyHeroSlide(
      image: 'assets/home/mobile/hero/Krayon_Fluorescent_Hero_1125x1710.webp',
      ctaLink: '/fluorescent-sprays',
    ),
    _AllDiyHeroSlide(
      image:
          'assets/home/mobile/hero/Krayon_Heat_Resistant_Hero_1125x1710.webp',
      ctaLink: '/heat-resistant',
    ),
  ];

  static const List<_DiyBubbleCategory> _bubbles = [
    _DiyBubbleCategory(
      id: 'metallic',
      label: 'Metallic',
      categoryName: 'Metallic Finish',
      imageAsset: 'assets/circles/metallic.webp',
    ),
    _DiyBubbleCategory(
      id: 'fluorescent',
      label: 'Fluorescent',
      categoryName: 'Fluorescent Shades',
      imageAsset: 'assets/circles/fluorescent.webp',
    ),
    _DiyBubbleCategory(
      id: 'diy',
      label: 'DIY',
      categoryName: 'DIY Colour Range',
      imageAsset: 'assets/circles/diy.webp',
    ),
    _DiyBubbleCategory(
      id: 'antirust',
      label: 'Anti rust',
      categoryName: 'Anti Rust Spray',
      imageAsset: 'assets/circles/anti-rust.webp',
    ),
    _DiyBubbleCategory(
      id: 'hightemp',
      label: 'High Temp',
      categoryName: 'High Temperature Resistant',
      imageAsset: 'assets/circles/heat-resistant.webp',
    ),
  ];

  static final Map<String, ({String heading, List<_DiySubfilterOption> options})>
      _tabFilters = {
    'Metallic Finish': (
      heading: 'Colours',
      options: [
        _DiySubfilterOption(
          key: 'chrome',
          label: 'Chrome',
          matches: (p) =>
              p.title.toLowerCase().contains('chrome') ||
              p.slug.toLowerCase().contains('chrome'),
        ),
        _DiySubfilterOption(
          key: 'gold',
          label: 'Gold',
          matches: (p) {
            final n = p.title.toLowerCase();
            final s = p.slug.toLowerCase();
            return (n.contains('gold') || s.contains('gold')) &&
                !n.contains('brass') &&
                !s.contains('brass');
          },
        ),
        _DiySubfilterOption(
          key: 'brass-gold',
          label: 'Brass Gold',
          matches: (p) =>
              p.title.toLowerCase().contains('brass') ||
              p.slug.toLowerCase().contains('brass'),
        ),
      ],
    ),
    'Fluorescent Shades': (
      heading: 'Colours',
      options: [
        _DiySubfilterOption(
          key: 'orange',
          label: 'Orange',
          matches: (p) => p.title.toLowerCase().contains('orange'),
        ),
        _DiySubfilterOption(
          key: 'green',
          label: 'Green',
          matches: (p) => p.title.toLowerCase().contains('green'),
        ),
        _DiySubfilterOption(
          key: 'yellow',
          label: 'Yellow',
          matches: (p) => p.title.toLowerCase().contains('yellow'),
        ),
        _DiySubfilterOption(
          key: 'pink',
          label: 'Pink',
          matches: (p) => p.title.toLowerCase().contains('pink'),
        ),
      ],
    ),
    'DIY Colour Range': (
      heading: 'Colours',
      options: [
        _DiySubfilterOption(
          key: 'black',
          label: 'Black',
          matches: (p) => p.title.toLowerCase().contains('black'),
        ),
        _DiySubfilterOption(
          key: 'yellow',
          label: 'Yellow',
          matches: (p) => p.title.toLowerCase().contains('yellow'),
        ),
        _DiySubfilterOption(
          key: 'blue',
          label: 'Blue',
          matches: (p) => p.title.toLowerCase().contains('blue'),
        ),
        _DiySubfilterOption(
          key: 'grey',
          label: 'Grey',
          matches: (p) {
            final n = p.title.toLowerCase();
            return n.contains('grey') || n.contains('gray');
          },
        ),
        _DiySubfilterOption(
          key: 'white',
          label: 'White',
          matches: (p) {
            final n = p.title.toLowerCase();
            return n.contains('white') && !n.contains('ivory');
          },
        ),
        _DiySubfilterOption(
          key: 'green',
          label: 'Green',
          matches: (p) => p.title.toLowerCase().contains('green'),
        ),
        _DiySubfilterOption(
          key: 'ivory',
          label: 'Ivory',
          matches: (p) => p.title.toLowerCase().contains('ivory'),
        ),
        _DiySubfilterOption(
          key: 'brown',
          label: 'Brown',
          matches: (p) => p.title.toLowerCase().contains('brown'),
        ),
        _DiySubfilterOption(
          key: 'orange',
          label: 'Orange',
          matches: (p) => p.title.toLowerCase().contains('orange'),
        ),
        _DiySubfilterOption(
          key: 'red',
          label: 'Red',
          matches: (p) => p.title.toLowerCase().contains('red'),
        ),
      ],
    ),
    'Anti Rust Spray': (
      heading: 'Quantity',
      options: [
        _DiySubfilterOption(
          key: '110-ml',
          label: '110 ML',
          matches: (p) {
            final n = p.title.toLowerCase();
            final s = p.slug.toLowerCase();
            if (n.contains('110') || s.contains('110')) return true;
            if (n.contains('440') || s.contains('440')) return false;
            return n.contains('anti rust') ||
                n.contains('ts 50') ||
                n.contains('ts-50') ||
                s.contains('ts-50');
          },
        ),
        _DiySubfilterOption(
          key: '440-ml',
          label: '440 ML',
          matches: (p) {
            final n = p.title.toLowerCase();
            final s = p.slug.toLowerCase();
            if (n.contains('440') || s.contains('440')) return true;
            if (n.contains('110') || s.contains('110')) return false;
            return n.contains('anti rust') ||
                n.contains('ts 50') ||
                n.contains('ts-50') ||
                s.contains('ts-50');
          },
        ),
      ],
    ),
    'High Temperature Resistant': (
      heading: 'Colours',
      options: [
        _DiySubfilterOption(
          key: 'black',
          label: 'Black',
          matches: (p) => p.title.toLowerCase().contains('black'),
        ),
        _DiySubfilterOption(
          key: 'silver',
          label: 'Silver',
          matches: (p) => p.title.toLowerCase().contains('silver'),
        ),
      ],
    ),
  };

  static const List<_DiyStepBullet> _step1Bullets = [
    _DiyStepBullet(
      icon: LucideIcons.sparkles,
      title: 'Clean Base',
      description: 'Removes dust, grease, and loose rust particles.',
    ),
    _DiyStepBullet(
      icon: LucideIcons.layers,
      title: 'Light Scuffing',
      description: 'Ensures the new paint locks onto the surface firmly.',
    ),
  ];

  static const List<_DiyStepBullet> _step2Bullets = [
    _DiyStepBullet(
      icon: LucideIcons.sprayCan,
      title: 'Multiple Light Passes',
      description: 'Prevents runs, drips, and orange peel texture.',
    ),
    _DiyStepBullet(
      icon: LucideIcons.timer,
      title: 'Fast Drying Acrylic',
      description: 'Ready for subsequent coats in just 10-15 minutes.',
    ),
  ];

  static const List<_DiyStepBullet> _step3Bullets = [
    _DiyStepBullet(
      icon: LucideIcons.sun,
      title: 'UV & Weather Protection',
      description: 'Keeps painted pieces looking fresh and bright.',
    ),
    _DiyStepBullet(
      icon: LucideIcons.shield,
      title: 'Durable Shield',
      description: 'Guards against scratches, water spills, and handling.',
    ),
  ];

  final GlobalKey _catalogKey = GlobalKey();
  final PageController _heroController = PageController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _heroTimer;

  int _heroPage = 0;
  bool _isLoading = true;
  String _selectedCategory = 'Metallic Finish';
  final Set<String> _selectedSubfilters = {};
  String _searchQuery = '';
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialCategoryId != null) {
      final matched = _bubbles
          .where((b) => b.id == widget.initialCategoryId)
          .firstOrNull;
      if (matched != null) {
        _selectedCategory = matched.categoryName;
      }
    }
    _loadDiyProducts();
    _heroTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_heroController.hasClients) return;
      final next = (_heroPage + 1) % _heroSlides.length;
      _heroController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _heroTimer?.cancel();
    _heroController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Mirrors `mapBackendProductToDiySpray` in `lib/utils/diy-mapper.ts`.
  String _classifyDiyCategory(Product p) {
    final nameLower = p.title.toLowerCase();
    final catLower = (p.category ?? '').toLowerCase();
    final slugLower = p.slug.toLowerCase();

    if (nameLower.contains('heat resistant') ||
        nameLower.contains('high temperature') ||
        catLower.contains('heat') ||
        catLower.contains('high temperature') ||
        slugLower.contains('heat')) {
      return 'High Temperature Resistant';
    }
    if (nameLower.contains('fluorescent') ||
        nameLower.contains('fluoro') ||
        catLower.contains('fluorescent') ||
        slugLower.contains('fluorescent')) {
      return 'Fluorescent Shades';
    }
    if (nameLower.contains('anti rust') ||
        nameLower.contains('anti-rust') ||
        nameLower.contains('ts-50') ||
        nameLower.contains('ts 50') ||
        slugLower.contains('ts-50') ||
        catLower.contains('anti rust') ||
        catLower.contains('anti-rust') ||
        catLower.contains('metal-protection')) {
      return 'Anti Rust Spray';
    }
    if (nameLower.contains('metallic') ||
        catLower.contains('metallic') ||
        nameLower.contains('chrome') ||
        nameLower.contains('gold') ||
        nameLower.contains('silver') ||
        nameLower.contains('copper') ||
        nameLower.contains('brass')) {
      return 'Metallic Finish';
    }
    if (nameLower.contains('lacquer') ||
        nameLower.contains('sealer') ||
        nameLower.contains('primer') ||
        nameLower.contains('chalkboard')) {
      return 'Other';
    }
    return 'DIY Colour Range';
  }

  Future<void> _loadDiyProducts() async {
    setState(() => _isLoading = true);
    final client = widget.apiClient ?? ApiClient();

    try {
      final res = await client
          .get('${AppConstants.catalogProductsEndpoint}?category_slug=diy-sprays&limit=100')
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
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Product> get _categoryProducts =>
      _products.where((p) => _classifyDiyCategory(p) == _selectedCategory).toList();

  List<Product> get _filteredProducts {
    final q = _searchQuery.trim().toLowerCase();
    final tabGroup = _tabFilters[_selectedCategory];
    final activeOptions = tabGroup == null
        ? const <_DiySubfilterOption>[]
        : tabGroup.options
            .where((opt) => _selectedSubfilters.contains(opt.key))
            .toList();

    return _products.where((p) {
      if (q.isNotEmpty) {
        final haystack =
            '${p.title} ${p.category ?? ''} ${p.slug}'.toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      if (_classifyDiyCategory(p) != _selectedCategory) return false;
      if (activeOptions.isNotEmpty &&
          !activeOptions.any((opt) => opt.matches(p))) {
        return false;
      }
      return true;
    }).toList();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _selectedSubfilters.clear();
      _searchQuery = '';
    });
  }

  void _handleHeroTap(_AllDiyHeroSlide slide) {
    switch (slide.ctaLink) {
      case '#products':
        final ctx = _catalogKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
          );
        }
        return;
      case '/metallic-range':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MetallicRangeScreen()),
        );
        return;
      case '/fluorescent-sprays':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FluorescentSpraysScreen()),
        );
        return;
      case '/heat-resistant':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HeatResistantScreen()),
        );
        return;
    }
  }

  void _openFilterSheet() {
    final tabGroup = _tabFilters[_selectedCategory];
    if (tabGroup == null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF020202),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: Color(0x26FFFFFF)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (_, setSheetState) {
            final categoryItems = _categoryProducts;
            final resultCount = _filteredProducts.length;
            return SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.78,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(top: 12, bottom: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Text(
                            'FILTERS',
                            style: GoogleFonts.bricolageGrotesque(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          if (_selectedSubfilters.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${_selectedSubfilters.length}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          if (_selectedSubfilters.isNotEmpty)
                            TextButton(
                              onPressed: () {
                                setState(() => _selectedSubfilters.clear());
                                setSheetState(() {});
                              },
                              child: const Text(
                                'Clear all',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          IconButton(
                            onPressed: () => Navigator.pop(sheetCtx),
                            icon: const Icon(
                              LucideIcons.x,
                              size: 16,
                              color: Color(0xFFA3A3A3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0x1AFFFFFF)),
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(20),
                        children: [
                          Text(
                            tabGroup.heading.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                              color: Color(0xFFD4D4D4),
                            ),
                          ),
                          const SizedBox(height: 12),
                          for (final opt in tabGroup.options) ...[
                            InkWell(
                              onTap: () {
                                setState(() {
                                  if (_selectedSubfilters.contains(opt.key)) {
                                    _selectedSubfilters.remove(opt.key);
                                  } else {
                                    _selectedSubfilters.add(opt.key);
                                  }
                                });
                                setSheetState(() {});
                              },
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 18,
                                      height: 18,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color:
                                              _selectedSubfilters
                                                      .contains(opt.key)
                                                  ? const Color(0xFFF97316)
                                                  : const Color(0xFF404040),
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: _selectedSubfilters
                                              .contains(opt.key)
                                          ? Container(
                                              width: 10,
                                              height: 10,
                                              decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Color(0xFFF97316),
                                              ),
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        opt.label,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: _selectedSubfilters
                                                  .contains(opt.key)
                                              ? const Color(0xFFF97316)
                                              : const Color(0xFFA3A3A3),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '(${categoryItems.where(opt.matches).length})',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: _selectedSubfilters
                                                .contains(opt.key)
                                            ? const Color(0xCCF97316)
                                            : const Color(0xFF737373),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: Colors.white.withValues(alpha: 0.10),
                          ),
                        ),
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => Navigator.pop(sheetCtx),
                          child: Text(
                            'SHOW $resultCount RESULTS',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredProducts;
    final activeBubbleId = _bubbles
        .where((b) => b.categoryName == _selectedCategory)
        .firstOrNull
        ?.id;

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
        onRefresh: _loadDiyProducts,
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Hero Carousel (4 slides matching ALL_SLIDES)
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 1125 / 1710,
                    child: PageView.builder(
                      controller: _heroController,
                      itemCount: _heroSlides.length,
                      onPageChanged: (idx) => setState(() => _heroPage = idx),
                      itemBuilder: (_, idx) {
                        final slide = _heroSlides[idx];
                        return GestureDetector(
                          onTap: () => _handleHeroTap(slide),
                          child: Image.asset(
                            slide.image,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (_, __, ___) =>
                                Container(color: AppColors.surfaceElevated),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 14,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_heroSlides.length, (idx) {
                        final active = _heroPage == idx;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 6,
                          width: active ? 22 : 6,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.primary
                                : Colors.white.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),

              // 2. DiyCatalog Header & Category Bubbles ("Shop Krayon DIY")
              const SizedBox(height: 18),
              Padding(
                key: _catalogKey,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Center(
                      child: Text(
                        'Shop Krayon DIY',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.bricolageGrotesque(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          height: 1.05,
                          letterSpacing: -0.8,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Easy-to-use spray paints for every DIY project',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFA3A3A3),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Category Bubbles Nav matching category-bubble-nav.tsx mobile row
              SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _bubbles.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 16),
                  itemBuilder: (_, idx) {
                    final bubble = _bubbles[idx];
                    final isActive = bubble.id == activeBubbleId;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategory = bubble.categoryName;
                          _selectedSubfilters.clear();
                        });
                      },
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isActive
                                    ? AppColors.primary
                                    : Colors.white.withValues(alpha: 0.12),
                                width: 2,
                              ),
                              color: isActive
                                  ? AppColors.primary.withValues(alpha: 0.10)
                                  : const Color(0xFF171717),
                              boxShadow: isActive
                                  ? [
                                      BoxShadow(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.30),
                                        blurRadius: 12,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                bubble.imageAsset,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    Container(color: AppColors.surfaceElevated),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: 84,
                            child: Text(
                              bubble.label.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: isActive
                                    ? AppColors.primary
                                    : const Color(0xFFA3A3A3),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Active Category Count & Filter + Search Toolbar
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: GoogleFonts.bricolageGrotesque(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          color: Colors.white,
                        ),
                        children: [
                          TextSpan(text: '$_selectedCategory '),
                          TextSpan(
                            text: '(${filtered.length} Results)',
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF737373),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        InkWell(
                          onTap: _openFilterSheet,
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            height: 36,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: _selectedSubfilters.isNotEmpty
                                  ? AppColors.primary.withValues(alpha: 0.15)
                                  : const Color(0xFF171717),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: _selectedSubfilters.isNotEmpty
                                    ? AppColors.primary
                                    : Colors.white.withValues(alpha: 0.15),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.slidersHorizontal,
                                  size: 14,
                                  color: _selectedSubfilters.isNotEmpty
                                      ? AppColors.primary
                                      : Colors.white,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Filters',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _selectedSubfilters.isNotEmpty
                                        ? AppColors.primary
                                        : Colors.white,
                                  ),
                                ),
                                if (_selectedSubfilters.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    width: 16,
                                    height: 16,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.primary,
                                    ),
                                    child: Text(
                                      '${_selectedSubfilters.length}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            height: 36,
                            decoration: BoxDecoration(
                              color: const Color(0xFF141416),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.10),
                              ),
                            ),
                            child: TextField(
                              controller: _searchController,
                              onChanged: (v) =>
                                  setState(() => _searchQuery = v),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search products...',
                                hintStyle: const TextStyle(
                                  color: Color(0xFF737373),
                                  fontSize: 12,
                                ),
                                border: InputBorder.none,
                                prefixIcon: const Icon(
                                  LucideIcons.search,
                                  size: 14,
                                  color: Color(0xFF737373),
                                ),
                                suffixIcon: _searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(
                                          LucideIcons.x,
                                          size: 13,
                                          color: Color(0xFFA3A3A3),
                                        ),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => _searchQuery = '');
                                        },
                                      )
                                    : null,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 9,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Product Grid
              if (_isLoading)
                const SizedBox(
                  height: 260,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 48,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.10),
                      ),
                      color: const Color(0xFF0A0A0A),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF171717),
                          ),
                          child: const Icon(
                            LucideIcons.paintBucket,
                            size: 28,
                            color: Color(0xFF737373),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'No spray paints found.',
                          style: GoogleFonts.bricolageGrotesque(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Try changing filters or explore another category.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFFA3A3A3),
                          ),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                          onPressed: _resetFilters,
                          child: const Text(
                            'Reset filters',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.59,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (_, idx) {
                      final prod = filtered[idx];
                      return ProductCardItem(
                        product: prod,
                        width: double.infinity,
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

              // 3. DiySteps: "From idea to finish in 3 steps"
              const SizedBox(height: 44),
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
                        TextSpan(text: 'From idea to finish in '),
                        TextSpan(
                          text: '3 steps',
                          style: TextStyle(color: _diyAccent),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              const _AllDiyStepPanel(
                imageAsset: 'assets/diyAll/steps/1.webp',
                titleSpans: [
                  TextSpan(text: 'Surface '),
                  TextSpan(
                    text: 'Preparation',
                    style: TextStyle(color: _diyAccent),
                  ),
                ],
                body:
                    "Clean, degrease, and lightly sand the object. Mask off any areas you don't want painted.",
                bullets: _step1Bullets,
              ),
              const SizedBox(height: 28),
              const _AllDiyStepPanel(
                imageAsset: 'assets/diyAll/steps/2.webp',
                titleSpans: [
                  TextSpan(text: 'Base & Color '),
                  TextSpan(
                    text: 'Application',
                    style: TextStyle(color: _diyAccent),
                  ),
                ],
                body:
                    'Shake the can for 1 full minute. Hold 8-10 inches away and apply 2-3 thin, overlapping mist coats.',
                bullets: _step2Bullets,
              ),
              const SizedBox(height: 28),
              const _AllDiyStepPanel(
                imageAsset: 'assets/diyAll/steps/3.webp',
                titleSpans: [
                  TextSpan(text: 'Clear '),
                  TextSpan(
                    text: 'Protective',
                    style: TextStyle(color: _diyAccent),
                  ),
                  TextSpan(text: ' Finish'),
                ],
                body:
                    'Seal with Banna Clear Gloss or Matte Lacquer to lock in vibrant color and shield against UV, moisture, and wear.',
                bullets: _step3Bullets,
              ),

              const SizedBox(height: 36),
              const ShopfrontFooter(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ShopfrontBottomNav(
        currentIndex: 1,
        activeRoute: '/all-diy-sprays',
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

class _AllDiyStepPanel extends StatelessWidget {
  final String imageAsset;
  final List<InlineSpan> titleSpans;
  final String body;
  final List<_DiyStepBullet> bullets;

  const _AllDiyStepPanel({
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
                        color: const Color(0xFFFFB703).withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                              const Color(0xFFFFB703).withValues(alpha: 0.20),
                        ),
                      ),
                      child: Icon(
                        bullets[i].icon,
                        size: 22,
                        color: const Color(0xFFFFB703),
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

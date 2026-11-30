import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/product.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/common/shopfront_footer.dart';
import '../widgets/home/product_card_item.dart';
import 'product_detail_screen.dart';

class GraffitiShopScreen extends StatefulWidget {
  final bool embedded;

  const GraffitiShopScreen({super.key, this.embedded = false});

  @override
  State<GraffitiShopScreen> createState() => _GraffitiShopScreenState();
}

class _GraffitiShopScreenState extends State<GraffitiShopScreen> {
  final ApiClient _apiClient = ApiClient();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String _activeTab = 'all';
  String _selectedFamily = 'all';
  String _query = '';
  int _visibleCount = 24;

  List<Product> _sprays = [];
  List<Product> _accessories = [];
  List<Product> _merch = [];

  static const List<Map<String, String>> _circleTabs = [
    {'key': 'graffiti', 'name': 'Graffiti', 'image': 'assets/circles/graffiti.webp'},
    {'key': 'caps', 'name': 'Spray Caps', 'image': 'assets/circles/spray-can-caps.webp'},
    {'key': 'gloves', 'name': 'Gloves', 'image': 'assets/circles/gloves.webp'},
    {'key': 'declogger', 'name': 'Declogger', 'image': 'assets/circles/declogger.webp'},
    {'key': 'merchandise', 'name': 'Merchandise', 'image': 'assets/circles/merchandise.webp'},
  ];

  static const List<Map<String, dynamic>> _colorFamilies = [
    {'key': 'yellow', 'label': 'Yellow', 'color': Color(0xFFFACC15)},
    {'key': 'orange', 'label': 'Orange', 'color': Color(0xFFF97316)},
    {'key': 'red', 'label': 'Red', 'color': Color(0xFFEF4444)},
    {'key': 'pink', 'label': 'Pink', 'color': Color(0xFFEC4899)},
    {'key': 'purple', 'label': 'Purple', 'color': Color(0xFFA855F7)},
    {'key': 'violet', 'label': 'Violet', 'color': Color(0xFF7C3AED)},
    {'key': 'blue', 'label': 'Blue', 'color': Color(0xFF3B82F6)},
    {'key': 'green', 'label': 'Green', 'color': Color(0xFF22C55E)},
    {'key': 'brown', 'label': 'Brown', 'color': Color(0xFFA16207)},
    {'key': 'grey', 'label': 'Grey', 'color': Color(0xFF9CA3AF)},
    {'key': 'black', 'label': 'Black', 'color': Color(0xFF171717)},
    {'key': 'white', 'label': 'White', 'color': Color(0xFFFFFFFF)},
  ];

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _apiClient.get('${AppConstants.catalogProductsEndpoint}?category_slug=graffiti-series-sprays&limit=100').catchError((_) => null),
        _apiClient.get('${AppConstants.catalogProductsEndpoint}?category_slug=actuator-caps&limit=100').catchError((_) => null),
        _apiClient.get('${AppConstants.catalogProductsEndpoint}?category_slug=other&limit=50').catchError((_) => null),
        _apiClient.get('${AppConstants.catalogProductsEndpoint}?category_slug=merchandise&limit=100').catchError((_) => null),
      ]);

      List<Product> parseList(dynamic res) {
        if (res is Map && res['data'] is List) {
          return (res['data'] as List)
              .whereType<Map>()
              .map((m) => Product.fromJson(Map<String, dynamic>.from(m)))
              .toList();
        }
        return [];
      }

      final sprays = parseList(results[0]);
      final caps = parseList(results[1]);
      final other = parseList(results[2]);
      final merch = parseList(results[3]);

      final Map<String, Product> accMap = {};
      for (final p in [...caps, ...other]) {
        accMap[p.id] = p;
      }

      if (mounted) {
        setState(() {
          _sprays = sprays;
          _accessories = accMap.values.toList();
          _merch = merch;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Product> get _tabItems {
    switch (_activeTab) {
      case 'graffiti':
        return _sprays.where((p) {
          final s = p.slug.toLowerCase();
          final t = p.title.toLowerCase();
          return !s.contains('cap') && !t.contains('glove') && !t.contains('declogger') && !s.contains('shirt') && !s.contains('tee');
        }).toList();
      case 'caps':
        return [..._accessories, ..._sprays].where((p) {
          final s = p.slug.toLowerCase();
          final t = p.title.toLowerCase();
          final c = (p.category ?? '').toLowerCase();
          return s.contains('cap') || t.contains('cap') || c.contains('cap');
        }).toList();
      case 'gloves':
        return [..._accessories, ..._sprays].where((p) {
          final s = p.slug.toLowerCase();
          final t = p.title.toLowerCase();
          return s.contains('glove') || t.contains('glove');
        }).toList();
      case 'declogger':
        return [..._accessories, ..._sprays].where((p) {
          final s = p.slug.toLowerCase();
          final t = p.title.toLowerCase();
          return s.contains('declogger') || t.contains('declogger') || t.contains('cleaner');
        }).toList();
      case 'merchandise':
        return _merch;
      default:
        final Map<String, Product> unique = {};
        for (final p in [..._sprays, ..._accessories, ..._merch]) {
          unique[p.id] = p;
        }
        return unique.values.toList();
    }
  }

  String _normalizedFamily(Product p) {
    final raw = (p.colorFamily ?? '').trim().toLowerCase();
    if (raw.isNotEmpty) return raw;
    final name = p.title.toLowerCase();
    for (final f in _colorFamilies) {
      final k = f['key'] as String;
      if (name.contains(k)) return k;
    }
    return '';
  }

  bool _matchesFamily(Product p, String famKey) {
    if (famKey == 'all') return true;
    final pFam = _normalizedFamily(p);
    if (famKey == 'pink' && (pFam == 'pink' || pFam == 'peaches-pinks')) return true;
    if (famKey == 'grey' && (pFam == 'grey' || pFam == 'greys')) return true;
    if (famKey == 'black' && (pFam == 'black' || pFam == 'black-white')) return true;
    if (famKey == 'white' && (pFam == 'white' || pFam == 'black-white')) return true;
    return pFam == famKey;
  }

  List<Product> get _filteredProducts {
    final tabPool = _tabItems;
    final q = _query.trim().toLowerCase();
    return tabPool.where((p) {
      if (!p.hasValidImage || p.isPlaceholder) return false;
      if (!_matchesFamily(p, _selectedFamily)) return false;
      if (q.isNotEmpty) {
        final matchTitle = p.title.toLowerCase().contains(q);
        final matchCat = (p.category ?? '').toLowerCase().contains(q);
        final matchSlug = p.slug.toLowerCase().contains(q);
        if (!matchTitle && !matchCat && !matchSlug) return false;
      }
      return true;
    }).toList();
  }

  String get _headingLabel {
    if (_activeTab == 'all') return 'All Products';
    final found = _circleTabs.where((t) => t['key'] == _activeTab).firstOrNull;
    return found?['name'] ?? 'All Products';
  }

  void _openFilterSheet() {
    final pool = _tabItems;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0E0E11),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.68,
              maxChildSize: 0.9,
              minChildSize: 0.45,
              builder: (_, scrollController) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 12, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'FILTERS',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                              color: Colors.white,
                            ),
                          ),
                          Row(
                            children: [
                              if (_selectedFamily != 'all')
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _selectedFamily = 'all';
                                      _visibleCount = 24;
                                    });
                                    setSheetState(() {});
                                  },
                                  child: const Text(
                                    'Clear all',
                                    style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              IconButton(
                                icon: const Icon(LucideIcons.x, color: Colors.white, size: 20),
                                onPressed: () => Navigator.pop(ctx),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.all(20),
                        children: [
                          const Text(
                            'COLOURS',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                              color: Color(0xFFD4D4D4),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _buildColorOption(
                            label: 'All Colours',
                            count: pool.length,
                            isActive: _selectedFamily == 'all',
                            onTap: () {
                              setState(() {
                                _selectedFamily = 'all';
                                _visibleCount = 24;
                              });
                              setSheetState(() {});
                            },
                          ),
                          for (final f in _colorFamilies)
                            _buildColorOption(
                              label: f['label'] as String,
                              swatch: f['color'] as Color,
                              count: pool.where((p) => _matchesFamily(p, f['key'] as String)).length,
                              isActive: _selectedFamily == f['key'],
                              onTap: () {
                                setState(() {
                                  _selectedFamily = f['key'] as String;
                                  _visibleCount = 24;
                                });
                                setSheetState(() {});
                              },
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      child: SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            'SHOW ${_filteredProducts.length} RESULTS',
                            style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.8, fontSize: 12),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildColorOption({
    required String label,
    Color? swatch,
    required int count,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isActive ? AppColors.primary : const Color(0xFF525252),
                    ),
                  ),
                  child: isActive
                      ? Center(
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      : null,
                ),
                if (swatch != null) ...[
                  const SizedBox(width: 10),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: swatch,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                    ),
                  ),
                ],
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: isActive ? AppColors.primary : const Color(0xFFA3A3A3),
                  ),
                ),
              ],
            ),
            Text(
              '($count)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isActive ? AppColors.primary.withValues(alpha: 0.85) : const Color(0xFF737373),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredProducts;
    final visible = filtered.take(_visibleCount).toList();
    final activeFiltersCount = _selectedFamily != 'all' ? 1 : 0;

    return Scaffold(
      backgroundColor: const Color(0xFF020202),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(52),
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              const ShopfrontAppBar(),
              if (!widget.embedded)
                Positioned(
                  left: 4,
                  top: 2,
                  child: IconButton(
                    icon: const Icon(LucideIcons.arrowLeft, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
            ],
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadCatalog,
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // 1. Mobile Hero Banner (1125x1710)
            SliverToBoxAdapter(
              child: AspectRatio(
                aspectRatio: 1125 / 1710,
                child: Image.asset(
                  'assets/home/mobile/banners/Banna_Pro_Bold_Graffiti_Hero_1125x1710.webp',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceElevated),
                ),
              ),
            ),

            // 2. Shop all Header + Circle Category Bubbles
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 8),
                child: Column(
                  children: [
                    RichText(
                      textAlign: TextAlign.center,
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.7,
                          color: Colors.white,
                        ),
                        children: [
                          TextSpan(text: 'Shop '),
                          TextSpan(text: 'all', style: TextStyle(color: AppColors.primary)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Graffiti spray cans, caps and accessories',
                      style: TextStyle(fontSize: 12, color: Color(0xFFA3A3A3), fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 108,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _circleTabs.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 14),
                        itemBuilder: (context, idx) {
                          final tab = _circleTabs[idx];
                          final isSelected = _activeTab == tab['key'];
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _activeTab = isSelected ? 'all' : tab['key']!;
                                _visibleCount = 24;
                              });
                            },
                            child: Column(
                              children: [
                                Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected ? AppColors.primary : Colors.white.withValues(alpha: 0.14),
                                      width: 2,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Image.asset(
                                    tab['image']!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceElevated),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  tab['name']!.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                    color: isSelected ? AppColors.primary : const Color(0xFFA3A3A3),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Mobile Heading + Filter & Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _headingLabel,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.4,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${filtered.length} Results',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFA3A3A3),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        InkWell(
                          onTap: _openFilterSheet,
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            height: 38,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: activeFiltersCount > 0
                                  ? AppColors.primary.withValues(alpha: 0.15)
                                  : const Color(0xFF171717),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: activeFiltersCount > 0
                                    ? AppColors.primary
                                    : Colors.white.withValues(alpha: 0.15),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  LucideIcons.slidersHorizontal,
                                  size: 14,
                                  color: activeFiltersCount > 0 ? AppColors.primary : Colors.white,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Filters',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: activeFiltersCount > 0 ? AppColors.primary : Colors.white,
                                  ),
                                ),
                                if (activeFiltersCount > 0) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    width: 17,
                                    height: 17,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        '$activeFiltersCount',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            height: 38,
                            decoration: BoxDecoration(
                              color: const Color(0xFF141416),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                            ),
                            child: TextField(
                              controller: _searchController,
                              onChanged: (val) => setState(() => _query = val),
                              style: const TextStyle(color: Colors.white, fontSize: 12.5),
                              decoration: InputDecoration(
                                hintText: 'Search products...',
                                hintStyle: const TextStyle(color: Color(0xFF737373), fontSize: 12),
                                border: InputBorder.none,
                                prefixIcon: const Icon(LucideIcons.search, size: 14, color: Color(0xFF737373)),
                                suffixIcon: _query.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(LucideIcons.x, size: 14, color: Color(0xFFA3A3A3)),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => _query = '');
                                        },
                                      )
                                    : null,
                                contentPadding: const EdgeInsets.symmetric(vertical: 9),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 4. 2-Column Product Grid
            if (_isLoading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                ),
              )
            else if (visible.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Text(
                        'No items match your selected parameters.',
                        style: TextStyle(color: Color(0xFFA3A3A3), fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _activeTab = 'all';
                            _selectedFamily = 'all';
                            _query = '';
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
                        ),
                        child: const Text('CLEAR ALL FILTERS'),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.59,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, idx) {
                      final prod = visible[idx];
                      return ProductCardItem(
                        product: prod,
                        width: double.infinity,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ProductDetailScreen(product: prod)),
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
                    childCount: visible.length,
                  ),
                ),
              ),

            // 5. Load More Pagination
            if (!_isLoading && visible.length < filtered.length)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      Text(
                        'Showing ${visible.length} of ${filtered.length} products',
                        style: const TextStyle(fontSize: 12, color: Color(0xFFA3A3A3)),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => setState(() => _visibleCount += 24),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: 0.05),
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text(
                          'LOAD MORE PRODUCTS',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 28)),
            const SliverToBoxAdapter(child: ShopfrontFooter()),
          ],
        ),
      ),
    );
  }
}

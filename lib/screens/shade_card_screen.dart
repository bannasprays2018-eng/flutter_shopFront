import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/product.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/common/shopfront_bottom_nav.dart';
import '../widgets/common/shopfront_footer.dart';
import 'product_detail_screen.dart';
import 'search_screen.dart';

class ShadeColorFamily {
  final String key;
  final String label;
  final Color swatch;

  const ShadeColorFamily({
    required this.key,
    required this.label,
    required this.swatch,
  });
}

/// Exact order and swatch hexes from `banna-sprays/lib/data/shades.ts` (`COLOR_FAMILIES`).
const List<ShadeColorFamily> kShadeColorFamilies = [
  ShadeColorFamily(key: 'yellow', label: 'Yellow', swatch: Color(0xFFFFD400)),
  ShadeColorFamily(key: 'orange', label: 'Orange', swatch: Color(0xFFFF7A00)),
  ShadeColorFamily(key: 'red', label: 'Red', swatch: Color(0xFFFF1E1E)),
  ShadeColorFamily(key: 'pink', label: 'Pink', swatch: Color(0xFFFF1FA0)),
  ShadeColorFamily(key: 'purple', label: 'Purple', swatch: Color(0xFF7C2BFF)),
  ShadeColorFamily(key: 'violet', label: 'Violet', swatch: Color(0xFF4B0082)),
  ShadeColorFamily(key: 'blue', label: 'Blue', swatch: Color(0xFF0066FF)),
  ShadeColorFamily(key: 'green', label: 'Green', swatch: Color(0xFF0FA958)),
  ShadeColorFamily(key: 'brown', label: 'Brown', swatch: Color(0xFF9C5B3B)),
  ShadeColorFamily(key: 'grey', label: 'Grey', swatch: Color(0xFF8A8A8A)),
  ShadeColorFamily(key: 'black', label: 'Black', swatch: Color(0xFF0B0B0B)),
  ShadeColorFamily(key: 'white', label: 'White', swatch: Color(0xFFFFFFFF)),
];

class ShadeItem {
  final String id;
  final String variantId;
  final String code;
  final String name;
  final String hex;
  final String family;
  final String finish;
  final bool inStock;
  final double price;
  final Product product;

  const ShadeItem({
    required this.id,
    required this.variantId,
    required this.code,
    required this.name,
    required this.hex,
    required this.family,
    required this.finish,
    required this.inStock,
    required this.price,
    required this.product,
  });

  factory ShadeItem.fromProductMap(Map<String, dynamic> p, int idx) {
    final List<Map<String, dynamic>> variants = (p['variants'] is List)
        ? (p['variants'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
        : const [];

    Map<String, dynamic>? singleVariant;
    for (final v in variants) {
      final t = (v['title'] ?? v['name'] ?? '').toString().toLowerCase();
      if (t.contains('single') || !t.contains('pack')) {
        singleVariant = v;
        break;
      }
    }
    if (singleVariant == null && variants.isNotEmpty) {
      Map<String, dynamic>? lowest;
      double lowestPrice = double.infinity;
      for (final v in variants) {
        final vp = (v['price'] is num) ? (v['price'] as num).toDouble() : 0.0;
        if (vp > 0 && vp < lowestPrice) {
          lowestPrice = vp;
          lowest = v;
        }
      }
      singleVariant = lowest ?? variants.first;
    }

    double parsePrice(dynamic val) =>
        (val is num) ? val.toDouble() : double.tryParse(val?.toString() ?? '') ?? 0.0;

    final singlePrice =
        singleVariant != null ? parsePrice(singleVariant['price']) : 0.0;
    final prodPrice = parsePrice(p['price']);
    final effectivePrice = (singlePrice > 0 && singlePrice <= 500)
        ? singlePrice
        : (prodPrice > 0 && prodPrice <= 500 ? prodPrice : 349.0);

    final rawName = (p['title'] ?? p['name'] ?? 'Shade').toString();
    final lowerName = rawName.toLowerCase();
    var rawFamily = (p['color_family'] ??
            singleVariant?['color_family'] ??
            'grey')
        .toString()
        .trim()
        .toLowerCase();
    if (lowerName.contains('honey dark') ||
        lowerName.contains('honey light') ||
        lowerName.contains('red brown')) {
      rawFamily = 'brown';
    }

    final idStr = p['id']?.toString() ?? 'shade-$idx';
    final code = (p['product_code'] ??
            p['sku'] ??
            singleVariant?['sku'] ??
            'BN-${(idx + 1).toString().padLeft(3, '0')}')
        .toString();
    final hex = (p['accentHex'] ??
            singleVariant?['hex_code'] ??
            singleVariant?['hex'] ??
            '#CCCCCC')
        .toString();

    return ShadeItem(
      id: idStr,
      variantId: singleVariant?['id']?.toString() ?? '$idStr-default',
      code: code,
      name: rawName,
      hex: hex,
      family: rawFamily,
      finish: (p['finish'] ?? 'gloss').toString().trim().toLowerCase(),
      inStock: p['in_stock'] != false,
      price: effectivePrice,
      product: Product.fromJson(p),
    );
  }
}

Color parseShadeHex(String rawHex) {
  var hex = rawHex.trim().replaceFirst('#', '');
  if (hex.length == 3) {
    hex = hex.split('').map((c) => '$c$c').join();
  }
  if (hex.length == 6) {
    final parsed = int.tryParse('FF$hex', radix: 16);
    if (parsed != null) return Color(parsed);
  }
  if (hex.length == 8) {
    final parsed = int.tryParse(hex, radix: 16);
    if (parsed != null) return Color(parsed);
  }
  return const Color(0xFFCCCCCC);
}

String formatInrWhole(double amount) {
  final rounded = amount.round();
  final digits = rounded.toString();
  if (digits.length <= 3) return '₹$digits';
  final last3 = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '₹${parts.join(',')},$last3';
}

/// Mobile storefront Shade Card page matching `banna-sprays/app/graffiti/shade-card/page.tsx`
/// and `banna-sprays/components/graffiti/shade-card.tsx`.
class ShadeCardScreen extends StatefulWidget {
  final ApiClient? apiClient;

  const ShadeCardScreen({super.key, this.apiClient});

  @override
  State<ShadeCardScreen> createState() => _ShadeCardScreenState();
}

class _ShadeCardScreenState extends State<ShadeCardScreen> {
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String _selectedFamily = 'all';
  String _query = '';
  bool _isColoursOpen = true;
  List<ShadeItem> _shades = [];
  final Map<String, int> _qty = {};
  Set<String> _wishlistIds = {};

  @override
  void initState() {
    super.initState();
    _loadWishlist();
    _loadShades();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadWishlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ids = prefs.getStringList(AppConstants.keyWishlist) ?? const [];
      if (mounted) {
        setState(() => _wishlistIds = ids.toSet());
      }
    } catch (_) {}
  }

  Future<void> _toggleWishlist(String shadeId) async {
    final next = Set<String>.from(_wishlistIds);
    if (next.contains(shadeId)) {
      next.remove(shadeId);
    } else {
      next.add(shadeId);
    }
    setState(() => _wishlistIds = next);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(AppConstants.keyWishlist, next.toList());
    } catch (_) {}
  }

  Future<void> _loadShades() async {
    setState(() => _isLoading = true);
    try {
      final client = widget.apiClient ?? ApiClient();
      final res = await client.get(
        '${AppConstants.catalogProductsEndpoint}?category_slug=graffiti-series-sprays&limit=100',
      );

      final parsed = <ShadeItem>[];
      if (res is Map && res['data'] is List) {
        final rawList = res['data'] as List;
        for (int i = 0; i < rawList.length; i++) {
          final item = rawList[i];
          if (item is Map) {
            parsed.add(
              ShadeItem.fromProductMap(Map<String, dynamic>.from(item), i),
            );
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _shades = parsed;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  bool _matchesFamily(ShadeItem shade, String familyKey) {
    if (familyKey == 'all') return true;
    final pFamily = shade.family.toLowerCase().trim();
    if (familyKey == 'pink' &&
        (pFamily == 'pink' || pFamily == 'peaches-pinks')) {
      return true;
    }
    if (familyKey == 'grey' && (pFamily == 'grey' || pFamily == 'greys')) {
      return true;
    }
    if (familyKey == 'black' &&
        (pFamily == 'black' || pFamily == 'black-white')) {
      return true;
    }
    if (familyKey == 'white' &&
        (pFamily == 'white' || pFamily == 'black-white')) {
      return true;
    }
    return pFamily == familyKey;
  }

  List<ShadeItem> get _filteredShades {
    final q = _query.trim().toLowerCase();
    return _shades.where((s) {
      if (!_matchesFamily(s, _selectedFamily)) return false;
      if (q.isNotEmpty &&
          !s.name.toLowerCase().contains(q) &&
          !s.code.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();
  }

  int get _activeFiltersCount => _selectedFamily != 'all' ? 1 : 0;

  int get _selectedItemCount =>
      _qty.values.fold<int>(0, (sum, n) => sum + (n > 0 ? n : 0));

  double get _selectedTotal {
    double total = 0;
    for (final entry in _qty.entries) {
      if (entry.value <= 0) continue;
      final shade = _shades.where((s) => s.code == entry.key).firstOrNull;
      total += entry.value * (shade?.price ?? 349.0);
    }
    return total;
  }

  void _setShadeQty(String code, int n) {
    setState(() {
      if (n <= 0) {
        _qty.remove(code);
      } else {
        _qty[code] = n;
      }
    });
  }

  void _addAllPaletteToCart() {
    final count = _selectedItemCount;
    if (count == 0) return;
    setState(() => _qty.clear());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added $count shade(s) from Shade Card to cart'),
        backgroundColor: AppColors.surfaceElevated,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _selectedFamily = 'all';
      _query = '';
    });
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF020202),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: Color(0x26FFFFFF)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final filteredLen = _filteredShades.length;
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.72,
              maxChildSize: 0.85,
              minChildSize: 0.45,
              builder: (_, scrollController) {
                return Column(
                  children: [
                    // Drag Handle
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(top: 12, bottom: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),

                    // Drawer Header: FILTERS + badge + Clear all + X
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 12, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                'FILTERS',
                                style: GoogleFonts.bricolageGrotesque(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                  color: Colors.white,
                                ),
                              ),
                              if (_activeFiltersCount > 0) ...[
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
                                    '$_activeFiltersCount',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Row(
                            children: [
                              if (_activeFiltersCount > 0)
                                TextButton(
                                  onPressed: () {
                                    setState(() => _selectedFamily = 'all');
                                    setSheetState(() {});
                                  },
                                  child: const Text(
                                    'Clear all',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              InkWell(
                                onTap: () => Navigator.pop(ctx),
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.05),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.10),
                                    ),
                                  ),
                                  child: const Icon(
                                    LucideIcons.x,
                                    color: Color(0xFFA3A3A3),
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Divider(color: Colors.white.withValues(alpha: 0.10), height: 1),

                    // Scrollable COLOURS Filter List
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                        children: [
                          InkWell(
                            onTap: () => setSheetState(
                              () => _isColoursOpen = !_isColoursOpen,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'COLOURS',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.0,
                                    color: Color(0xFFD4D4D4),
                                  ),
                                ),
                                AnimatedRotation(
                                  turns: _isColoursOpen ? 0.5 : 0.0,
                                  duration: const Duration(milliseconds: 200),
                                  child: const Icon(
                                    LucideIcons.chevronDown,
                                    size: 15,
                                    color: Color(0xFFD4D4D4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_isColoursOpen) ...[
                            const SizedBox(height: 12),
                            _buildColourOption(
                              label: 'All Colours',
                              count: _shades.length,
                              isActive: _selectedFamily == 'all',
                              onTap: () {
                                setState(() => _selectedFamily = 'all');
                                setSheetState(() {});
                              },
                            ),
                            for (final fam in kShadeColorFamilies)
                              _buildColourOption(
                                label: fam.label,
                                swatch: fam.swatch,
                                count: _shades
                                    .where((s) => _matchesFamily(s, fam.key))
                                    .length,
                                isActive: _selectedFamily == fam.key,
                                onTap: () {
                                  setState(() => _selectedFamily = fam.key);
                                  setSheetState(() {});
                                },
                              ),
                          ],
                        ],
                      ),
                    ),

                    // Sticky Footer: Show N Results
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF020202),
                        border: Border(
                          top: BorderSide(
                            color: Colors.white.withValues(alpha: 0.10),
                          ),
                        ),
                      ),
                      child: SafeArea(
                        top: false,
                        child: SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'SHOW $filteredLen RESULTS',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.0,
                              ),
                            ),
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

  Widget _buildColourOption({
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
                      color: isActive
                          ? AppColors.primary
                          : const Color(0xFF404040),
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
                  const SizedBox(width: 12),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: swatch,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.20),
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 12),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isActive
                        ? AppColors.primary
                        : const Color(0xFFA3A3A3),
                  ),
                ),
              ],
            ),
            Text(
              '($count)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isActive
                    ? AppColors.primary.withValues(alpha: 0.80)
                    : const Color(0xFF737373),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredShades;
    final screenW = MediaQuery.sizeOf(context).width;
    final tileWidth = math.max(120.0, (screenW - 32 - 14) / 2);
    final tileAspectRatio = tileWidth / (tileWidth + 114);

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
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _loadShades,
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // 1. Mobile Hero Banner Section (1125x1710)
                SliverToBoxAdapter(
                  child: AspectRatio(
                    aspectRatio: 1125 / 1710,
                    child: Image.asset(
                      'assets/home/mobile/banners/Banna_Order_By_Shade_Card_1125x1710.webp',
                      fit: BoxFit.cover,
                      width: double.infinity,
                      errorBuilder: (_, __, ___) =>
                          Container(color: AppColors.surfaceElevated),
                    ),
                  ),
                ),

                // 2. Mobile Controls Bar: ORDER BY SHADE CARD + (count) + Filters & Search
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'ORDER BY SHADE CARD',
                                style: GoogleFonts.bricolageGrotesque(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.4,
                                  color: Colors.white,
                                ),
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
                                height: 36,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: _activeFiltersCount > 0
                                      ? AppColors.primary.withValues(alpha: 0.15)
                                      : const Color(0xCC171717),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: _activeFiltersCount > 0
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
                                      color: _activeFiltersCount > 0
                                          ? AppColors.primary
                                          : Colors.white,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Filters',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: _activeFiltersCount > 0
                                            ? AppColors.primary
                                            : Colors.white,
                                      ),
                                    ),
                                    if (_activeFiltersCount > 0) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        width: 16,
                                        height: 16,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            '$_activeFiltersCount',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.white,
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
                                height: 36,
                                decoration: BoxDecoration(
                                  color: const Color(0x99171717),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.10),
                                  ),
                                ),
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: (v) => setState(() => _query = v),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Search shade name...',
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
                                    suffixIcon: _query.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(
                                              LucideIcons.x,
                                              size: 13,
                                              color: Color(0xFFA3A3A3),
                                            ),
                                            onPressed: () {
                                              _searchController.clear();
                                              setState(() => _query = '');
                                            },
                                          )
                                        : null,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 8,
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
                ),

                // 3. 2-Column Colour Swatch Shade Grid
                if (_isLoading)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 64),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  )
                else if (filtered.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 56,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF020202),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.05),
                          ),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'No shades match your selected filters.',
                              style: TextStyle(
                                color: Color(0xFFA3A3A3),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton(
                              onPressed: _clearAllFilters,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.10),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'CLEAR FILTERS',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: tileAspectRatio,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, idx) {
                          final shade = filtered[idx];
                          final q = _qty[shade.code] ?? 0;
                          return _ShadeTile(
                            shade: shade,
                            qty: q,
                            isFavorited: _wishlistIds.contains(shade.id),
                            onToggleFavorite: () => _toggleWishlist(shade.id),
                            onQtyChanged: (next) =>
                                _setShadeQty(shade.code, next),
                            onTapShade: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(
                                    product: shade.product,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        childCount: filtered.length,
                      ),
                    ),
                  ),

                SliverToBoxAdapter(
                  child: SizedBox(height: _selectedItemCount > 0 ? 96 : 32),
                ),
                const SliverToBoxAdapter(child: ShopfrontFooter()),
              ],
            ),
          ),

          // 4. Floating Bottom Palette Checkout Bar
          if (_selectedItemCount > 0)
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: _FloatingPaletteBar(
                itemCount: _selectedItemCount,
                total: _selectedTotal,
                onAddAll: _addAllPaletteToCart,
                onClear: () => setState(() => _qty.clear()),
              ),
            ),
        ],
      ),
      bottomNavigationBar: ShopfrontBottomNav(
        currentIndex: 1,
        activeRoute: '/graffiti/shade-card',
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

class _ShadeTile extends StatelessWidget {
  final ShadeItem shade;
  final int qty;
  final bool isFavorited;
  final VoidCallback onToggleFavorite;
  final ValueChanged<int> onQtyChanged;
  final VoidCallback onTapShade;

  const _ShadeTile({
    required this.shade,
    required this.qty,
    required this.isFavorited,
    required this.onToggleFavorite,
    required this.onQtyChanged,
    required this.onTapShade,
  });

  @override
  Widget build(BuildContext context) {
    final swatchColor = parseShadeHex(shade.hex);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF020202),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: qty > 0
              ? AppColors.primary
              : Colors.white.withValues(alpha: 0.05),
        ),
        boxShadow: qty > 0
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.20),
                  blurRadius: 15,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Square Colour Swatch
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  onTap: onTapShade,
                  child: Container(color: swatchColor),
                ),

                // Finish Badge (Top-Left, hidden when gloss)
                if (shade.finish != 'gloss' && shade.finish.isNotEmpty)
                  Positioned(
                    left: 8,
                    top: 8,
                    child: IgnorePointer(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.70),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.10),
                          ),
                        ),
                        child: Text(
                          shade.finish == 'hightemp'
                              ? 'HIGH-TEMP'
                              : shade.finish.toUpperCase(),
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                            color: Colors.white.withValues(alpha: 0.90),
                          ),
                        ),
                      ),
                    ),
                  ),

                // Wishlist Heart Button (Top-Right)
                Positioned(
                  right: 8,
                  top: 8,
                  child: InkWell(
                    onTap: onToggleFavorite,
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.40),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                      ),
                      child: Icon(
                        LucideIcons.heart,
                        size: 14,
                        color: isFavorited ? AppColors.primary : Colors.white,
                      ),
                    ),
                  ),
                ),

                // Selected Quantity Badge (Bottom-Right)
                if (qty > 0)
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 24,
                        minHeight: 24,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '$qty',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Details Container: Name, Price, Add to Cart / Stepper
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: onTapShade,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shade.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatInrWhole(shade.price),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!shade.inStock)
                    Container(
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            LucideIcons.bell,
                            size: 13,
                            color: Color(0xFF737373),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Notify me',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF737373),
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (qty == 0)
                    SizedBox(
                      height: 34,
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => onQtyChanged(1),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF97316),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(LucideIcons.shoppingCart, size: 13.5),
                        label: const Text(
                          'Add to Cart',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    )
                  else
                    _ShadeStepper(qty: qty, onQtyChanged: onQtyChanged),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShadeStepper extends StatelessWidget {
  final int qty;
  final ValueChanged<int> onQtyChanged;

  const _ShadeStepper({
    required this.qty,
    required this.onQtyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.60)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () => onQtyChanged(qty - 1),
            borderRadius: BorderRadius.circular(6),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                '−',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          Text(
            '$qty',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          InkWell(
            onTap: () => onQtyChanged(qty + 1),
            borderRadius: BorderRadius.circular(6),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                '+',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingPaletteBar extends StatelessWidget {
  final int itemCount;
  final double total;
  final VoidCallback onAddAll;
  final VoidCallback onClear;

  const _FloatingPaletteBar({
    required this.itemCount,
    required this.total,
    required this.onAddAll,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xF2020202),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.85),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$itemCount',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$itemCount SHADES SELECTED',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  formatInrWhole(total),
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 12,
                    color: const Color(0xFFA3A3A3),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: onAddAll,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(LucideIcons.shoppingCart, size: 14),
            label: const Text(
              'ADD TO CART',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(width: 6),
          TextButton(
            onPressed: onClear,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Clear',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFFA3A3A3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

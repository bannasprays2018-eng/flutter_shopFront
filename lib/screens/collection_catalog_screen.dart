import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/product.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/common/shopfront_footer.dart';
import '../widgets/home/product_card_item.dart';
import 'product_detail_screen.dart';

/// Reusable category / collection storefront grid screen for drawer routes
/// (`/automotive`, `/metal-protect`, `/heat-resistant`, `/metallic-range`, etc.).
class CollectionCatalogScreen extends StatefulWidget {
  final String title;
  final String subtitle;
  final String categorySlug;
  final String? fallbackKeyword;
  final ApiClient? apiClient;

  const CollectionCatalogScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.categorySlug,
    this.fallbackKeyword,
    this.apiClient,
  });

  @override
  State<CollectionCatalogScreen> createState() =>
      _CollectionCatalogScreenState();
}

class _CollectionCatalogScreenState extends State<CollectionCatalogScreen> {
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String _query = '';
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final client = widget.apiClient ?? ApiClient();
      final res = await client.get(
        '${AppConstants.catalogProductsEndpoint}?category_slug=${widget.categorySlug}&limit=100',
      );
      List<Product> parsed = _parseProducts(res);

      // Optional fallback search when slug returns empty
      if (parsed.isEmpty &&
          widget.fallbackKeyword != null &&
          widget.fallbackKeyword!.isNotEmpty) {
        final searchRes = await client.get(
          '${AppConstants.catalogProductsEndpoint}?search=${Uri.encodeComponent(widget.fallbackKeyword!)}&limit=60',
        );
        parsed = _parseProducts(searchRes);
      }

      if (!mounted) return;
      setState(() {
        _products = parsed;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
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

  List<Product> get _filteredProducts {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _products;
    return _products.where((p) {
      return p.title.toLowerCase().contains(q) ||
          (p.category ?? '').toLowerCase().contains(q) ||
          p.slug.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredProducts;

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
        onRefresh: _loadProducts,
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFFA3A3A3),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFF141416),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.10),
                              ),
                            ),
                            child: TextField(
                              controller: _searchController,
                              onChanged: (val) => setState(() => _query = val),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Filter ${widget.title}...',
                                hintStyle: const TextStyle(
                                  color: Color(0xFF737373),
                                  fontSize: 12.5,
                                ),
                                border: InputBorder.none,
                                prefixIcon: const Icon(
                                  LucideIcons.search,
                                  size: 15,
                                  color: Color(0xFF737373),
                                ),
                                suffixIcon: _query.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(
                                          LucideIcons.x,
                                          size: 14,
                                          color: Color(0xFFA3A3A3),
                                        ),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => _query = '');
                                        },
                                      )
                                    : null,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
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
                  ],
                ),
              ),
            ),
            if (_isLoading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 64),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                ),
              )
            else if (filtered.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 64, horizontal: 24),
                  child: Center(
                    child: Text(
                      'No products found in this collection.',
                      style: TextStyle(color: Color(0xFFA3A3A3), fontSize: 13),
                    ),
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
                      final prod = filtered[idx];
                      return ProductCardItem(
                        product: prod,
                        width: double.infinity,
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
                    childCount: filtered.length,
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            const SliverToBoxAdapter(child: ShopfrontFooter()),
          ],
        ),
      ),
    );
  }
}

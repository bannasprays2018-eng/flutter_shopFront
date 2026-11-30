import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/api_client.dart';
import '../../models/product.dart';
import 'pdp_data.dart';
import 'pdp_related_carousel.dart';

class PdpCarBrandDropdown extends StatefulWidget {
  final void Function(Product product) onAddToCart;

  const PdpCarBrandDropdown({super.key, required this.onAddToCart});

  @override
  State<PdpCarBrandDropdown> createState() => _PdpCarBrandDropdownState();
}

class _PdpCarBrandDropdownState extends State<PdpCarBrandDropdown> {
  final ApiClient _apiClient = ApiClient();
  PdpCarBrandOption _selectedBrand = PdpData.carBrands.first;
  List<Product> _allAutoProducts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchAutoProducts();
  }

  Future<void> _fetchAutoProducts() async {
    try {
      final res = await _apiClient.get(
        '/web/catalog/products?category_slug=automotive-sprays&limit=100',
      );
      if (res['data'] is List && mounted) {
        setState(() {
          _allAutoProducts = (res['data'] as List)
              .map((e) => Product.fromJson(e as Map<String, dynamic>))
              .toList();
          _loading = false;
        });
        return;
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  List<Product> get _brandProducts {
    final matched = _allAutoProducts.where((p) {
      final t = p.title.toLowerCase();
      final s = p.slug.toLowerCase();
      final c = (p.category ?? '').toLowerCase();
      return _selectedBrand.keywords
          .any((kw) => t.contains(kw) || s.contains(kw) || c.contains(kw));
    }).toList();
    if (matched.isNotEmpty) return matched;
    return _allAutoProducts.take(10).toList();
  }

  @override
  Widget build(BuildContext context) {
    final products = _brandProducts;
    return Container(
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Choose your car brand to touch up',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFFD4D4D8),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF121215),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<PdpCarBrandOption>(
                value: _selectedBrand,
                isExpanded: true,
                dropdownColor: const Color(0xFF141416),
                icon: const Icon(LucideIcons.chevronDown,
                    size: 18, color: Color(0xFFA3A3A3)),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                items: PdpData.carBrands
                    .map((b) => DropdownMenuItem(
                          value: b,
                          child: Text(b.name),
                        ))
                    .toList(),
                onChanged: (b) {
                  if (b == null) return;
                  setState(() => _selectedBrand = b);
                },
              ),
            ),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (products.isNotEmpty)
            PdpRelatedCarousel(
              title: '${_selectedBrand.name} Shades',
              badgeText: '${products.length} finishes',
              products: products,
              onAddToCart: widget.onAddToCart,
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/api_client.dart';
import '../../models/product.dart';
import 'pdp_data.dart';
import 'pdp_related_carousel.dart';

class PdpFinishDropdown extends StatefulWidget {
  final ProductPdpType pdpType;
  final void Function(Product product) onAddToCart;

  const PdpFinishDropdown({
    super.key,
    required this.pdpType,
    required this.onAddToCart,
  });

  @override
  State<PdpFinishDropdown> createState() => _PdpFinishDropdownState();
}

class _PdpFinishDropdownState extends State<PdpFinishDropdown> {
  final ApiClient _apiClient = ApiClient();
  late List<PdpFinishOption> _options;
  late PdpFinishOption _selected;
  List<Product> _finishProducts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _options = PdpData.finishOptionsFor(widget.pdpType);
    _selected = _options.first;
    _fetchFinishProducts(_selected.categorySlug);
  }

  Future<void> _fetchFinishProducts(String categorySlug) async {
    setState(() => _loading = true);
    try {
      final res = await _apiClient.get(
        '/web/catalog/products?category_slug=$categorySlug&limit=20',
      );
      if (res['data'] is List && mounted) {
        setState(() {
          _finishProducts = (res['data'] as List)
              .map((e) => Product.fromJson(e as Map<String, dynamic>))
              .toList();
          _loading = false;
        });
        return;
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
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
            'Other Finishes',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.white,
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
              child: DropdownButton<PdpFinishOption>(
                value: _selected,
                isExpanded: true,
                dropdownColor: const Color(0xFF141416),
                icon: const Icon(LucideIcons.chevronDown,
                    size: 18, color: Color(0xFFA3A3A3)),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                items: _options
                    .map((opt) => DropdownMenuItem(
                          value: opt,
                          child: Text(opt.label),
                        ))
                    .toList(),
                onChanged: (opt) {
                  if (opt == null || opt.id == _selected.id) return;
                  setState(() => _selected = opt);
                  _fetchFinishProducts(opt.categorySlug);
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
          else if (_finishProducts.isNotEmpty)
            PdpRelatedCarousel(
              title: 'Finishes on ${_selected.label}',
              badgeText: '${_finishProducts.length} finishes',
              products: _finishProducts,
              onAddToCart: widget.onAddToCart,
            ),
        ],
      ),
    );
  }
}

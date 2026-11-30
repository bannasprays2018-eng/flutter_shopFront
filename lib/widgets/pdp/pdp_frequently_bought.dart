import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/constants.dart';
import '../../models/product.dart';

class PdpFrequentlyBought extends StatefulWidget {
  final Product mainProduct;
  final List<Product> extras;
  final ValueChanged<int> onBundleAdded;

  const PdpFrequentlyBought({
    super.key,
    required this.mainProduct,
    required this.extras,
    required this.onBundleAdded,
  });

  @override
  State<PdpFrequentlyBought> createState() => _PdpFrequentlyBoughtState();
}

class _PdpFrequentlyBoughtState extends State<PdpFrequentlyBought> {
  final Set<int> _selectedExtras = {0, 1};

  @override
  Widget build(BuildContext context) {
    if (widget.extras.isEmpty) return const SizedBox.shrink();

    final extrasList = widget.extras.take(2).toList();
    double total = widget.mainProduct.price;
    int count = 1;
    for (int i = 0; i < extrasList.length; i++) {
      if (_selectedExtras.contains(i)) {
        total += extrasList[i].price;
        count++;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0E0E11),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Frequently Bought Together',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white),
            ),
            const SizedBox(height: 12),
            _bundleRow(
              image: widget.mainProduct.primaryImage,
              title: '${widget.mainProduct.title} (This item)',
              price: widget.mainProduct.price,
              checked: true,
              locked: true,
            ),
            for (int i = 0; i < extrasList.length; i++) ...[
              const SizedBox(height: 8),
              _bundleRow(
                image: extrasList[i].primaryImage,
                title: extrasList[i].title,
                price: extrasList[i].price,
                checked: _selectedExtras.contains(i),
                onToggle: () {
                  setState(() {
                    if (_selectedExtras.contains(i)) {
                      _selectedExtras.remove(i);
                    } else {
                      _selectedExtras.add(i);
                    }
                  });
                },
              ),
            ],
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Bundle Total', style: TextStyle(fontSize: 11, color: Color(0xFFA3A3A3))),
                    Text('₹${total.round()}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
                  ],
                ),
                ElevatedButton(
                  onPressed: () => widget.onBundleAdded(count),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                  ),
                  child: Text('ADD $count TO CART', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _bundleRow({
    required String? image,
    required String title,
    required double price,
    required bool checked,
    bool locked = false,
    VoidCallback? onToggle,
  }) {
    return InkWell(
      onTap: locked ? null : onToggle,
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: checked ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: checked ? AppColors.primary : const Color(0xFF525252)),
            ),
            child: checked ? const Icon(LucideIcons.check, size: 13, color: Colors.white) : null,
          ),
          const SizedBox(width: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 40,
              height: 40,
              color: const Color(0xFF171717),
              child: image != null ? Image.network(image, fit: BoxFit.cover) : const Icon(LucideIcons.sprayCan, size: 16, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ),
          const SizedBox(width: 8),
          Text('₹${price.round()}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white)),
        ],
      ),
    );
  }
}

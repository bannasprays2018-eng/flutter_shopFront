import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../models/product.dart';
import '../../widgets/pdp/pdp_data.dart';
import '../../widgets/pdp/pdp_shell.dart';

mixin PdpActionsMixin<T extends StatefulWidget> on State<T> {
  int selectedVariantIdx = 0;
  int quantity = 1;
  bool isWishlisted = false;

  Product get currentProduct;

  ProductVariant? get activeVariant {
    if (currentProduct.variants.isEmpty) return null;
    if (selectedVariantIdx < 0 ||
        selectedVariantIdx >= currentProduct.variants.length) {
      return currentProduct.variants.first;
    }
    return currentProduct.variants[selectedVariantIdx];
  }

  void showAddedSnackbar(String title, [int qty = 1]) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added $qty × $title to cart'),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void handleAddToCart() {
    showAddedSnackbar(currentProduct.title, quantity);
  }

  void handleBuyNow() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Proceeding to checkout with ${currentProduct.title}'),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void handleAddAddon(PdpAddonItem item) {
    showAddedSnackbar(item.title, 1);
  }

  void handleToggleWishlist() {
    setState(() => isWishlisted = !isWishlisted);
  }

  Widget buildPdpScaffold(List<Widget> sections, {ProductVariant? variantOverride}) {
    return PdpPageShell(
      product: currentProduct,
      selectedVariant: variantOverride ?? activeVariant,
      quantity: quantity,
      onQuantityChanged: (q) => setState(() => quantity = q),
      onAddToCart: handleAddToCart,
      onBuyNow: handleBuyNow,
      isWishlisted: isWishlisted,
      onToggleWishlist: handleToggleWishlist,
      sections: sections,
    );
  }
}

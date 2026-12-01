import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wishlist_provider.dart';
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

  WishlistProvider? _maybeWishlist() {
    try {
      return Provider.of<WishlistProvider>(context);
    } catch (_) {
      return null;
    }
  }

  bool _isUserAuthenticated() {
    try {
      return Provider.of<AuthProvider>(context, listen: false).isAuthenticated;
    } catch (_) {
      return false;
    }
  }

  void handleToggleWishlist() {
    final wishlist = _maybeWishlist();
    if (wishlist != null && currentProduct.id.isNotEmpty) {
      wishlist.toggle(
        currentProduct.id,
        isAuthenticated: _isUserAuthenticated(),
        product: currentProduct,
      );
      return;
    }
    setState(() => isWishlisted = !isWishlisted);
  }

  Widget buildPdpScaffold(List<Widget> sections, {ProductVariant? variantOverride}) {
    final wishlist = _maybeWishlist();
    final bool wishlisted =
        wishlist != null ? wishlist.contains(currentProduct.id) : isWishlisted;
    return PdpPageShell(
      product: currentProduct,
      selectedVariant: variantOverride ?? activeVariant,
      quantity: quantity,
      onQuantityChanged: (q) => setState(() => quantity = q),
      onAddToCart: handleAddToCart,
      onBuyNow: handleBuyNow,
      isWishlisted: wishlisted,
      onToggleWishlist: handleToggleWishlist,
      sections: sections,
    );
  }
}

import 'package:flutter/material.dart';

class AppColors {
  // Banna mobile storefront dark-mode design system
  static const Color background = Color(0xFF000000);
  static const Color surface = Color(0xFF121212);
  static const Color surfaceElevated = Color(0xFF1A1A1A);
  static const Color surfaceLight = Color(0xFF242424);

  // Banna Signature Accent Red/Orange
  static const Color primary = Color(0xFFFF3B1F);
  static const Color primaryHover = Color(0xFFE0341A);
  static const Color primarySubtle = Color(0x33FF3B1F);

  // Borders & Dividers
  static const Color border = Color(0x1FFFFFFF); // white/12
  static const Color borderLight = Color(0x33FFFFFF); // white/20
  static const Color borderBright = Color(0x80FFFFFF); // white/50

  // Typography
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA3A3A3);
  static const Color textMuted = Color(0xFF737373);

  // Accents & Signals
  static const Color discountGreen = Color(0xFF22C55E);
  static const Color starGold = Color(0xFFFBBF24);
  static const Color errorRed = Color(0xFFEF4444);
}

class AppConstants {
  // Live backend endpoint (matches banna-sprays/.env NEXT_PUBLIC_API_URL)
  static const String baseApiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://server-app-34hxg.ondigitalocean.app',
  );

  // Endpoints
  static const String requestOtpEndpoint = '/web/auth/request-otp';
  static const String verifyOtpEndpoint = '/web/auth/verify-otp';
  static const String catalogProductsEndpoint = '/web/catalog/products';
  static const String catalogBestsellersEndpoint = '/web/catalog/bestsellers';
  static const String catalogCouponsEndpoint = '/web/catalog/coupons';
  static const String homeConfigEndpoint = '/webUser/pages/home';
  static const String categoriesEndpoint = '/web/catalog/categories';
  static const String carBrandsEndpoint = '/web/catalog/car-brands';

  // Cache & Storage Keys
  static const String keyAccessToken = 'banna_access_token';
  static const String keyRefreshToken = 'banna_refresh_token';
  static const String keyUserData = 'banna_user_data';
  static const String keyWishlist = 'banna_wishlist_ids';
  static const String keyOffersButtonYPct = 'banna_offers_button_y_pct';
}

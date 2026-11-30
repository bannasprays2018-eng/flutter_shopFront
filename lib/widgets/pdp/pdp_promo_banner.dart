import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../models/product.dart';

class PdpPromoBanner extends StatelessWidget {
  final ProductPdpType pdpType;
  final String? productSlug;

  const PdpPromoBanner({
    super.key,
    required this.pdpType,
    this.productSlug,
  });

  String get _assetPath {
    final slug = (productSlug ?? '').toLowerCase();
    if (pdpType == ProductPdpType.wood && slug.contains('sanding-sealer')) {
      return 'assets/home/mobile/banners/Banna_Sanding_Sealer_Hero_1125x1710.webp';
    }
    switch (pdpType) {
      case ProductPdpType.wood:
        return 'assets/home/mobile/hero/Banna_Wood_Polish_Hero_1125x1710.webp';
      case ProductPdpType.metallic:
        return 'assets/home/mobile/hero/Krayon_Chrome_1125x1710.webp';
      case ProductPdpType.fluorescent:
        return 'assets/home/mobile/hero/Krayon_Fluorescent_Hero_1125x1710.webp';
      case ProductPdpType.heatResistant:
        return 'assets/home/mobile/hero/Krayon_Heat_Resistant_Hero_1125x1710.webp';
      case ProductPdpType.diy:
        return 'assets/home/mobile/hero/Krayon_DIY_Hero_1125x1710.webp';
      case ProductPdpType.antiRust:
        return 'assets/home/mobile/hero/TS50_Anti_Rust_Hero_1125x1710.webp';
      case ProductPdpType.automotive:
        return 'assets/home/mobile/banners/Banna_Automotive_Built_for_Speed_1125x1710.webp';
      case ProductPdpType.lacquer:
        return 'assets/home/mobile/banners/Banna_Premium_Lacquer_Hero_1125x1710.webp';
      case ProductPdpType.preCoat:
        return 'assets/home/mobile/banners/Banna_Primer_Hero_1125x1710.webp';
      case ProductPdpType.merchandise:
        return 'assets/home/mobile/hero/Desi_Flow_Buy_Now_1125x1710.webp';
      case ProductPdpType.caps:
        return 'assets/home/mobile/banners/Banna_Caps_Collection_1125x1710.webp';
      case ProductPdpType.gloves:
        return 'assets/home/mobile/banners/Desi_Flow_V2_Gloves_Hero_1125x1710.webp';
      case ProductPdpType.declogger:
        return 'assets/home/mobile/banners/Banna_Declogger_Hero_1125x1710.webp';
      case ProductPdpType.graffiti:
        return 'assets/home/mobile/banners/Banna_Pro_Bold_Graffiti_Hero_1125x1710.webp';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1125 / 1710,
      child: Image.asset(
        _assetPath,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceElevated),
      ),
    );
  }
}

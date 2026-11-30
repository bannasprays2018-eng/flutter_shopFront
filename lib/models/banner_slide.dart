class BannerSlide {
  final String image;
  final String? mobileImage;
  final String? title;
  final String? subtitle;
  final String? ctaLink;

  BannerSlide({
    required this.image,
    this.mobileImage,
    this.title,
    this.subtitle,
    this.ctaLink,
  });

  static const Map<String, String> _mobileHeroImageMap = {
    '/graffiti/shop?tab=merchandise': 'assets/home/mobile/hero/Desi_Flow_Buy_Now_1125x1710.webp',
    '/metallic-range': 'assets/home/mobile/hero/Krayon_Chrome_1125x1710.webp',
    '/metal-protect': 'assets/home/mobile/hero/TS50_Anti_Rust_Hero_1125x1710.webp',
    '/automotive': 'assets/home/mobile/banners/Banna_Automotive_Built_for_Speed_1125x1710.webp',
    '/fluorescent-sprays': 'assets/home/mobile/hero/Krayon_Fluorescent_Hero_1125x1710.webp',
    '/all-diy-sprays': 'assets/home/mobile/hero/Krayon_DIY_Hero_1125x1710.webp',
    '/krayon-diy-sprays': 'assets/home/mobile/hero/Krayon_DIY_Hero_1125x1710.webp',
    '/wood-care': 'assets/home/mobile/hero/Banna_Wood_Polish_Hero_1125x1710.webp',
    '/need/restore-wood': 'assets/home/mobile/hero/Banna_Wood_Polish_Hero_1125x1710.webp',
    '/graffiti/shop': 'assets/home/mobile/banners/Banna_Pro_Bold_Graffiti_Hero_1125x1710.webp',
    '/graffiti/collections': 'assets/home/mobile/banners/Banna_Pro_Bold_Graffiti_Hero_1125x1710.webp',
    '/graffiti/shade-card': 'assets/home/mobile/banners/Banna_Order_By_Shade_Card_1125x1710.webp',
    '/heat-resistant': 'assets/home/mobile/hero/Krayon_Heat_Resistant_Hero_1125x1710.webp',
  };

  /// Resolves a web `/home/mobile/...` path to the bundled Flutter asset path
  /// or keeps remote URLs intact.
  static String normalizeMediaPath(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('/home/')) {
      return 'assets$trimmed';
    }
    return trimmed;
  }

  String get resolvedMobileImage {
    if (mobileImage != null && mobileImage!.trim().isNotEmpty) {
      return normalizeMediaPath(mobileImage!);
    }
    final link = (ctaLink ?? '').trim();
    if (link.isNotEmpty && _mobileHeroImageMap.containsKey(link)) {
      return _mobileHeroImageMap[link]!;
    }
    return normalizeMediaPath(image);
  }

  factory BannerSlide.fromJson(Map<String, dynamic> json) {
    return BannerSlide(
      image: json['image']?.toString() ?? json['bgImage']?.toString() ?? '',
      mobileImage: json['mobileImage']?.toString() ?? json['mobile_image']?.toString(),
      title: json['title']?.toString(),
      subtitle: json['subtitle']?.toString(),
      ctaLink: json['ctaLink']?.toString() ?? json['link']?.toString() ?? json['url']?.toString(),
    );
  }
}

class CatalogCategory {
  final String id;
  final String name;
  final String slug;
  final String? parentId;

  const CatalogCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.parentId,
  });

  factory CatalogCategory.fromJson(Map<String, dynamic> json) {
    return CatalogCategory(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      parentId: json['parent_id']?.toString(),
    );
  }
}

class UserModel {
  final String id;
  final String? name;
  final String phone;
  final String? email;

  UserModel({
    required this.id,
    this.name,
    required this.phone,
    this.email,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString(),
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
  };
}

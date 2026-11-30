class ProductVariant {
  final String id;
  final String label;
  final double price;
  final double? compareAt;
  final bool inStock;
  final String? hexCode;
  final String? imageUrl;

  const ProductVariant({
    required this.id,
    required this.label,
    required this.price,
    this.compareAt,
    this.inStock = true,
    this.hexCode,
    this.imageUrl,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json, double fallbackPrice) {
    final double p = (json['price'] is num)
        ? (json['price'] as num).toDouble()
        : fallbackPrice;
    final double? c = (json['compareAt'] is num)
        ? (json['compareAt'] as num).toDouble()
        : (json['compare_at_price'] is num)
            ? (json['compare_at_price'] as num).toDouble()
            : null;
    final String lbl = (json['label'] ?? json['title'] ?? json['name'] ?? json['size'] ?? '440ml').toString();
    final bool stock = json['in_stock'] != false && json['stock']?.toString().toLowerCase() != 'out';

    return ProductVariant(
      id: json['id']?.toString() ?? lbl,
      label: lbl,
      price: p,
      compareAt: c,
      inStock: stock,
      hexCode: json['hex_code']?.toString() ?? json['hex']?.toString(),
      imageUrl: json['image_url']?.toString(),
    );
  }
}

enum ProductPdpType {
  graffiti,
  diy,
  metallic,
  fluorescent,
  heatResistant,
  antiRust,
  automotive,
  preCoat,
  lacquer,
  wood,
  caps,
  gloves,
  declogger,
  merchandise,
}

class Product {
  final String id;
  final String title;
  final String slug;
  final double price;
  final double? compareAt;
  final String? primaryImage;
  final List<String> images;
  final String? category;
  final String? categorySlug;
  final List<String> categories;
  final String? world;
  final String? colorFamily;
  final String? description;
  final String? finish;
  final String? accentHex;
  final double rating;
  final int reviewCount;
  final bool inStock;
  final List<ProductVariant> variants;
  final List<String> benefits;
  final List<String> surfaces;

  Product({
    required this.id,
    required this.title,
    required this.slug,
    required this.price,
    this.compareAt,
    this.primaryImage,
    this.images = const [],
    this.category,
    this.categorySlug,
    this.categories = const [],
    this.world,
    this.colorFamily,
    this.description,
    this.finish,
    this.accentHex,
    this.rating = 4.8,
    this.reviewCount = 24,
    this.inStock = true,
    this.variants = const [],
    this.benefits = const [],
    this.surfaces = const [],
  });

  int get discountPercentage {
    if (compareAt == null || compareAt! <= price) return 0;
    return (((compareAt! - price) / compareAt!) * 100).round();
  }

  bool get isPlaceholder =>
      (description ?? '').toLowerCase().contains('placeholder for migrated dukan');

  bool get hasValidImage =>
      primaryImage != null && primaryImage!.trim().isNotEmpty;

  /// Mirrors banna-sprays/components/product/buy-panel.tsx & product-detail.tsx routing
  ProductPdpType get pdpType {
    final s = slug.toLowerCase();
    final t = title.toLowerCase();
    final c = (category ?? '').toLowerCase();
    final cs = (categorySlug ?? '').toLowerCase();
    final allCats = categories.map((e) => e.toLowerCase()).join(' ');

    if (s.contains('declogger') || t.contains('declogger') || c.contains('declogger') || cs.contains('declogger')) {
      return ProductPdpType.declogger;
    }
    if (s.contains('glove') || t.contains('glove') || c.contains('glove') || cs.contains('glove')) {
      return ProductPdpType.gloves;
    }
    if (cs.contains('cap') || s.contains('-cap') || s.contains('nightquill') || s.contains('81-cap') || t.contains(' cap') || t.contains('nozzle') || c.contains('cap') || allCats.contains('cap')) {
      return ProductPdpType.caps;
    }
    if (cs.contains('merch') || c.contains('merch') || c.contains('apparel') || s.contains('t-shirt') || s.contains('hoodie') || t.contains('t-shirt') || t.contains('hoodie')) {
      return ProductPdpType.merchandise;
    }
    if (c.contains('metal protection') || cs.contains('metal-protection') || cs.contains('anti-rust') || s.contains('anti-rust') || s.contains('ts-50') || t.contains('ts 50') || t.contains('ts-50') || t.contains('anti rust') || allCats.contains('metal-protection') || allCats.contains('anti-rust')) {
      return ProductPdpType.antiRust;
    }
    if (s.contains('heat-resistant') || t.contains('heat resistant') || t.contains('high heat') || cs.contains('heat') || c.contains('heat')) {
      return ProductPdpType.heatResistant;
    }
    if (s.contains('fluorescent') || t.contains('fluorescent') || cs.contains('fluorescent') || c.contains('fluorescent')) {
      return ProductPdpType.fluorescent;
    }
    if (s.contains('metallic') || t.contains('metallic') || s.contains('chrome-stainless') || s.contains('gold-finish') || s.contains('brass-gold') || cs.contains('metallic') || c.contains('metallic')) {
      return ProductPdpType.metallic;
    }
    if (cs == 'pre-coat' || cs.contains('primer') || s.contains('primer') || s.contains('pre-coat') || t.contains('primer') || c.contains('pre-coat')) {
      return ProductPdpType.preCoat;
    }
    if (cs == 'lacquer' || s.contains('lacquer') || t.contains('lacquer') || c.contains('lacquer')) {
      return ProductPdpType.lacquer;
    }
    if (cs.contains('wood') || c.contains('wood') || s.contains('wood') || s == 'sanding-sealer-base-coat-for-polish' || t.contains('wood') || t.contains('teak') || t.contains('walnut') || t.contains('rosewood')) {
      return ProductPdpType.wood;
    }
    if (cs.contains('auto') || c.contains('auto') || s.contains('automotive') || t.contains('automotive') || s.contains('spray-paint-for-') || t.contains('maruti') || t.contains('hyundai') || t.contains('tata') || t.contains('mahindra') || t.contains('honda') || t.contains('toyota') || t.contains('ford') || t.contains('chevrolet')) {
      return ProductPdpType.automotive;
    }
    if (cs.contains('diy') || c.contains('diy') || t.contains('krayon') || s.contains('krayon')) {
      return ProductPdpType.diy;
    }
    return ProductPdpType.graffiti;
  }

  bool matchesCategory(String targetSlug, String targetName) {
    final sLower = targetSlug.trim().toLowerCase();
    final nLower = targetName.trim().toLowerCase();
    final cSlug = (categorySlug ?? '').trim().toLowerCase();
    final cName = (category ?? '').trim().toLowerCase();

    if (cSlug.isNotEmpty && cSlug == sLower) return true;
    if (cName.isNotEmpty && (cName == nLower || cName == sLower)) return true;

    for (final c in categories) {
      final val = c.trim().toLowerCase();
      if (val.isNotEmpty && (val == nLower || val == sLower)) return true;
    }
    return false;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final List<String> allImages = [];
    if (json['primary_image'] != null && json['primary_image'].toString().isNotEmpty) {
      allImages.add(json['primary_image'].toString());
    }
    if (json['images'] is List) {
      for (final item in json['images'] as List) {
        if (item is Map && item['image_url'] != null) {
          final url = item['image_url'].toString();
          if (url.isNotEmpty && !allImages.contains(url)) allImages.add(url);
        }
      }
    }
    if (json['media'] is List) {
      for (final item in json['media'] as List) {
        if (item != null && item.toString().startsWith('http')) {
          final url = item.toString();
          if (!allImages.contains(url)) allImages.add(url);
        }
      }
    }

    final String? img = allImages.isNotEmpty ? allImages.first : null;
    final double priceVal = (json['price'] is num) ? (json['price'] as num).toDouble() : 149.0;
    final double? compareVal = (json['compareAt'] is num)
        ? (json['compareAt'] as num).toDouble()
        : (json['compare_at_price'] is num)
            ? (json['compare_at_price'] as num).toDouble()
            : null;

    final double ratVal = (json['rating'] is num) ? (json['rating'] as num).toDouble() : 4.8;
    final int revCount = (json['reviewCount'] is num) ? (json['reviewCount'] as num).toInt() : 24;

    final List<String> cats = [];
    if (json['categories'] is List) {
      for (final c in json['categories'] as List) {
        if (c is String) {
          cats.add(c);
        } else if (c is Map) {
          final val = (c['slug'] ?? c['name'] ?? '').toString();
          if (val.isNotEmpty) cats.add(val);
        }
      }
    }

    final List<ProductVariant> parsedVariants = [];
    if (json['variants'] is List) {
      for (final v in json['variants'] as List) {
        if (v is Map) {
          parsedVariants.add(ProductVariant.fromJson(Map<String, dynamic>.from(v), priceVal));
        }
      }
    }

    final List<String> parsedBenefits = (json['benefits'] is List)
        ? (json['benefits'] as List).map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : [];
    final List<String> parsedSurfaces = (json['surfaces'] is List)
        ? (json['surfaces'] as List).map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : [];

    return Product(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? json['name']?.toString() ?? 'Spray Paint',
      slug: json['slug']?.toString() ?? '',
      price: priceVal,
      compareAt: compareVal,
      primaryImage: img,
      images: allImages,
      category: json['category_details'] is Map
          ? json['category_details']['name']?.toString()
          : json['category']?.toString(),
      categorySlug: json['category_details'] is Map
          ? json['category_details']['slug']?.toString()
          : null,
      categories: cats,
      world: json['world']?.toString(),
      colorFamily: json['color_family']?.toString(),
      description: json['description']?.toString(),
      finish: json['finish']?.toString(),
      accentHex: json['accentHex']?.toString(),
      rating: ratVal,
      reviewCount: revCount,
      inStock: json['in_stock'] != false,
      variants: parsedVariants,
      benefits: parsedBenefits,
      surfaces: parsedSurfaces,
    );
  }
}

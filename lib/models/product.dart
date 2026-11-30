class Product {
  final String id;
  final String title;
  final String slug;
  final double price;
  final double? compareAt;
  final String? primaryImage;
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

  Product({
    required this.id,
    required this.title,
    required this.slug,
    required this.price,
    this.compareAt,
    this.primaryImage,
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
  });

  int get discountPercentage {
    if (compareAt == null || compareAt! <= price) return 0;
    return (((compareAt! - price) / compareAt!) * 100).round();
  }

  bool get isPlaceholder =>
      (description ?? '').toLowerCase().contains('placeholder for migrated dukan');

  bool get hasValidImage =>
      primaryImage != null && primaryImage!.trim().isNotEmpty;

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
    String? img;
    if (json['primary_image'] != null && json['primary_image'].toString().isNotEmpty) {
      img = json['primary_image'].toString();
    } else if (json['images'] is List && (json['images'] as List).isNotEmpty) {
      final first = json['images'][0];
      if (first is Map && first['image_url'] != null) {
        img = first['image_url'].toString();
      }
    } else if (json['media'] is List && (json['media'] as List).isNotEmpty) {
      final first = json['media'][0];
      if (first != null && first.toString().startsWith('http')) {
        img = first.toString();
      }
    }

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

    return Product(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? json['name']?.toString() ?? 'Spray Paint',
      slug: json['slug']?.toString() ?? '',
      price: priceVal,
      compareAt: compareVal,
      primaryImage: img,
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
    );
  }
}

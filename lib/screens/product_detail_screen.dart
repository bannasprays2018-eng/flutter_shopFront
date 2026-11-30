import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/product.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/common/shopfront_bottom_nav.dart';
import '../widgets/common/shopfront_footer.dart';
import '../widgets/home/product_card_item.dart';
import 'graffiti_shop_screen.dart';
import 'search_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ApiClient _apiClient = ApiClient();
  final PageController _galleryController = PageController();

  late Product _product;
  int _currentImage = 0;
  int _selectedVariantIdx = 0;
  int _quantity = 1;
  bool _isWishlisted = false;
  int _openAccordion = -1;
  int _openFaq = -1;

  static final List<Product> _defaultStackAddons = [
    Product(
      id: 'f2ebdb27-af99-46db-bc4f-6547f6ef494f',
      title: 'Desi Flow Gloves V2 – Precision Spray Gloves for Graffiti & Street Art',
      slug: 'banna-pro-gloves-precision-spray-gloves-for-graffiti-street-art',
      price: 75,
      compareAt: 99,
      primaryImage: 'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/a54d6782-e60f-406e-8064-769b122f6247.jpeg',
      category: 'Accessories',
    ),
    Product(
      id: 'f4eaedc3-7d73-497e-8c31-421e6e8ba257',
      title: 'Banna Declogger Multi-Purpose Spray Cleaner - 440ml',
      slug: 'banna-declogger-multi-purpose-spray-cleaner',
      price: 199,
      compareAt: 299,
      primaryImage: 'https://banna-storage.sgp1.cdn.digitaloceanspaces.com/products/e43930ca-bc23-4fe1-a0f1-f1f4c2494d0a.png',
      category: 'Accessories',
    ),
  ];

  List<Product> _sameColorShades = [];
  List<Product> _powerCraftCaps = [];
  List<Product> _stackAddons = [];
  List<Product> _recentlyViewed = [];
  List<Product> _bestSellers = [];
  List<Product> _relatedProducts = [];
  List<Map<String, dynamic>> _reviews = [];
  bool _loadingExtras = true;

  static const String _recentlyViewedKey = 'banna_recently_viewed_ids';

  @override
  void initState() {
    super.initState();
    _product = widget.product;
    _loadFullProductDetails();
  }

  @override
  void dispose() {
    _galleryController.dispose();
    super.dispose();
  }

  /// Strips HTML tags and decodes common entities from backend rich-text descriptions.
  static String _stripHtml(String raw) {
    if (raw.isEmpty) return '';
    String text = raw
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '• ')
        .replaceAll(RegExp(r'</li>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&rsquo;', "'")
        .replaceAll('&lsquo;', "'")
        .replaceAll('&rdquo;', '"')
        .replaceAll('&ldquo;', '"')
        .replaceAll('&ndash;', '–')
        .replaceAll('&mdash;', '—')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
    return text;
  }

  Future<void> _loadFullProductDetails() async {
    try {
      if (_product.slug.isNotEmpty) {
        final detailRes = await _apiClient
            .get('${AppConstants.catalogProductsEndpoint}/${_product.slug}')
            .catchError((_) => null);
        if (detailRes is Map && detailRes['data'] is Map && mounted) {
          setState(() {
            _product = Product.fromJson(Map<String, dynamic>.from(detailRes['data']));
          });
        }
      }

      final catSlug = _relatedCategorySlug(_product.pdpType, _product.categorySlug);
      final futures = <Future<dynamic>>[
        _apiClient
            .get('${AppConstants.catalogProductsEndpoint}?category_slug=$catSlug&limit=40')
            .catchError((_) => null),
        _apiClient
            .get('/web/reviews/?product_id=${_product.id}')
            .catchError((_) => null),
        _apiClient
            .get('${AppConstants.catalogProductsEndpoint}/best-sellers?limit=12')
            .catchError((_) => null),
        _apiClient
            .get('${AppConstants.catalogProductsEndpoint}?limit=16')
            .catchError((_) => null),
      ];

      if (_product.pdpType == ProductPdpType.graffiti) {
        futures.addAll([
          _apiClient
              .get('${AppConstants.catalogProductsEndpoint}?category_slug=graffiti-series-sprays&limit=80')
              .catchError((_) => null),
          _apiClient
              .get('${AppConstants.catalogProductsEndpoint}?category_slug=actuator-caps&limit=20')
              .catchError((_) => null),
          _apiClient
              .get('${AppConstants.catalogProductsEndpoint}?category_slug=other&limit=20')
              .catchError((_) => null),
        ]);
      }

      // Track current product ID in Recently Viewed
      try {
        final prefs = await SharedPreferences.getInstance();
        final raw = prefs.getString(_recentlyViewedKey);
        List<String> stored = [];
        if (raw != null) {
          final decoded = jsonDecode(raw);
          if (decoded is List) stored = decoded.map((e) => e.toString()).toList();
        }
        final updated = [
          _product.id,
          ...stored.where((id) => id != _product.id),
        ].take(15).toList();
        await prefs.setString(_recentlyViewedKey, jsonEncode(updated));
      } catch (_) {}

      final results = await Future.wait(futures);

      List<Product> parseProducts(dynamic res) {
        if (res is Map && res['data'] is List) {
          return (res['data'] as List)
              .whereType<Map>()
              .map((m) => Product.fromJson(Map<String, dynamic>.from(m)))
              .where((p) => p.id != _product.id && p.hasValidImage && !p.isPlaceholder)
              .toList();
        }
        return [];
      }

      final relList = parseProducts(results[0]);
      final bestList = parseProducts(results[2]);
      final fallbackCatalog = parseProducts(results[3]);
      if (mounted) {
        setState(() {
          _relatedProducts = relList;
          _bestSellers = (bestList.isNotEmpty ? bestList : fallbackCatalog).take(12).toList();
          _recentlyViewed = fallbackCatalog.take(12).toList();
        });
      }

      final revRes = results[1];
      if (revRes is List && mounted) {
        setState(() {
          _reviews = revRes.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
        });
      }

      if (_product.pdpType == ProductPdpType.graffiti && results.length >= 7) {
        final allGraffiti = parseProducts(results[4]);
        final targetFam = (_product.colorFamily ?? '').trim().toLowerCase();
        final sameFam = targetFam.isNotEmpty
            ? allGraffiti.where((p) => (p.colorFamily ?? '').trim().toLowerCase() == targetFam).toList()
            : allGraffiti.take(8).toList();

        final caps = parseProducts(results[5]).take(8).toList();
        final dbAddons = parseProducts(results[6]).where((p) {
          final t = p.title.toLowerCase();
          return t.contains('glove') || t.contains('declogger');
        }).toList();
        final Map<String, Product> mergedAddons = {
          for (final d in _defaultStackAddons) d.slug: d,
        };
        for (final a in dbAddons) {
          if (a.slug.isNotEmpty) mergedAddons[a.slug] = a;
        }

        if (mounted) {
          setState(() {
            _sameColorShades = (sameFam.isNotEmpty ? sameFam : allGraffiti).take(10).toList();
            _powerCraftCaps = caps;
            _stackAddons = mergedAddons.values.toList();
          });
        }
      }
    } finally {
      if (mounted) setState(() => _loadingExtras = false);
    }
  }

  String _relatedCategorySlug(ProductPdpType type, String? existingSlug) {
    if (existingSlug != null && existingSlug.isNotEmpty) return existingSlug;
    switch (type) {
      case ProductPdpType.automotive:
      case ProductPdpType.preCoat:
      case ProductPdpType.lacquer:
        return 'automotive-sprays';
      case ProductPdpType.wood:
        return 'wood-polish-sprays';
      case ProductPdpType.diy:
      case ProductPdpType.metallic:
      case ProductPdpType.fluorescent:
      case ProductPdpType.heatResistant:
        return 'diy-sprays';
      case ProductPdpType.antiRust:
        return 'anti-rust-sprays';
      case ProductPdpType.caps:
        return 'actuator-caps';
      case ProductPdpType.merchandise:
        return 'merchandise';
      case ProductPdpType.gloves:
      case ProductPdpType.declogger:
        return 'other';
      case ProductPdpType.graffiti:
        return 'graffiti-series-sprays';
    }
  }

  List<Map<String, dynamic>> get _effectiveVariants {
    if (_product.variants.isNotEmpty) {
      return _product.variants
          .map((v) => {
                'label': v.label,
                'price': v.price,
                'compareAt': v.compareAt,
                'inStock': v.inStock,
                'imageUrl': v.imageUrl ?? _product.primaryImage,
              })
          .toList();
    }
    switch (_product.pdpType) {
      case ProductPdpType.merchandise:
        return [
          {'label': 'S', 'price': _product.price, 'compareAt': _product.compareAt, 'inStock': _product.inStock, 'imageUrl': _product.primaryImage},
          {'label': 'M', 'price': _product.price, 'compareAt': _product.compareAt, 'inStock': _product.inStock, 'imageUrl': _product.primaryImage},
          {'label': 'L', 'price': _product.price, 'compareAt': _product.compareAt, 'inStock': _product.inStock, 'imageUrl': _product.primaryImage},
          {'label': 'XL', 'price': _product.price, 'compareAt': _product.compareAt, 'inStock': _product.inStock, 'imageUrl': _product.primaryImage},
        ];
      case ProductPdpType.gloves:
        return [
          {'label': 'Single Pair', 'price': _product.price, 'compareAt': _product.compareAt, 'inStock': _product.inStock, 'imageUrl': _product.primaryImage},
          {'label': 'Pack of 5', 'price': _product.price * 4.5, 'compareAt': _product.price * 5, 'inStock': _product.inStock, 'imageUrl': _product.primaryImage},
        ];
      default:
        return [
          {'label': 'Single Can', 'price': _product.price, 'compareAt': _product.compareAt, 'inStock': _product.inStock, 'imageUrl': _product.primaryImage},
        ];
    }
  }

  List<Map<String, String>>? get _applicationSteps {
    switch (_product.pdpType) {
      case ProductPdpType.automotive:
      case ProductPdpType.preCoat:
      case ProductPdpType.lacquer:
        return const [
          {'step': '01', 'title': 'Clean & Prep', 'body': 'Wash the area, lightly sand any rough edges, and mask surrounding panels.'},
          {'step': '02', 'title': 'Prime & Match', 'body': 'Apply 1–2 thin coats of Pre-Coat Primer, then 2–3 mist coats of your OEM shade.'},
          {'step': '03', 'title': 'Seal with Lacquer', 'body': 'Finish with Clear Coat Lacquer after 15 minutes for UV & gloss protection.'},
        ];
      case ProductPdpType.diy:
      case ProductPdpType.metallic:
      case ProductPdpType.fluorescent:
      case ProductPdpType.heatResistant:
        return const [
          {'step': '01', 'title': 'Prep Surface', 'body': 'Ensure the surface is dry, dust-free, and degreased before spraying.'},
          {'step': '02', 'title': 'Shake 60 Seconds', 'body': 'Shake the can vigorously for 1 minute until the mixing ball rattles evenly.'},
          {'step': '03', 'title': 'Light Even Passes', 'body': 'Hold 20–25 cm away and spray 2–3 thin coats, waiting 10 minutes between coats.'},
        ];
      case ProductPdpType.antiRust:
        return const [
          {'step': '01', 'title': 'Target Rust', 'body': 'Spray TS-50 directly onto rusted bolts, hinges, gates, or bare metal.'},
          {'step': '02', 'title': 'Penetrate & Protect', 'body': 'Allow 2–3 minutes to penetrate crevices, displace moisture, and seal the metal.'},
        ];
      case ProductPdpType.wood:
        return const [
          {'step': '01', 'title': 'Light Sand', 'body': 'Lightly sand with 220-grit paper along the grain and wipe away all dust.'},
          {'step': '02', 'title': 'Spray Along Grain', 'body': 'Apply 2 light passes 20 cm away for a rich, even wood finish.'},
        ];
      default:
        return null;
    }
  }

  List<Map<String, String>> get _accordions {
    final cleanedDesc = _stripHtml(_product.description ?? '');
    final productDetailsText = (cleanedDesc.isNotEmpty && !_product.isPlaceholder)
        ? cleanedDesc
        : 'High-opacity acrylic spray paint engineered for smooth atomisation, fast drying, and vibrant long-lasting colour across indoor and outdoor surfaces.';

    final featuresText = _product.benefits.isNotEmpty
        ? _product.benefits.map((b) => '• ${_stripHtml(b)}').join('\n')
        : '• High-opacity pigment for fast 1–2 coat coverage\n• Low-pressure precision valve for clean lines & fills\n• Touch dry in 15–20 minutes, full cure in 24 hours';

    final String colorLabel = _product.colorFamily != null && _product.colorFamily!.isNotEmpty
        ? _product.colorFamily![0].toUpperCase() + _product.colorFamily!.substring(1)
        : 'Standard';
    final specsText =
        'Brand: Banna Sprays\n'
        'Category: ${_product.category ?? 'Spray Paint'}\n'
        'Color Family: $colorLabel\n'
        'Net Quantity: 440 ML\n'
        'Finish: ${_product.finish ?? 'Gloss / Satin'}';

    final surfacesText = _product.surfaces.isNotEmpty
        ? _product.surfaces.map((s) => '• ${_stripHtml(s)}').join('\n')
        : '• Concrete, brick & masonry walls\n• Primed metal, steel & aluminium\n• Wood, MDF, canvas & rigid plastics';

    return [
      {'title': 'Product Details', 'body': productDetailsText},
      {'title': 'Features', 'body': featuresText},
      {'title': 'Specifications', 'body': specsText},
      {
        'title': 'Application',
        'body': '1. Clean and dry the surface thoroughly.\n2. Shake can vigorously for 60 seconds.\n3. Spray 2–3 light, even passes from 20–25 cm away, waiting 10 minutes between coats.',
      },
      {'title': 'Compatibility', 'body': surfacesText},
      {
        'title': 'Delivery Time & Returns',
        'body': 'Dispatched within 24–48 hours pan-India. Free delivery on orders over ₹999. Easy 7-day returns on unopened cans.',
      },
    ];
  }

  List<Map<String, String>> get _faqs {
    switch (_product.pdpType) {
      case ProductPdpType.antiRust:
        return const [
          {
            'q': 'How does Banna TS 50 Anti-Rust Spray work?',
            'a': 'TS 50 displaces moisture, penetrates corroded micro-crevices, and leaves behind a corrosion-inhibiting protective barrier.',
          },
          {
            'q': 'Can I apply TS 50 directly over rusted surfaces?',
            'a': 'Yes. TS 50 actively penetrates surface rust to loosen seized bolts and stop active oxidation.',
          },
        ];
      case ProductPdpType.gloves:
        return const [
          {
            'q': 'Are Desi Flow Gloves solvent and paint resistant?',
            'a': 'Yes. They feature a high-density nitrile coating that shields skin against aerosol acrylics and solvents.',
          },
          {
            'q': 'Do they allow touchscreen use on smartphones?',
            'a': 'Yes. Micro-textured fingertips retain touch sensitivity so you can use your phone without removing them.',
          },
        ];
      case ProductPdpType.declogger:
        return const [
          {
            'q': 'How do I unclog clogged spray actuator caps?',
            'a': 'Attach the clogged cap to Banna Declogger and spray 2–3 short bursts to dissolve dried paint residue.',
          },
        ];
      default:
        return const [
          {
            'q': 'How much area does one 440ml can cover?',
            'a': 'One 440ml can typically covers 15–20 sq ft depending on surface porosity and number of coats.',
          },
          {
            'q': 'How long does it take to dry?',
            'a': 'Touch dry in 15–20 minutes between coats; full cure in 24 hours.',
          },
          {
            'q': 'Do you deliver across India?',
            'a': 'Yes — pan-India delivery, typically 24–48h dispatch. Free shipping on orders over ₹999.',
          },
        ];
    }
  }

  void _showAddedSnackbar(String itemTitle, [int qty = 1]) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added $qty × "$itemTitle" to cart'),
        backgroundColor: AppColors.surfaceElevated,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final variants = _effectiveVariants;
    final activeVariant = variants[_selectedVariantIdx.clamp(0, variants.length - 1)];
    final double activePrice = (activeVariant['price'] as num).toDouble();
    final double? activeCompare = activeVariant['compareAt'] as double?;
    final bool activeInStock = activeVariant['inStock'] as bool;
    final String activeVariantLabel = activeVariant['label'] as String;

    final List<String> galleryImages = _product.images.isNotEmpty
        ? _product.images
        : (_product.primaryImage != null ? [_product.primaryImage!] : []);

    final steps = _applicationSteps;
    final accordions = _accordions;
    final bool isGraffiti = _product.pdpType == ProductPdpType.graffiti;
    final String colorTitle = _product.colorFamily != null && _product.colorFamily!.isNotEmpty
        ? '${_product.colorFamily![0].toUpperCase()}${_product.colorFamily!.substring(1)} Shades'
        : 'More Shades';

    return Scaffold(
      backgroundColor: const Color(0xFF020202),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(52),
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              const ShopfrontAppBar(),
              Positioned(
                left: 4,
                top: 2,
                child: IconButton(
                  icon: const Icon(LucideIcons.arrowLeft, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Mobile Product Gallery + Dots
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    color: const Color(0xFF101012),
                    child: galleryImages.isNotEmpty
                        ? PageView.builder(
                            controller: _galleryController,
                            itemCount: galleryImages.length,
                            onPageChanged: (idx) => setState(() => _currentImage = idx),
                            itemBuilder: (_, idx) => Image.network(
                              galleryImages[idx],
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Center(
                                child: Icon(LucideIcons.sprayCan, color: AppColors.textMuted, size: 48),
                              ),
                            ),
                          )
                        : const Center(
                            child: Icon(LucideIcons.sprayCan, color: AppColors.textMuted, size: 48),
                          ),
                  ),
                ),
                Positioned(
                  top: 14,
                  right: 14,
                  child: InkWell(
                    onTap: () => setState(() => _isWishlisted = !_isWishlisted),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                      ),
                      child: Icon(
                        LucideIcons.heart,
                        size: 18,
                        color: _isWishlisted ? AppColors.primary : Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            if (galleryImages.length > 1) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(galleryImages.length, (idx) {
                  final isActive = idx == _currentImage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: isActive ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.primary : Colors.white.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
            ],

            // 2. Title, Quantity, Rating & Price Block (matches website screenshot 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _product.title,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                      height: 1.16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        _product.pdpType == ProductPdpType.merchandise ? 'Premium Fit' : 'Quantity: 440 ML',
                        style: const TextStyle(fontSize: 12, color: Color(0xFFA3A3A3), fontWeight: FontWeight.w500),
                      ),
                      const Text('  •  ', style: TextStyle(color: Color(0xFF737373))),
                      for (int s = 0; s < 5; s++)
                        Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: s < _product.rating.floor() ? AppColors.starGold : const Color(0xFF525252),
                        ),
                      const SizedBox(width: 6),
                      Text(
                        '${_product.rating.toStringAsFixed(1)} (${_reviews.isNotEmpty ? _reviews.length : _product.reviewCount})',
                        style: const TextStyle(fontSize: 12, color: Color(0xFFA3A3A3), fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Price Row + Save pill
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '₹${activePrice.round()}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      if (activeCompare != null && activeCompare > activePrice) ...[
                        const SizedBox(width: 10),
                        Text(
                          '₹${activeCompare.round()}',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF737373),
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
                          ),
                          child: Text(
                            'Save ₹${(activeCompare - activePrice).round()}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Inclusive of all taxes',
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF737373)),
                  ),
                  const SizedBox(height: 20),

                  // 3. Variant Visual Cards (matches website screenshot 1)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Variant',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                      Text(
                        'Selected: $activeVariantLabel',
                        style: const TextStyle(fontSize: 12, color: Color(0xFFA3A3A3), fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: List.generate(variants.length > 2 ? 2 : variants.length, (idx) {
                      final v = variants[idx];
                      final isSelected = idx == _selectedVariantIdx;
                      final double vPrice = (v['price'] as num).toDouble();
                      final double? vCompare = v['compareAt'] as double?;
                      final int vPct = (vCompare != null && vCompare > vPrice)
                          ? (((vCompare - vPrice) / vCompare) * 100).round()
                          : 0;
                      final String? vImg = v['imageUrl'] as String?;

                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedVariantIdx = idx),
                          child: Container(
                            margin: EdgeInsets.only(right: idx == 0 && variants.length > 1 ? 10 : 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AspectRatio(
                                  aspectRatio: 0.92,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF141416),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: isSelected ? AppColors.primary : Colors.white.withValues(alpha: 0.14),
                                        width: isSelected ? 1.5 : 1,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        if (vImg != null && vImg.isNotEmpty)
                                          Image.network(vImg, fit: BoxFit.cover)
                                        else
                                          const Icon(LucideIcons.sprayCan, color: AppColors.textMuted),
                                        if (isSelected)
                                          Positioned(
                                            top: 8,
                                            left: 8,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary,
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: const Text(
                                                'SELECTED',
                                                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.white),
                                              ),
                                            ),
                                          ),
                                        if (vPct > 0)
                                          Positioned(
                                            top: 8,
                                            right: 8,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: Colors.black.withValues(alpha: 0.78),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                '-$vPct%',
                                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  v['label'] as String,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Text(
                                      '₹${vPrice.round()}',
                                      maxLines: 1,
                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white),
                                    ),
                                    if (vCompare != null && vCompare > vPrice) ...[
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          '₹${vCompare.round()}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF737373),
                                            decoration: TextDecoration.lineThrough,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.primary : Colors.transparent,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: isSelected ? AppColors.primary : Colors.white.withValues(alpha: 0.2),
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      isSelected ? 'Selected' : 'Select',
                                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),

                  // Quantity + Add to Cart
                  Row(
                    children: [
                      Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0xFF141416),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(LucideIcons.minus, size: 15, color: Colors.white),
                              onPressed: () {
                                if (_quantity > 1) setState(() => _quantity--);
                              },
                            ),
                            Text('$_quantity', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                            IconButton(
                              icon: const Icon(LucideIcons.plus, size: 15, color: Colors.white),
                              onPressed: () => setState(() => _quantity++),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: ElevatedButton.icon(
                            onPressed: activeInStock ? () => _showAddedSnackbar(_product.title, _quantity) : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            icon: const Icon(LucideIcons.shoppingBag, size: 16),
                            label: Text(
                              activeInStock ? 'ADD TO CART' : 'OUT OF STOCK',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Open Spray Lab™ CTA (Graffiti / Art Series)
                  if (isGraffiti) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.45)),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Spray Lab™ Virtual Color Trial'),
                              backgroundColor: AppColors.surfaceElevated,
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        child: const Center(
                          child: Text(
                            'Open Spray Lab™ (Virtual Color Trial)',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // 4. Same Color Family Shades Carousel (matches screenshot 2: "Orange Shades • 6 available")
            if (isGraffiti && _sameColorShades.isNotEmpty) ...[
              const SizedBox(height: 26),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(
                      colorTitle,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF171717),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                      ),
                      child: Text(
                        '${_sameColorShades.length} available',
                        style: const TextStyle(fontSize: 11, color: Color(0xFFA3A3A3), fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _buildCompactAddCarousel(_sameColorShades),
            ],

            // 5. Power Your Craft (Caps & Adapters, matches screenshot 2)
            if (isGraffiti && _powerCraftCaps.isNotEmpty) ...[
              const SizedBox(height: 26),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Power Your Craft',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Pro caps, spray adapters & craft accessories',
                      style: TextStyle(fontSize: 12, color: Color(0xFFA3A3A3)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _buildCompactAddCarousel(_powerCraftCaps),
            ],

            // 6. Build Your Stack (Gloves + Declogger, matches screenshot 3)
            if (isGraffiti && _stackAddons.isNotEmpty) ...[
              const SizedBox(height: 26),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Build Your Stack',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    for (final addon in _stackAddons)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E0E11),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 54,
                                height: 54,
                                color: const Color(0xFF171717),
                                child: addon.primaryImage != null
                                    ? Image.network(addon.primaryImage!, fit: BoxFit.cover)
                                    : const Icon(LucideIcons.sprayCan, color: AppColors.textMuted),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    addon.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        '₹${addon.price.round()}',
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white),
                                      ),
                                      if (addon.compareAt != null && addon.compareAt! > addon.price) ...[
                                        const SizedBox(width: 6),
                                        Text(
                                          '₹${addon.compareAt!.round()}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF737373),
                                            decoration: TextDecoration.lineThrough,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              onPressed: () => _showAddedSnackbar(addon.title),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: BorderSide(color: AppColors.primary.withValues(alpha: 0.6)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              ),
                              child: const Text('+ ADD', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],

            // 7. 6 Info Accordions (matches screenshot 3)
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: List.generate(accordions.length, (i) {
                  final item = accordions[i];
                  return _buildAccordion(
                    idx: i,
                    title: item['title']!,
                    body: item['body']!,
                  );
                }),
              ),
            ),

            // 8. Graffiti Post-Accordion Sections: Bold Colours Banner + Make your Mark 3-Container Showcase
            if (isGraffiti) ...[
              const SizedBox(height: 24),
              AspectRatio(
                aspectRatio: 1125 / 1710,
                child: Image.asset(
                  'assets/home/mobile/banners/Banna_Pro_Bold_Graffiti_Hero_1125x1710.webp',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceElevated),
                ),
              ),
              const SizedBox(height: 32),
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.6,
                          color: Colors.white,
                        ),
                        children: [
                          TextSpan(text: 'Make your Mark', style: TextStyle(color: AppColors.primary)),
                          TextSpan(text: ', Make it Last'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 410,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: 3,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, idx) {
                        const imgs = [
                          'assets/griffitiDetail/Creative1.webp',
                          'assets/griffitiDetail/Creative2.webp',
                          'assets/griffitiDetail/Creative3.webp',
                        ];
                        return Container(
                          width: 275,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            imgs[idx],
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceElevated),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],

            // 8. Category-Specific Steps (DIY / Auto / Metal / Heat / Wood)
            if (steps != null) ...[
              const SizedBox(height: 26),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'HOW IT WORKS',
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1.3, color: AppColors.primary),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Simple steps for a pro finish',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    for (final s in steps)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E0E11),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s['step']!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primary)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s['title']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                                  const SizedBox(height: 3),
                                  Text(s['body']!, style: const TextStyle(fontSize: 12, color: Color(0xFFA3A3A3), height: 1.4)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],

            // 9. Related Products (for non-graffiti or additional discovery)
            if (!isGraffiti && (_relatedProducts.isNotEmpty || _loadingExtras)) ...[
              const SizedBox(height: 26),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'You May Also Like',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.4, color: Colors.white),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 278,
                child: _loadingExtras && _relatedProducts.isEmpty
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _relatedProducts.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (_, idx) {
                          final rel = _relatedProducts[idx];
                          return ProductCardItem(
                            product: rel,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => ProductDetailScreen(product: rel)),
                              );
                            },
                            onAddToCart: () => _showAddedSnackbar(rel.title),
                          );
                        },
                      ),
              ),
            ],

            // 10. Customer Reviews (matches website Customer Reviews block)
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'CUSTOMER REVIEWS',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _reviews.isEmpty
                        ? 'Be the first to write a review'
                        : '${_product.rating.toStringAsFixed(1)} out of 5 stars',
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (s) {
                      final bool filled = _reviews.isNotEmpty && s < _product.rating.round();
                      return Icon(
                        filled ? Icons.star_rounded : Icons.star_outline_rounded,
                        size: 22,
                        color: filled ? AppColors.starGold : AppColors.primary.withValues(alpha: 0.75),
                      );
                    }),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_reviews.length} ${_reviews.length == 1 ? 'review' : 'reviews'}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFFA3A3A3)),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Sign in to write a review'),
                          backgroundColor: AppColors.surfaceElevated,
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text(
                      'WRITE A REVIEW',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                    ),
                  ),
                  if (_reviews.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    for (final rev in _reviews.take(3))
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E0E11),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (rev['author_name'] ?? 'Verified Buyer').toString(),
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                            if (rev['body'] != null && rev['body'].toString().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                rev['body'].toString(),
                                style: const TextStyle(fontSize: 12, color: Color(0xFFA3A3A3), height: 1.4),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),

            // 11. FAQs
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Frequently Asked Questions',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.4, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < _faqs.length; i++)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0E0E11),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => setState(() => _openFaq = _openFaq == i ? -1 : i),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _faqs[i]['q']!,
                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                                    ),
                                  ),
                                  Icon(
                                    _openFaq == i ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                                    size: 16,
                                    color: const Color(0xFFA3A3A3),
                                  ),
                                ],
                              ),
                              if (_openFaq == i) ...[
                                const SizedBox(height: 8),
                                Text(
                                  _faqs[i]['a']!,
                                  style: const TextStyle(fontSize: 12, color: Color(0xFFA3A3A3), height: 1.45),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // 12. PdpRecommendations (Recently Viewed, Best Sellers, You might like these)
            if (_recentlyViewed.isNotEmpty) ...[
              _buildRecommendationSection('Recently Viewed', _recentlyViewed),
              const SizedBox(height: 26),
            ],
            if (_bestSellers.isNotEmpty) ...[
              _buildRecommendationSection('Best Sellers', _bestSellers),
              const SizedBox(height: 26),
            ],
            if (_relatedProducts.isNotEmpty) ...[
              _buildRecommendationSection('You might like these', _relatedProducts),
              const SizedBox(height: 28),
            ],

            const ShopfrontFooter(),
          ],
        ),
      ),
      bottomNavigationBar: ShopfrontBottomNav(
        currentIndex: 1,
        onTabSelected: (idx) {
          if (idx == 0) {
            Navigator.popUntil(context, (route) => route.isFirst);
          } else if (idx == 1) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const GraffitiShopScreen()));
          } else if (idx == 2) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()));
          }
        },
      ),
    );
  }

  Widget _buildRecommendationSection(String title, List<Product> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.4,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 278,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, idx) {
              final prod = items[idx];
              return ProductCardItem(
                product: prod,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ProductDetailScreen(product: prod)),
                  );
                },
                onAddToCart: () => _showAddedSnackbar(prod.title),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCompactAddCarousel(List<Product> items) {
    return SizedBox(
      height: 244,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, idx) {
          final item = items[idx];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProductDetailScreen(product: item)),
              );
            },
            child: SizedBox(
              width: 152,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF141416),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: item.primaryImage != null
                          ? Image.network(item.primaryImage!, fit: BoxFit.cover)
                          : const Icon(LucideIcons.sprayCan, color: AppColors.textMuted),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(
                        '₹${item.price.round()}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                      if (item.compareAt != null && item.compareAt! > item.price) ...[
                        const SizedBox(width: 5),
                        Text(
                          '₹${item.compareAt!.round()}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFF737373),
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 7),
                  SizedBox(
                    width: double.infinity,
                    height: 32,
                    child: OutlinedButton(
                      onPressed: () => _showAddedSnackbar(item.title),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: const Color(0xFF141416),
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text('+ Add', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAccordion({
    required int idx,
    required String title,
    required String body,
  }) {
    final isOpen = _openAccordion == idx;
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: InkWell(
        onTap: () => setState(() => _openAccordion = isOpen ? -1 : idx),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  Icon(
                    isOpen ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                    size: 17,
                    color: const Color(0xFFA3A3A3),
                  ),
                ],
              ),
              if (isOpen) ...[
                const SizedBox(height: 10),
                Text(
                  body,
                  style: const TextStyle(fontSize: 12.5, color: Color(0xFFA3A3A3), height: 1.55),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

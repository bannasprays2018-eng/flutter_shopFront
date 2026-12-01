import 'package:flutter/foundation.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/product.dart';
import '../models/banner_slide.dart';
import '../widgets/home/pill_filter_bar.dart';

class HomeProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  bool _isLoading = true;
  String? _error;

  List<BannerSlide> _heroSlides = [];
  List<String> _announcements = const [
    'FREE SHIPPING ON ORDERS OVER ₹999',
    "INDIA'S SPRAY BRAND FOR CREATE · RESTORE · PROTECT",
    '120+ GRAFFITI SHADES IN STOCK',
    'CASH ON DELIVERY AVAILABLE',
    'EXACT OEM COLOUR MATCH GUARANTEED',
    'EASY 7-DAY RETURNS',
  ];
  List<Product> _allProducts = [];
  List<CatalogCategory> _categories = [];
  Map<String, List<Product>> _bestsellersData = {};
  Map<String, List<Product>> _krayonData = {};
  Map<String, BannerSlide> _rangeBanners = {};

  String _selectedBestsellerTab = 'all';
  String _selectedGraffitiTab = 'all';
  String _selectedWoodTab = 'all';
  String _selectedKrayonTab = 'all';
  String _selectedAutoTab = '';

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<BannerSlide> get heroSlides => _heroSlides;
  List<Product> get allProducts => List.unmodifiable(_allProducts);
  List<String> get announcements => _announcements;
  String get selectedBestsellerTab => _selectedBestsellerTab;
  String get selectedGraffitiTab => _selectedGraffitiTab;
  String get selectedWoodTab => _selectedWoodTab;
  String get selectedKrayonTab => _selectedKrayonTab;
  String get selectedAutoTab => _selectedAutoTab;

  List<PillFilterOption> get graffitiTabs {
    final subs = _subcategoriesFor('graffiti-series-sprays');
    return [
      const PillFilterOption(key: 'all', label: 'All Shades'),
      ...subs.map((c) => PillFilterOption(key: c.slug, label: c.name)),
    ];
  }

  List<PillFilterOption> get woodTabs => const [
    PillFilterOption(key: 'all', label: 'All Shades'),
    PillFilterOption(key: 'clear', label: 'Clear'),
    PillFilterOption(key: 'red-brown', label: 'Red Brown'),
    PillFilterOption(key: 'walnut-wood', label: 'Walnut Wood'),
    PillFilterOption(key: 'rose-wood', label: 'Rose Wood'),
    PillFilterOption(key: 'teak-wood', label: 'Teak Wood'),
  ];

  List<PillFilterOption> get krayonTabs {
    final subs = _subcategoriesFor('diy-sprays');
    return [
      const PillFilterOption(key: 'all', label: 'All DIY'),
      ...subs.map((c) => PillFilterOption(key: c.slug, label: c.name)),
    ];
  }

  List<PillFilterOption> get autoTabs {
    final subs = _subcategoriesFor('automotive-sprays');
    return [
      const PillFilterOption(key: '', label: 'All Brands'),
      ...subs.map((c) => PillFilterOption(key: c.slug, label: c.name)),
    ];
  }

  BannerSlide getRangeBanner(String id) {
    return _rangeBanners[id] ?? _defaultRangeBanners[id]!;
  }

  List<Product> get currentBestsellers {
    if (_selectedBestsellerTab == 'all') {
      final list = _bestsellersData['all'];
      if (list != null && list.isNotEmpty) return list;
      return _allProducts.where((p) => p.hasValidImage && !p.isPlaceholder).take(10).toList();
    }
    return _bestsellersData[_selectedBestsellerTab] ?? [];
  }

  List<Product> get currentGraffitiProducts {
    final valid = _allProducts.where((p) {
      if (!p.hasValidImage || p.isPlaceholder) return false;
      final name = p.title.toLowerCase();
      final cat = (p.category ?? '').toLowerCase();
      final catSlug = (p.categorySlug ?? '').toLowerCase();
      final world = (p.world ?? '').toLowerCase();

      final isGraffiti = cat.contains('graffiti') ||
          catSlug.contains('graffiti') ||
          world == 'create' ||
          name.contains('art series') ||
          name.contains('graffiti') ||
          name.contains('artist');
      final isExcluded = cat.contains('auto') ||
          cat.contains('wood') ||
          name.contains('primer') ||
          name.contains('lacquer') ||
          name.contains('krayon') ||
          name.contains('diy') ||
          cat.contains('diy') ||
          name.contains('cap') ||
          name.contains('glove') ||
          name.contains('shirt') ||
          name.contains('tee') ||
          name.contains('declogger') ||
          name.contains('cleaner') ||
          name.contains('anti rust') ||
          name.contains('ts 50') ||
          cat.contains('merch') ||
          cat.contains('accessories');
      if (!isGraffiti || isExcluded) return false;

      if (_selectedGraffitiTab == 'all') return true;
      final tabObj = graffitiTabs.where((t) => t.key == _selectedGraffitiTab).firstOrNull;
      if (tabObj != null && p.matchesCategory(tabObj.key, tabObj.label)) {
        return true;
      }

      final fam = (p.colorFamily ?? '').toLowerCase();
      switch (_selectedGraffitiTab) {
        case 'yellows':
          return fam == 'yellow' || name.contains('yellow') || name.contains('honey') || name.contains('lemon');
        case 'orange':
          return fam == 'orange' || name.contains('orange') || name.contains('amber');
        case 'reds':
          return fam == 'red' || name.contains('red') || name.contains('cherry') || name.contains('crimson') || name.contains('scarlet') || name.contains('ruby');
        case 'greens':
          return fam == 'green' || name.contains('green') || name.contains('lime') || name.contains('olive');
        case 'pinks':
        case 'peaches-pinks':
          return fam == 'pink' || name.contains('pink') || name.contains('peach') || name.contains('rose') || name.contains('magenta');
        case 'purples':
        case 'purple':
          return (fam == 'purple' || name.contains('purple') || name.contains('grape')) && fam != 'violet';
        case 'blues':
          return fam == 'blue' || name.contains('blue') || name.contains('cyan') || name.contains('azure') || name.contains('teal');
        case 'violets':
          return fam == 'violet' || name.contains('violet') || name.contains('viola') || name.contains('lilac') || name.contains('lavender');
        case 'browns':
        case 'brown':
          return fam == 'brown' || name.contains('brown') || fam == 'beige' || name.contains('khakhi') || name.contains('khaki') || name.contains('tan');
        case 'greys':
          return fam == 'grey' || fam == 'gray' || name.contains('grey') || name.contains('gray') || name.contains('silver');
        case 'black-white':
          return (fam == 'black' || fam == 'white') && !name.contains('black currant');
        default:
          return false;
      }
    }).toList();

    return valid.take(8).toList();
  }

  List<Product> get currentWoodProducts {
    final valid = _allProducts.where((p) {
      if (!p.hasValidImage || p.isPlaceholder) return false;
      final name = p.title.toLowerCase();
      final cat = (p.category ?? '').toLowerCase();
      final catSlug = (p.categorySlug ?? '').toLowerCase();
      final isWood = catSlug == 'wood-polish-sprays' ||
          cat.contains('wood') ||
          name.contains('wood') ||
          name.contains('teak') ||
          name.contains('walnut') ||
          name.contains('rosewood') ||
          name.contains('rose wood') ||
          name.contains('clear wood');
      if (!isWood) return false;

      if (_selectedWoodTab == 'all') return true;
      if (_selectedWoodTab == 'clear') return name.contains('clear');
      if (_selectedWoodTab == 'red-brown') return name.contains('red brown') || name.contains('red-brown') || name.contains('red');
      if (_selectedWoodTab == 'walnut-wood') return name.contains('walnut');
      if (_selectedWoodTab == 'rose-wood') return name.contains('rose');
      if (_selectedWoodTab == 'teak-wood') return name.contains('teak');
      return true;
    }).toList();

    return valid.take(8).toList();
  }

  List<Product> get currentKrayonProducts {
    final preGrouped = _krayonData[_selectedKrayonTab];
    if (preGrouped != null && preGrouped.isNotEmpty) {
      return preGrouped.take(8).toList();
    }

    final valid = _allProducts.where((p) {
      if (!p.hasValidImage || p.isPlaceholder) return false;
      final name = p.title.toLowerCase();
      final cat = (p.category ?? '').toLowerCase();
      final world = (p.world ?? '').toLowerCase();
      final isKrayon = name.contains('krayon') || cat.contains('diy') || world == 'create';
      if (!isKrayon) return false;
      if (name.contains('art series') || cat.contains('graffiti') || cat.contains('merch') || name.contains('cap')) {
        return false;
      }

      if (_selectedKrayonTab == 'all') return true;
      final tabObj = krayonTabs.where((t) => t.key == _selectedKrayonTab).firstOrNull;
      if (tabObj != null && p.matchesCategory(tabObj.key, tabObj.label)) {
        return true;
      }
      if (_selectedKrayonTab.contains('metallic')) {
        return cat.contains('metallic') || name.contains('metallic') || name.contains('chrome') || name.contains('brass') || name.contains('gold');
      }
      if (_selectedKrayonTab.contains('fluorescent')) {
        return cat.contains('fluorescent') || name.contains('fluorescent');
      }
      if (_selectedKrayonTab.contains('heat')) {
        return cat.contains('heat') || name.contains('heat') || name.contains('exhaust');
      }
      if (_selectedKrayonTab == 'diy' || _selectedKrayonTab == 'diy-colour-range') {
        return true;
      }
      return false;
    }).toList();

    return valid.take(8).toList();
  }

  List<Product> get currentAutoProducts {
    final autoProducts = _allProducts.where((p) {
      if (!p.hasValidImage || p.isPlaceholder) return false;
      final name = p.title.toLowerCase();
      final cat = (p.category ?? '').toLowerCase();
      if (cat.contains('graffiti') || cat.contains('wood') || name.contains('art series') || cat.contains('merch')) {
        return false;
      }
      return cat.contains('auto') ||
          name.contains('auto') ||
          name.contains('car') ||
          name.contains('maruti') ||
          name.contains('hyundai') ||
          name.contains('tata') ||
          name.contains('mahindra') ||
          name.contains('honda') ||
          name.contains('toyota') ||
          name.contains('ford') ||
          name.contains('chevrolet') ||
          name.contains('lacquer') ||
          name.contains('primer');
    }).toList();

    if (_selectedAutoTab.isEmpty) {
      return autoProducts.take(12).toList();
    }

    final tabObj = autoTabs.where((t) => t.key == _selectedAutoTab).firstOrNull;
    final matched = autoProducts.where((p) {
      if (tabObj != null && p.matchesCategory(tabObj.key, tabObj.label)) {
        return true;
      }
      final name = p.title.toLowerCase();
      final slug = p.slug.toLowerCase();
      final cat = (p.category ?? '').toLowerCase();
      final kw = _selectedAutoTab.toLowerCase();
      if (kw.contains('marut')) {
        return name.contains('maruti') || name.contains('maruthi') || name.contains('suzuki') || slug.contains('marut');
      }
      return name.contains(kw) || slug.contains(kw) || cat.contains(kw);
    }).toList();

    return matched.take(8).toList();
  }

  List<CatalogCategory> _subcategoriesFor(String parentSlug) {
    final parent = _categories.where((c) => c.slug.toLowerCase() == parentSlug && (c.parentId == null || c.parentId!.isEmpty)).firstOrNull;
    if (parent == null) return [];
    return _categories.where((c) => c.parentId == parent.id).toList();
  }

  HomeProvider() {
    loadHomeData();
  }

  void setBestsellerTab(String tabKey) {
    if (_selectedBestsellerTab == tabKey) return;
    _selectedBestsellerTab = tabKey;
    notifyListeners();
  }

  void setGraffitiTab(String tabKey) {
    if (_selectedGraffitiTab == tabKey) return;
    _selectedGraffitiTab = tabKey;
    notifyListeners();
  }

  void setWoodTab(String tabKey) {
    if (_selectedWoodTab == tabKey) return;
    _selectedWoodTab = tabKey;
    notifyListeners();
  }

  void setKrayonTab(String tabKey) {
    if (_selectedKrayonTab == tabKey) return;
    _selectedKrayonTab = tabKey;
    notifyListeners();
  }

  void setAutoTab(String tabKey) {
    if (_selectedAutoTab == tabKey) return;
    _selectedAutoTab = tabKey;
    notifyListeners();
  }

  static final List<BannerSlide> _defaultHeroSlides = [
    BannerSlide(
      image: 'assets/home/mobile/hero/Desi_Flow_Buy_Now_1125x1710.webp',
      mobileImage: 'assets/home/mobile/hero/Desi_Flow_Buy_Now_1125x1710.webp',
      title: 'Banna Official Merchandise',
      ctaLink: '/graffiti/shop?tab=merchandise',
    ),
    BannerSlide(
      image: 'assets/home/mobile/hero/Krayon_Chrome_1125x1710.webp',
      mobileImage: 'assets/home/mobile/hero/Krayon_Chrome_1125x1710.webp',
      title: 'Metallic Spray Paint Range',
      ctaLink: '/metallic-range',
    ),
    BannerSlide(
      image: 'assets/home/mobile/hero/TS50_Anti_Rust_Hero_1125x1710.webp',
      mobileImage: 'assets/home/mobile/hero/TS50_Anti_Rust_Hero_1125x1710.webp',
      title: 'TS-50 Anti-Rust & Metal Protection',
      ctaLink: '/metal-protect',
    ),
    BannerSlide(
      image: 'assets/home/mobile/hero/Banna_Automobile_Hero_1125x1710.webp',
      mobileImage: 'assets/home/mobile/hero/Banna_Automobile_Hero_1125x1710.webp',
      title: 'Automotive Touch-Up & Restyle',
      ctaLink: '/automotive',
    ),
    BannerSlide(
      image: 'assets/home/mobile/hero/Krayon_Fluorescent_Hero_1125x1710.webp',
      mobileImage: 'assets/home/mobile/hero/Krayon_Fluorescent_Hero_1125x1710.webp',
      title: 'Krayon Fluorescent Sprays',
      ctaLink: '/fluorescent-sprays',
    ),
    BannerSlide(
      image: 'assets/home/mobile/hero/Krayon_DIY_Hero_1125x1710.webp',
      mobileImage: 'assets/home/mobile/hero/Krayon_DIY_Hero_1125x1710.webp',
      title: 'Krayon DIY Spray Paints',
      ctaLink: '/all-diy-sprays',
    ),
    BannerSlide(
      image: 'assets/home/mobile/hero/Banna_Wood_Polish_Hero_1125x1710.webp',
      mobileImage: 'assets/home/mobile/hero/Banna_Wood_Polish_Hero_1125x1710.webp',
      title: 'Banna Wood Polish & Care',
      ctaLink: '/wood-care',
    ),
    BannerSlide(
      image: 'assets/home/mobile/hero/Banna_Pro_Graffiti_Hero_1125x1710.webp',
      mobileImage: 'assets/home/mobile/hero/Banna_Pro_Graffiti_Hero_1125x1710.webp',
      title: 'Banna Pro Graffiti Art',
      ctaLink: '/graffiti/shop',
    ),
    BannerSlide(
      image: 'assets/home/mobile/hero/Krayon_Heat_Resistant_Hero_1125x1710.webp',
      mobileImage: 'assets/home/mobile/hero/Krayon_Heat_Resistant_Hero_1125x1710.webp',
      title: 'Krayon Heat Resistant Coating',
      ctaLink: '/heat-resistant',
    ),
  ];

  static final Map<String, BannerSlide> _defaultRangeBanners = {
    'range-graffiti': BannerSlide(
      image: 'assets/home/mobile/banners/Banna_Pro_Bold_Graffiti_Hero_1125x1710.webp',
      mobileImage: 'assets/home/mobile/banners/Banna_Pro_Bold_Graffiti_Hero_1125x1710.webp',
      title: 'Graffiti Range Banner',
      ctaLink: '/graffiti/shop',
    ),
    'range-wood': BannerSlide(
      image: 'assets/home/mobile/hero/Banna_Wood_Polish_Hero_1125x1710.webp',
      mobileImage: 'assets/home/mobile/hero/Banna_Wood_Polish_Hero_1125x1710.webp',
      title: 'Wood Care Range Banner',
      ctaLink: '/wood-care',
    ),
    'range-diy': BannerSlide(
      image: 'assets/home/mobile/hero/Krayon_DIY_Hero_1125x1710.webp',
      mobileImage: 'assets/home/mobile/hero/Krayon_DIY_Hero_1125x1710.webp',
      title: 'DIY Series Banner',
      ctaLink: '/products/diy-sprays',
    ),
    'range-automotive': BannerSlide(
      image: 'assets/home/mobile/banners/Banna_Automotive_Built_for_Speed_1125x1710.webp',
      mobileImage: 'assets/home/mobile/banners/Banna_Automotive_Built_for_Speed_1125x1710.webp',
      title: 'Automotive Range Banner',
      ctaLink: '/automotive',
    ),
  };

  Future<void> loadHomeData() async {
    _isLoading = true;
    _error = null;
    if (_heroSlides.isEmpty) {
      _heroSlides = _defaultHeroSlides;
    }
    notifyListeners();

    try {
      final results = await Future.wait([
        _apiClient.get(AppConstants.homeConfigEndpoint).catchError((_) => null),
        _apiClient.get(AppConstants.categoriesEndpoint).catchError((_) => null),
        _apiClient.get('${AppConstants.catalogProductsEndpoint}?limit=200').catchError((_) => null),
        _apiClient.get('${AppConstants.catalogBestsellersEndpoint}?per_tab=6').catchError((_) => null),
        _apiClient.get('${AppConstants.catalogBestsellersEndpoint}?need=krayon&per_tab=6').catchError((_) => null),
      ]);

      final dynamic homeRes = results[0];
      if (homeRes is Map) {
        if (homeRes['announcements'] is List) {
          final parsed = (homeRes['announcements'] as List)
              .map((e) => e?.toString().trim() ?? '')
              .where((e) => e.isNotEmpty)
              .toList();
          if (parsed.isNotEmpty) {
            _announcements = parsed;
          }
        }
        if (homeRes['sections'] is List) {
          final List sections = homeRes['sections'];
          final heroSec = sections.whereType<Map>().where((s) => s['type'] == 'hero').firstOrNull;
          if (heroSec != null && heroSec['config'] is Map && heroSec['config']['slides'] is List) {
            final parsedSlides = (heroSec['config']['slides'] as List)
                .whereType<Map>()
                .map((m) => BannerSlide.fromJson(Map<String, dynamic>.from(m)))
                .where((s) => s.image.isNotEmpty || (s.mobileImage ?? '').isNotEmpty)
                .toList();
            if (parsedSlides.isNotEmpty) {
              _heroSlides = parsedSlides;
            }
          }
          final Map<String, BannerSlide> parsedRanges = {};
          for (final s in sections.whereType<Map>()) {
            if (s['type'] == 'range_banner' && s['id'] != null && s['config'] is Map) {
              parsedRanges[s['id'].toString()] = BannerSlide.fromJson(Map<String, dynamic>.from(s['config']));
            }
          }
          if (parsedRanges.isNotEmpty) {
            _rangeBanners = parsedRanges;
          }
        }
      }

      final dynamic catRes = results[1];
      if (catRes is Map && catRes['data'] is List) {
        _categories = (catRes['data'] as List)
            .whereType<Map>()
            .map((m) => CatalogCategory.fromJson(Map<String, dynamic>.from(m)))
            .toList();
      }

      final dynamic prodRes = results[2];
      if (prodRes is Map && prodRes['data'] is List) {
        _allProducts = (prodRes['data'] as List)
            .whereType<Map>()
            .map((m) => Product.fromJson(Map<String, dynamic>.from(m)))
            .toList();
      }

      final dynamic bestRes = results[3];
      if (bestRes is Map && bestRes['data'] is Map) {
        final Map<String, List<Product>> mapped = {};
        (bestRes['data'] as Map).forEach((k, v) {
          if (v is List) {
            mapped[k.toString()] = v.whereType<Map>().map((m) => Product.fromJson(Map<String, dynamic>.from(m))).toList();
          }
        });
        _bestsellersData = mapped;
      }

      final dynamic krayonRes = results[4];
      if (krayonRes is Map && krayonRes['data'] is Map) {
        final Map<String, List<Product>> mapped = {};
        (krayonRes['data'] as Map).forEach((k, v) {
          if (v is List) {
            mapped[k.toString()] = v.whereType<Map>().map((m) => Product.fromJson(Map<String, dynamic>.from(m))).toList();
          }
        });
        _krayonData = mapped;
      }
    } catch (e) {
      _error = 'Could not load live catalog data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';
import '../models/product.dart';
import '../widgets/pdp/pdp_shell.dart';
import 'pdp/anti_rust_pdp_page.dart';
import 'pdp/automotive_pdp_page.dart';
import 'pdp/caps_pdp_page.dart';
import 'pdp/declogger_pdp_page.dart';
import 'pdp/diy_pdp_page.dart';
import 'pdp/fluorescent_pdp_page.dart';
import 'pdp/gloves_pdp_page.dart';
import 'pdp/graffiti_pdp_page.dart';
import 'pdp/heat_resistant_pdp_page.dart';
import 'pdp/lacquer_pdp_page.dart';
import 'pdp/merchandise_pdp_page.dart';
import 'pdp/metallic_pdp_page.dart';
import 'pdp/pre_coat_pdp_page.dart';
import 'pdp/wood_pdp_page.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ApiClient _apiClient = ApiClient();
  static const String _recentlyViewedKey = 'banna_recently_viewed_ids';

  late Product _product;
  List<Product> _sameColorShades = [];
  List<Product> _powerCraftCaps = [];
  List<Product> _diyCategoryColors = [];
  List<Product> _automotiveShades = [];
  List<Product> _preCoats = [];
  List<Product> _recentlyViewed = [];
  List<Product> _bestSellers = [];
  List<Product> _youMightLike = [];
  List<Map<String, dynamic>> _reviews = [];

  @override
  void initState() {
    super.initState();
    _product = widget.product;
    _loadAllPdpData();
  }

  Future<void> _loadAllPdpData() async {
    try {
      final slug = _product.slug;
      if (slug.isNotEmpty) {
        final detailRes = await _apiClient.get('/web/catalog/products/slug/$slug');
        final dynamic payload = detailRes['data'] ?? detailRes['product'] ?? detailRes;
        if (payload is Map<String, dynamic> &&
            (payload['id'] != null || payload['title'] != null)) {
          if (mounted) {
            setState(() => _product = Product.fromJson(payload));
          }
        }
      }
    } catch (_) {}

    await _saveRecentlyViewed(_product);

    final type = _product.pdpType;
    await Future.wait([
      _fetchReviews(),
      _fetchCaps(),
      _fetchBestSellersAndRecommendations(),
      _fetchCategoryShades(type),
      if (type == ProductPdpType.automotive ||
          type == ProductPdpType.lacquer ||
          type == ProductPdpType.preCoat)
        _fetchPreCoats(),
    ]);
  }

  Future<void> _saveRecentlyViewed(Product p) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_recentlyViewedKey);
      List<dynamic> list = raw != null ? jsonDecode(raw) as List<dynamic> : [];
      list.removeWhere((e) => e is Map && e['id'] == p.id);
      list.insert(0, {
        'id': p.id,
        'title': p.title,
        'slug': p.slug,
        'price': p.price,
        'compare_at_price': p.compareAt,
        'primary_image': p.primaryImage,
        'category': p.category,
      });
      if (list.length > 10) list = list.sublist(0, 10);
      await prefs.setString(_recentlyViewedKey, jsonEncode(list));
      final parsed = list
          .whereType<Map<String, dynamic>>()
          .where((m) => m['id'] != p.id)
          .map(Product.fromJson)
          .toList();
      if (mounted) setState(() => _recentlyViewed = parsed);
    } catch (_) {}
  }

  Future<void> _fetchReviews() async {
    try {
      final res =
          await _apiClient.get('/web/catalog/products/${_product.id}/reviews');
      if (res['data'] is List && mounted) {
        setState(() {
          _reviews = List<Map<String, dynamic>>.from(res['data']);
        });
      }
    } catch (_) {}
  }

  Future<void> _fetchCaps() async {
    try {
      final res = await _apiClient
          .get('/web/catalog/products?category_slug=actuator-caps&limit=20');
      if (res['data'] is List && mounted) {
        setState(() {
          _powerCraftCaps = (res['data'] as List)
              .map((e) => Product.fromJson(e as Map<String, dynamic>))
              .toList();
        });
      }
    } catch (_) {}
  }

  Future<void> _fetchPreCoats() async {
    try {
      final res = await _apiClient
          .get('/web/catalog/products?category_slug=pre-coat&limit=10');
      if (res['data'] is List && mounted) {
        setState(() {
          _preCoats = (res['data'] as List)
              .map((e) => Product.fromJson(e as Map<String, dynamic>))
              .toList();
        });
      }
    } catch (_) {}
  }

  Future<void> _fetchCategoryShades(ProductPdpType type) async {
    String? catSlug;
    switch (type) {
      case ProductPdpType.wood:
        catSlug = 'wood-polish-spray';
        break;
      case ProductPdpType.metallic:
        catSlug = 'metallic-range';
        break;
      case ProductPdpType.fluorescent:
        catSlug = 'fluorescent-shades';
        break;
      case ProductPdpType.diy:
        catSlug = 'diy-sprays';
        break;
      case ProductPdpType.automotive:
        catSlug = 'automotive-sprays';
        break;
      case ProductPdpType.merchandise:
        catSlug = 'merchandise';
        break;
      case ProductPdpType.graffiti:
        catSlug = 'graffiti-spray-paint';
        break;
      default:
        final cs = _product.categorySlug ?? '';
        catSlug = cs.isNotEmpty ? cs : null;
    }
    if (catSlug == null || catSlug.isEmpty) return;

    try {
      final res = await _apiClient
          .get('/web/catalog/products?category_slug=$catSlug&limit=40');
      if (res['data'] is List && mounted) {
        final items = (res['data'] as List)
            .map((e) => Product.fromJson(e as Map<String, dynamic>))
            .where((item) => item.id != _product.id && item.slug != _product.slug)
            .toList();
        setState(() {
          if (type == ProductPdpType.diy ||
              type == ProductPdpType.fluorescent) {
            _diyCategoryColors = items;
          } else if (type == ProductPdpType.automotive) {
            _automotiveShades = items;
          } else {
            _sameColorShades = items;
          }
        });
      }
    } catch (_) {}
  }

  Future<void> _fetchBestSellersAndRecommendations() async {
    try {
      final res =
          await _apiClient.get('/web/catalog/products?limit=24');
      if (res['data'] is List && mounted) {
        final all = (res['data'] as List)
            .map((e) => Product.fromJson(e as Map<String, dynamic>))
            .where((item) => item.id != _product.id && item.slug != _product.slug)
            .toList();
        setState(() {
          _bestSellers = all.take(10).toList();
          _youMightLike = all.reversed.take(10).toList();
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final data = PdpPageData(
      product: _product,
      sameColorShades: _sameColorShades,
      powerCraftCaps: _powerCraftCaps,
      diyCategoryColors: _diyCategoryColors,
      automotiveShades: _automotiveShades,
      preCoats: _preCoats,
      recentlyViewed: _recentlyViewed,
      bestSellers: _bestSellers,
      youMightLike: _youMightLike,
      reviews: _reviews,
    );

    switch (_product.pdpType) {
      case ProductPdpType.caps:
        return CapsPdpPage(data: data);
      case ProductPdpType.gloves:
        return GlovesPdpPage(data: data);
      case ProductPdpType.declogger:
        return DecloggerPdpPage(data: data);
      case ProductPdpType.antiRust:
        return AntiRustPdpPage(data: data);
      case ProductPdpType.wood:
        return WoodPdpPage(data: data);
      case ProductPdpType.metallic:
        return MetallicPdpPage(data: data);
      case ProductPdpType.diy:
        return DiyPdpPage(data: data);
      case ProductPdpType.fluorescent:
        return FluorescentPdpPage(data: data);
      case ProductPdpType.heatResistant:
        return HeatResistantPdpPage(data: data);
      case ProductPdpType.automotive:
        return AutomotivePdpPage(data: data);
      case ProductPdpType.lacquer:
        return LacquerPdpPage(data: data);
      case ProductPdpType.preCoat:
        return PreCoatPdpPage(data: data);
      case ProductPdpType.merchandise:
        return MerchandisePdpPage(data: data);
      case ProductPdpType.graffiti:
        return GraffitiPdpPage(data: data);
    }
  }
}

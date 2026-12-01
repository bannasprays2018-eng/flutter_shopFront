import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/product.dart';

/// Shared storefront wishlist state mirroring `banna-sprays/lib/store/wishlist.ts`.
///
/// Supports authenticated server sync (`/web/wishlist/*`) as well as guest
/// local persistence via `SharedPreferences` (`AppConstants.keyWishlist`).
class WishlistProvider with ChangeNotifier {
  final ApiClient _apiClient;

  List<String> _ids = [];
  List<Product> _items = [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  DateTime? _lastSyncTime;
  bool? _lastAuthState;

  WishlistProvider({ApiClient? apiClient, bool preloadLocal = true})
      : _apiClient = apiClient ?? ApiClient() {
    if (preloadLocal) {
      loadLocalGuestIds();
    }
  }

  List<String> get ids => List.unmodifiable(_ids);
  List<Product> get items => List.unmodifiable(_items);
  int get count => _items.isNotEmpty ? _items.length : _ids.length;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  bool contains(String productId) => _ids.contains(productId);

  Future<void> loadLocalGuestIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(AppConstants.keyWishlist);
      if (stored != null) {
        _ids = stored.where((id) => id.trim().isNotEmpty).toSet().toList();
        notifyListeners();
      }
    } catch (_) {
      // Ignore storage failures in test / restricted environments.
    }
  }

  Future<void> _saveLocalGuestIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(AppConstants.keyWishlist, _ids);
    } catch (_) {}
  }

  Future<void> sync({
    required bool isAuthenticated,
    List<Product> catalogFallback = const [],
    bool force = false,
  }) async {
    if (_lastAuthState != null && _lastAuthState != isAuthenticated) {
      _lastSyncTime = null;
    }
    _lastAuthState = isAuthenticated;

    if (!force &&
        _hasLoaded &&
        _lastSyncTime != null &&
        DateTime.now().difference(_lastSyncTime!) <
            const Duration(seconds: 30) &&
        (isAuthenticated || _ids.isEmpty || _items.length == _ids.length)) {
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (isAuthenticated) {
        final dynamic res = await _apiClient.get('/web/wishlist');
        final List<String> parsedIds = [];
        final List<Product> parsedItems = [];

        if (res is Map) {
          if (res['ids'] is List) {
            for (final id in res['ids'] as List) {
              final s = id?.toString().trim() ?? '';
              if (s.isNotEmpty && !parsedIds.contains(s)) {
                parsedIds.add(s);
              }
            }
          }
          final rawList = res['items'] ?? res['data'];
          if (rawList is List) {
            for (final raw in rawList) {
              if (raw is Map) {
                final product = Product.fromJson(Map<String, dynamic>.from(raw));
                parsedItems.add(product);
                if (product.id.isNotEmpty && !parsedIds.contains(product.id)) {
                  parsedIds.add(product.id);
                }
              }
            }
          }
        }

        _ids = parsedIds;
        if (parsedItems.isNotEmpty) {
          _items = parsedItems;
        } else if (parsedIds.isNotEmpty && catalogFallback.isNotEmpty) {
          _items = _resolveFromProducts(parsedIds, catalogFallback);
        } else {
          _items = [];
        }
        _lastSyncTime = DateTime.now();
        _hasLoaded = true;
      } else {
        await loadLocalGuestIds();
        if (_ids.isEmpty) {
          _items = [];
        } else {
          final Map<String, Product> byId = {
            for (final p in _items) p.id: p,
            for (final p in catalogFallback) p.id: p,
          };

          final bool missingAny = _ids.any((id) => !byId.containsKey(id));
          if (missingAny) {
            final dynamic res = await _apiClient
                .get('${AppConstants.catalogProductsEndpoint}?limit=200');
            if (res is Map && res['data'] is List) {
              for (final raw in res['data'] as List) {
                if (raw is Map) {
                  final p = Product.fromJson(Map<String, dynamic>.from(raw));
                  if (p.id.isNotEmpty) {
                    byId[p.id] = p;
                  }
                }
              }
            }
          }

          _items = _ids
              .where((id) => byId.containsKey(id))
              .map((id) => byId[id]!)
              .toList();
        }
        _lastSyncTime = DateTime.now();
        _hasLoaded = true;
      }
    } catch (e) {
      _error = 'Could not load wishlist items';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Product> _resolveFromProducts(
    List<String> targetIds,
    List<Product> source,
  ) {
    final byId = {for (final p in source) p.id: p};
    return targetIds
        .where((id) => byId.containsKey(id))
        .map((id) => byId[id]!)
        .toList();
  }

  Future<bool> toggle(
    String productId, {
    required bool isAuthenticated,
    Product? product,
  }) async {
    if (productId.trim().isEmpty) return false;

    final previousIds = List<String>.from(_ids);
    final previousItems = List<Product>.from(_items);
    final bool wasWishlisted = _ids.contains(productId);

    if (wasWishlisted) {
      _ids = _ids.where((id) => id != productId).toList();
      _items = _items.where((p) => p.id != productId).toList();
    } else {
      _ids = [..._ids, productId];
      if (product != null && _items.every((p) => p.id != product.id)) {
        _items = [..._items, product];
      }
    }
    notifyListeners();

    if (isAuthenticated) {
      try {
        final dynamic res = await _apiClient.post('/web/wishlist/toggle', {
          'productId': productId,
        });
        if (res is Map && res['ids'] is List) {
          _ids = (res['ids'] as List)
              .map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList();
        }
        await sync(isAuthenticated: true, force: true);
        return _ids.contains(productId);
      } catch (e) {
        _ids = previousIds;
        _items = previousItems;
        _error = 'Could not update wishlist';
        notifyListeners();
        return wasWishlisted;
      }
    } else {
      await _saveLocalGuestIds();
      return !wasWishlisted;
    }
  }

  Future<void> remove(
    String productId, {
    required bool isAuthenticated,
  }) async {
    if (!_ids.contains(productId) && _items.every((p) => p.id != productId)) {
      return;
    }

    final previousIds = List<String>.from(_ids);
    final previousItems = List<Product>.from(_items);

    _ids = _ids.where((id) => id != productId).toList();
    _items = _items.where((p) => p.id != productId).toList();
    notifyListeners();

    if (isAuthenticated) {
      try {
        final dynamic res = await _apiClient.delete('/web/wishlist/$productId');
        if (res is Map && res['ids'] is List) {
          _ids = (res['ids'] as List)
              .map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList();
        }
        notifyListeners();
      } catch (_) {
        _ids = previousIds;
        _items = previousItems;
        _error = 'Could not remove item from wishlist';
        notifyListeners();
      }
    } else {
      await _saveLocalGuestIds();
    }
  }

  Future<void> mergeGuestWishlistToAccount() async {
    List<String> guestIds = List<String>.from(_ids);
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(AppConstants.keyWishlist) ?? const [];
      for (final id in stored) {
        if (id.isNotEmpty && !guestIds.contains(id)) {
          guestIds.add(id);
        }
      }
      if (guestIds.isNotEmpty) {
        await _apiClient.post('/web/wishlist/merge', {'ids': guestIds});
        await prefs.remove(AppConstants.keyWishlist);
      }
    } catch (_) {}
    await sync(isAuthenticated: true, force: true);
  }

  Future<void> clear({bool clearPrefs = true}) async {
    _ids = [];
    _items = [];
    _hasLoaded = false;
    _lastSyncTime = null;
    _error = null;
    if (clearPrefs) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(AppConstants.keyWishlist);
      } catch (_) {}
    }
    notifyListeners();
  }
}

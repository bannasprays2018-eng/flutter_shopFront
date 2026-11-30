import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/product.dart';
import 'product_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const String _recentSearchesKey = 'banna_recent_searches';

  static const List<String> _trendingTags = [
    'Heat Resistant',
    'Anti Rust',
    'Chrome Finish',
    'Gold Spray',
    'Wood Polish',
    'Car Scratch',
    'Clear Lacquer',
    'Primer',
  ];

  static const List<Map<String, String>> _popularLinks = [
    {'label': 'Fix a Car Scratch', 'category': 'Automotive', 'query': 'Car'},
    {'label': 'Stop Rust & protect metal', 'category': 'Anti-Rust', 'query': 'Anti Rust'},
    {'label': 'DIY Spray paints for every project', 'category': 'Krayon DIY', 'query': 'Krayon'},
    {'label': 'Metallic Finish Sprays', 'category': 'Krayon Range', 'query': 'Metallic'},
    {'label': 'Heat Resistant Coating', 'category': 'High Temp', 'query': 'Heat Resistant'},
    {'label': 'Wood Polish & Restore', 'category': 'Surface Care', 'query': 'Wood'},
    {'label': 'Graffiti Spray Cans & Caps', 'category': 'Pro Series', 'query': 'Art Series'},
  ];

  final ApiClient _apiClient = ApiClient();
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  Timer? _debounce;
  String _query = '';
  bool _loading = false;
  List<Product> _results = [];
  List<String> _recentSearches = [];

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_recentSearchesKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List && mounted) {
          setState(() {
            _recentSearches = decoded.map((e) => e.toString()).toList();
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _saveRecentSearch(String term) async {
    final trimmed = term.trim();
    if (trimmed.isEmpty) return;
    final next = [
      trimmed,
      ..._recentSearches.where((item) => item.toLowerCase() != trimmed.toLowerCase()),
    ].take(6).toList();
    setState(() => _recentSearches = next);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_recentSearchesKey, jsonEncode(next));
    } catch (_) {}
  }

  Future<void> _removeRecentSearch(String term) async {
    final next = _recentSearches.where((item) => item != term).toList();
    setState(() => _recentSearches = next);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_recentSearchesKey, jsonEncode(next));
    } catch (_) {}
  }

  Future<void> _clearRecentSearches() async {
    setState(() => _recentSearches = []);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_recentSearchesKey);
    } catch (_) {}
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
    _debounce?.cancel();

    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _results = [];
        _loading = false;
      });
      return;
    }

    setState(() => _loading = true);
    _debounce = Timer(const Duration(milliseconds: 280), () async {
      try {
        final encoded = Uri.encodeQueryComponent(trimmed);
        final res = await _apiClient.get('${AppConstants.catalogProductsEndpoint}?search=$encoded&limit=100');
        final List<Product> mapped = [];
        if (res is Map && res['data'] is List) {
          for (final item in res['data'] as List) {
            if (item is Map) {
              mapped.add(Product.fromJson(Map<String, dynamic>.from(item)));
            }
          }
        }
        if (mounted && _controller.text.trim() == trimmed) {
          setState(() {
            _results = mapped;
            _loading = false;
          });
        }
      } catch (_) {
        if (mounted) {
          setState(() {
            _results = [];
            _loading = false;
          });
        }
      }
    });
  }

  void _applySearchTerm(String term) {
    _controller.text = term;
    _controller.selection = TextSelection.fromPosition(TextPosition(offset: term.length));
    _onQueryChanged(term);
    _saveRecentSearch(term);
    _focusNode.requestFocus();
  }

  void _clearSearch() {
    _debounce?.cancel();
    _controller.clear();
    setState(() {
      _query = '';
      _results = [];
      _loading = false;
    });
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = _query.trim();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Container(
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF171717),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              onChanged: _onQueryChanged,
              onSubmitted: (val) {
                if (val.trim().isNotEmpty) _saveRecentSearch(val);
              },
              style: const TextStyle(color: Colors.white, fontSize: 13.5),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search any product, shade, or brand...',
                hintStyle: const TextStyle(color: Color(0xFF737373), fontSize: 13),
                border: InputBorder.none,
                prefixIcon: const Icon(LucideIcons.search, size: 17, color: Color(0xFFA3A3A3)),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(LucideIcons.x, size: 16, color: Color(0xFFA3A3A3)),
                        onPressed: _clearSearch,
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      body: trimmed.isEmpty ? _buildDiscoveryView() : _buildResultsView(trimmed),
    );
  }

  Widget _buildDiscoveryView() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_recentSearches.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(LucideIcons.clock, size: 14, color: Color(0xFFA3A3A3)),
                  SizedBox(width: 6),
                  Text(
                    'RECENT SEARCHES',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: Color(0xFFA3A3A3),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: _clearRecentSearches,
                child: const Text(
                  'Clear all',
                  style: TextStyle(fontSize: 11.5, color: AppColors.primary, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _recentSearches.map((term) {
              return Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF141416),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                ),
                child: InkWell(
                  onTap: () => _applySearchTerm(term),
                  borderRadius: BorderRadius.circular(999),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          term,
                          style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => _removeRecentSearch(term),
                          child: const Icon(LucideIcons.x, size: 13, color: Color(0xFF737373)),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
        ],

        // Trending Searches
        const Row(
          children: [
            Icon(LucideIcons.trendingUp, size: 14, color: AppColors.primary),
            SizedBox(width: 6),
            Text(
              'TRENDING SEARCHES',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: Color(0xFFA3A3A3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _trendingTags.map((tag) {
            return InkWell(
              onTap: () => _applySearchTerm(tag),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF141416),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                ),
                child: Text(
                  tag,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE5E5E5),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 26),

        // Popular Categories / Quick Links
        const Row(
          children: [
            Icon(LucideIcons.sparkles, size: 14, color: Color(0xFFFBBF24)),
            SizedBox(width: 6),
            Text(
              'POPULAR CATEGORIES',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: Color(0xFFA3A3A3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final item in _popularLinks)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF121215),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: ListTile(
              onTap: () => _applySearchTerm(item['query']!),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              title: Text(
                item['label']!,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              subtitle: Text(
                item['category']!,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              trailing: const Icon(LucideIcons.chevronRight, size: 18, color: Color(0xFF737373)),
            ),
          ),
      ],
    );
  }

  Widget _buildResultsView(String trimmed) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.packageSearch, size: 44, color: Color(0xFF525252)),
              const SizedBox(height: 14),
              Text(
                'No products found for "$trimmed"',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Try searching by shade name, car brand, or category.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: Color(0xFFA3A3A3)),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: _clearSearch,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Clear Search'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Text(
            '${_results.length} Result${_results.length == 1 ? '' : 's'} for "$trimmed"',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFFA3A3A3),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: _results.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, idx) {
              final prod = _results[idx];
              return Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF121215),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    _saveRecentSearch(trimmed);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ProductDetailScreen(product: prod)),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 64,
                            height: 64,
                            color: const Color(0xFF1A1A1D),
                            child: prod.primaryImage != null && prod.primaryImage!.isNotEmpty
                                ? Image.network(
                                    prod.primaryImage!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      LucideIcons.sprayCan,
                                      color: Color(0xFF737373),
                                    ),
                                  )
                                : const Icon(LucideIcons.sprayCan, color: Color(0xFF737373)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                prod.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                prod.category ?? 'Spray Paint',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFFA3A3A3),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  Text(
                                    '₹${prod.price.round()}',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                  if (prod.compareAt != null && prod.compareAt! > prod.price) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      '₹${prod.compareAt!.round()}',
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
                        const Icon(LucideIcons.arrowRight, size: 16, color: Color(0xFF737373)),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

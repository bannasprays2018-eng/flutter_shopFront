import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/customer_order.dart';
import '../providers/auth_provider.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/common/shopfront_bottom_nav.dart';
import '../widgets/common/shopfront_footer.dart';
import 'login_screen.dart';
import 'order_detail_screen.dart';
import 'search_screen.dart';

/// Order history screen mirroring `banna-sprays/app/account/orders/page.tsx`
/// and `banna-sprays/components/account/order-filters.tsx`.
class OrdersScreen extends StatefulWidget {
  final ApiClient? apiClient;
  final bool? isAuthenticatedOverride;

  const OrdersScreen({
    super.key,
    this.apiClient,
    this.isAuthenticatedOverride,
  });

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  static const String _ratingsKey = 'banna_order_ratings';

  late final ApiClient _apiClient;
  final TextEditingController _searchController = TextEditingController();

  List<CustomerOrder> _orders = [];
  Map<String, int> _ratings = {};
  bool _loading = true;
  String? _error;
  String _statusFilter = 'all'; // 'all' | 'on_the_way' | 'delivered' | 'cancelled'
  String _timeFilter = 'all'; // 'all' | 'last_30_days' | '2026' | '2025'
  String _searchQuery = '';
  bool _initialLoadTriggered = false;

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient ?? ApiClient();
    _loadRatings();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialLoadTriggered) {
      _initialLoadTriggered = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_resolveIsAuthenticated(listen: false)) {
          _fetchOrders();
        } else {
          setState(() => _loading = false);
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _resolveIsAuthenticated({bool listen = true}) {
    if (widget.isAuthenticatedOverride != null) {
      return widget.isAuthenticatedOverride!;
    }
    try {
      return Provider.of<AuthProvider>(context, listen: listen)
          .isAuthenticated;
    } catch (_) {
      return false;
    }
  }

  Future<void> _loadRatings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_ratingsKey);
      if (raw != null && mounted) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          setState(() {
            _ratings = decoded.map(
              (k, v) => MapEntry(k.toString(), (v is num) ? v.toInt() : 0),
            );
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _saveRating(String orderId, int stars) async {
    final next = Map<String, int>.from(_ratings);
    next[orderId] = stars;
    setState(() => _ratings = next);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_ratingsKey, jsonEncode(next));
    } catch (_) {}
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Thank you for rating your delivery $stars stars!'),
        backgroundColor: AppColors.surfaceElevated,
      ),
    );
  }

  Future<void> _fetchOrders() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await _apiClient.get('/web/orders');
      if (!mounted) return;

      final List<CustomerOrder> parsed = [];
      final rawList = res is List
          ? res
          : (res is Map && res['data'] is List ? res['data'] as List : const []);
      for (final raw in rawList) {
        if (raw is Map) {
          parsed.add(CustomerOrder.fromJson(Map<String, dynamic>.from(raw)));
        }
      }

      setState(() {
        _orders = parsed;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  String _formatOrderDate(String raw) {
    if (raw.isEmpty) return '';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final day = dt.day;
    final month = months[dt.month - 1];
    final year = dt.year;
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'pm' : 'am';
    return '$day $month $year, ${hour12.toString().padLeft(2, '0')}:$min $ampm';
  }

  int _statusCount(String key) {
    switch (key) {
      case 'on_the_way':
        return _orders.where((o) => o.isOnTheWay).length;
      case 'delivered':
        return _orders.where((o) => o.isDelivered).length;
      case 'cancelled':
        return _orders.where((o) => o.isCancelled).length;
      case 'all':
      default:
        return _orders.length;
    }
  }

  List<CustomerOrder> get _filteredOrders {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    final q = _searchQuery.trim().toLowerCase();

    return _orders.where((o) {
      if (_statusFilter == 'delivered' && !o.isDelivered) return false;
      if (_statusFilter == 'on_the_way' && !o.isOnTheWay) return false;
      if (_statusFilter == 'cancelled' && !o.isCancelled) return false;

      if (_timeFilter != 'all') {
        final dt = DateTime.tryParse(o.createdAt);
        if (dt == null) return false;
        if (_timeFilter == 'last_30_days' && dt.isBefore(thirtyDaysAgo)) {
          return false;
        }
        if (_timeFilter == '2026' && dt.year != 2026) return false;
        if (_timeFilter == '2025' && dt.year != 2025) return false;
      }

      if (q.isNotEmpty) {
        final matchOrder = o.orderNumber.toLowerCase().contains(q);
        final matchProduct = o.items.any(
          (i) => i.productName.toLowerCase().contains(q),
        );
        if (!matchOrder && !matchProduct) return false;
      }

      return true;
    }).toList();
  }

  void _openOrderDetail(CustomerOrder order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderDetailScreen(
          orderId: order.id,
          initialOrder: order,
          apiClient: _apiClient,
        ),
      ),
    );
  }

  void _openHelpDialog([CustomerOrder? order]) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF141416),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
        title: const Row(
          children: [
            Icon(LucideIcons.helpCircle, color: AppColors.primary, size: 20),
            SizedBox(width: 8),
            Text(
              'Need Help with Your Order?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        content: Text(
          order != null
              ? 'For questions about Order #${order.orderNumber}, delivery status, or refunds, contact support@bannasprays.com.'
              : 'For order support, returns, or delivery help, contact support@bannasprays.com.',
          style: const TextStyle(
            color: Color(0xFFD4D4D4),
            fontSize: 13,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(
                const ClipboardData(text: 'support@bannasprays.com'),
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Support email copied'),
                  backgroundColor: AppColors.surfaceElevated,
                ),
              );
            },
            child: const Text(
              'Copy email',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _openRatingSheet(CustomerOrder order) {
    int selected = _ratings[order.id] ?? 0;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF121214),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (_, setModalState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Rate Order #${order.orderNumber}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'How was your delivery and product experience?',
                      style: TextStyle(fontSize: 12.5, color: Color(0xFFA3A3A3)),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final star = index + 1;
                        final filled = star <= selected;
                        return IconButton(
                          onPressed: () =>
                              setModalState(() => selected = star),
                          icon: Icon(
                            filled ? Icons.star : Icons.star_border,
                            size: 34,
                            color: filled
                                ? AppColors.starGold
                                : const Color(0xFF525252),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: selected == 0
                            ? null
                            : () {
                                Navigator.pop(sheetCtx);
                                _saveRating(order.id, selected);
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Submit Rating',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAuth = _resolveIsAuthenticated(listen: true);
    final filtered = _filteredOrders;
    final hasFilters = _statusFilter != 'all' ||
        _timeFilter != 'all' ||
        _searchQuery.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF020202),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(52),
        child: SafeArea(
          bottom: false,
          child: ShopfrontAppBar(
            leading: IconButton(
              icon: const Icon(
                LucideIcons.arrowLeft,
                color: Colors.white,
                size: 20,
              ),
              onPressed: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.pop(context);
                } else {
                  Navigator.of(context).pushReplacementNamed('/');
                }
              },
            ),
          ),
        ),
      ),
      body: !isAuth
          ? _buildSignedOutView(context)
          : RefreshIndicator(
              onRefresh: _fetchOrders,
              color: AppColors.primary,
              backgroundColor: AppColors.surface,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              const Text(
                                'Orders',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.6,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '(${_orders.length})',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFA3A3A3),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          // Search order by ID or product...
                          TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() => _searchQuery = v),
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: Colors.white,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search order by ID or product...',
                              hintStyle: const TextStyle(
                                color: Color(0xFF737373),
                                fontSize: 13,
                              ),
                              prefixIcon: const Icon(
                                LucideIcons.search,
                                size: 17,
                                color: Color(0xFFA3A3A3),
                              ),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                      icon: const Icon(
                                        LucideIcons.xCircle,
                                        size: 16,
                                        color: Color(0xFFA3A3A3),
                                      ),
                                    )
                                  : null,
                              filled: true,
                              fillColor: const Color(0xFF121212),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.12),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Status Filters
                          SizedBox(
                            height: 36,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                for (final opt in const [
                                  ('all', 'All Orders'),
                                  ('on_the_way', 'On the way'),
                                  ('delivered', 'Delivered'),
                                  ('cancelled', 'Cancelled'),
                                ])
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      selected: _statusFilter == opt.$1,
                                      onSelected: (_) => setState(
                                        () => _statusFilter = opt.$1,
                                      ),
                                      label: Text(
                                        '${opt.$2} (${_statusCount(opt.$1)})',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: _statusFilter == opt.$1
                                              ? Colors.white
                                              : const Color(0xFFA3A3A3),
                                        ),
                                      ),
                                      backgroundColor: const Color(0xFF121212),
                                      selectedColor: AppColors.primary,
                                      side: BorderSide(
                                        color: _statusFilter == opt.$1
                                            ? AppColors.primary
                                            : Colors.white
                                                .withValues(alpha: 0.12),
                                      ),
                                      showCheckmark: false,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Order Time Filters
                          SizedBox(
                            height: 32,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                for (final opt in const [
                                  ('all', 'All Time'),
                                  ('last_30_days', 'Last 30 days'),
                                  ('2026', '2026'),
                                  ('2025', '2025'),
                                ])
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: InkWell(
                                      onTap: () =>
                                          setState(() => _timeFilter = opt.$1),
                                      borderRadius: BorderRadius.circular(999),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _timeFilter == opt.$1
                                              ? Colors.white
                                                  .withValues(alpha: 0.14)
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: _timeFilter == opt.$1
                                                ? Colors.white
                                                    .withValues(alpha: 0.35)
                                                : Colors.white
                                                    .withValues(alpha: 0.10),
                                          ),
                                        ),
                                        child: Text(
                                          opt.$2,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: _timeFilter == opt.$1
                                                ? Colors.white
                                                : const Color(0xFF8E8E93),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_loading)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 72),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    )
                  else if (_error != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444)
                                .withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFEF4444)
                                  .withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Unable to load orders',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFF87171),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _error!,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFFFCA5A5),
                                ),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                onPressed: _fetchOrders,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFEF4444),
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(LucideIcons.rotateCcw, size: 14),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else if (filtered.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 40,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF121212),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.10),
                            ),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                LucideIcons.package,
                                size: 42,
                                color: Color(0xFF737373),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'No orders found',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                hasFilters
                                    ? 'No orders match your search or filter criteria. Try clearing filters.'
                                    : "You haven't placed any orders yet. Discover our premium spray paints and equipment.",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFFA3A3A3),
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 18),
                              if (hasFilters)
                                OutlinedButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _searchQuery = '';
                                      _statusFilter = 'all';
                                      _timeFilter = 'all';
                                    });
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: BorderSide(
                                      color:
                                          Colors.white.withValues(alpha: 0.2),
                                    ),
                                  ),
                                  child: const Text('Clear Filters'),
                                )
                              else
                                ElevatedButton(
                                  onPressed: () => Navigator.of(context)
                                      .popUntil((r) => r.isFirst),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    'Browse Products',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                      sliver: SliverList.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (_, idx) =>
                            _buildOrderCard(context, filtered[idx]),
                      ),
                    ),
                  const SliverToBoxAdapter(child: ShopfrontFooter()),
                ],
              ),
            ),
      bottomNavigationBar: ShopfrontBottomNav(
        currentIndex: 4,
        activeRoute: '/account/orders',
        onTabSelected: (idx) {
          if (idx == 0) {
            Navigator.of(context).popUntil((r) => r.isFirst);
          } else if (idx == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            );
          }
        },
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, CustomerOrder order) {
    final bool isDelivered = order.isDelivered;
    final bool isCancelled = order.isCancelled;
    final int currentRating = _ratings[order.id] ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row: Status & Placed At vs Total & Chevron
                InkWell(
                  onTap: () => _openOrderDetail(order),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  isDelivered
                                      ? 'Order delivered'
                                      : isCancelled
                                          ? 'Order cancelled'
                                          : 'Order in progress',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: isDelivered
                                        ? Colors.white
                                        : isCancelled
                                            ? const Color(0xFFF87171)
                                            : const Color(0xFFFBBF24),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  isDelivered
                                      ? LucideIcons.checkCircle2
                                      : isCancelled
                                          ? LucideIcons.xCircle
                                          : LucideIcons.clock,
                                  size: 15,
                                  color: isDelivered
                                      ? const Color(0xFF10B981)
                                      : isCancelled
                                          ? const Color(0xFFF87171)
                                          : const Color(0xFFFBBF24),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 6,
                              children: [
                                Text(
                                  'Placed at ${_formatOrderDate(order.createdAt)}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFFA3A3A3),
                                  ),
                                ),
                                const Text(
                                  '•',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF525252),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _openHelpDialog(order),
                                  child: const Text(
                                    'Need help?',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFD4D4D4),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '₹${order.totalAmount.round()}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 2),
                              const Icon(
                                LucideIcons.chevronRight,
                                size: 16,
                                color: Color(0xFFA3A3A3),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${order.itemsCount} item${order.itemsCount > 1 ? 's' : ''}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFFA3A3A3),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Product Thumbnails strip
                if (order.items.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 60,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: order.items.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, idx) {
                        final item = order.items[idx];
                        return GestureDetector(
                          onTap: () => _openOrderDetail(order),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.04),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.08),
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: item.imageUrl != null &&
                                        item.imageUrl!.isNotEmpty
                                    ? Image.network(
                                        item.imageUrl!,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(
                                          LucideIcons.package,
                                          size: 22,
                                          color: Color(0xFF737373),
                                        ),
                                      )
                                    : const Icon(
                                        LucideIcons.package,
                                        size: 22,
                                        color: Color(0xFF737373),
                                      ),
                              ),
                              if (item.quantity > 1)
                                Positioned(
                                  top: -4,
                                  right: -4,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: const Color(0xFF121212),
                                      ),
                                    ),
                                    child: Text(
                                      '${item.quantity}',
                                      style: const TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],

                // Cancelled Order Refund Preview Card
                if (isCancelled) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161820),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.10),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text.rich(
                                TextSpan(
                                  text: 'Amount: ',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFD4D4D4),
                                  ),
                                  children: [
                                    TextSpan(
                                      text: '₹${order.totalAmount.round()}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF34D399),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Initiated on: ${_formatOrderDate(order.createdAt).split(',').first}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFFA3A3A3),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF10B981).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: const Color(0xFF10B981)
                                  .withValues(alpha: 0.30),
                            ),
                          ),
                          child: const Text(
                            'COMPLETED',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF34D399),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Bottom Action Row
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
            ),
            child: isCancelled
                ? InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${order.items.length} item(s) added to cart',
                          ),
                          backgroundColor: AppColors.surfaceElevated,
                        ),
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 13),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            LucideIcons.rotateCcw,
                            size: 15,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Order Again',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : IntrinsicHeight(
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: isDelivered
                                ? () => _openRatingSheet(order)
                                : () => _openOrderDetail(order),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (isDelivered)
                                    Icon(
                                      currentRating > 0
                                          ? Icons.star
                                          : LucideIcons.star,
                                      size: 15,
                                      color: AppColors.starGold,
                                    )
                                  else
                                    const Icon(
                                      LucideIcons.truck,
                                      size: 15,
                                      color: AppColors.starGold,
                                    ),
                                  const SizedBox(width: 6),
                                  Text(
                                    isDelivered
                                        ? (currentRating > 0
                                            ? 'Your rating ($currentRating★)'
                                            : 'Rate order')
                                        : 'Track order',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFD4D4D4),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        VerticalDivider(
                          width: 1,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${order.items.length} item(s) added to cart',
                                  ),
                                  backgroundColor: AppColors.surfaceElevated,
                                ),
                              );
                            },
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 13),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    LucideIcons.rotateCcw,
                                    size: 14,
                                    color: AppColors.primary,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Order Again',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignedOutView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                LucideIcons.package,
                size: 32,
                color: Color(0xFFA3A3A3),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Sign in to view your orders',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Track live shipments, review items, and reorder your favourite sprays.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFFA3A3A3)),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'SIGN IN / REGISTER',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

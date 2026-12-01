import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/customer_order.dart';
import '../providers/auth_provider.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/common/shopfront_bottom_nav.dart';
import 'search_screen.dart';

/// Detailed order view & live shipment tracking mirroring
/// `banna-sprays/app/account/orders/detail/page.tsx`.
class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  final CustomerOrder? initialOrder;
  final ApiClient? apiClient;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
    this.initialOrder,
    this.apiClient,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late final ApiClient _apiClient;
  CustomerOrder? _order;
  OrderTrackingData? _trackData;
  bool _loading = true;
  bool _trackingLoading = false;
  String? _error;
  String? _trackingError;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient ?? ApiClient();
    _order = widget.initialOrder;
    _fetchOrderDetail();
  }

  Future<void> _fetchOrderDetail() async {
    setState(() {
      _loading = _order == null;
      _error = null;
      _trackingError = null;
    });

    try {
      final res = await _apiClient.get('/web/orders/${widget.orderId}');
      if (!mounted) return;
      if (res is Map) {
        final detail = CustomerOrder.fromJson(Map<String, dynamic>.from(res));
        setState(() {
          _order = detail;
          _loading = false;
        });

        if (detail.orderNumber.isNotEmpty) {
          _fetchTracking(detail.orderNumber);
        }
      } else {
        setState(() {
          _error = 'Order not found';
          _loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (_order == null) {
          _error = e.toString().replaceFirst('Exception: ', '');
        }
        _loading = false;
      });
    }
  }

  Future<void> _fetchTracking(String orderNumber) async {
    setState(() {
      _trackingLoading = true;
      _trackingError = null;
    });
    try {
      final res = await _apiClient.get(
        '/web/orders/track?order_number=${Uri.encodeComponent(orderNumber)}',
      );
      if (!mounted) return;
      if (res is Map) {
        setState(() {
          _trackData = OrderTrackingData.fromJson(
            Map<String, dynamic>.from(res),
          );
          _trackingLoading = false;
        });
      } else {
        setState(() => _trackingLoading = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _trackingError = 'Live tracking updates are temporarily unavailable.';
        _trackingLoading = false;
      });
    }
  }

  String _formatDate(String raw) {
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
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatAddress(dynamic addr) {
    if (addr == null) return 'Address not provided';
    if (addr is String) return addr;
    if (addr is Map) {
      final l1 = (addr['address_line_1'] ?? '').toString();
      var l2 = (addr['address_line_2'] ?? '').toString();
      var landmark = '';
      if (l2.contains('|')) {
        final parts = l2.split('|');
        l2 = parts[0].trim();
        landmark = parts.length > 1 ? parts[1].trim() : '';
      }
      final city = (addr['city'] ?? '').toString();
      final state = (addr['state'] ?? '').toString();
      final pincode = (addr['pincode'] ?? '').toString();
      return [
        l1,
        l2,
        if (landmark.isNotEmpty) 'Near $landmark',
        city,
        state,
        pincode,
        'India',
      ].where((s) => s.trim().isNotEmpty).join(', ');
    }
    return 'Address not provided';
  }

  String _userFallbackName(BuildContext context) {
    try {
      return Provider.of<AuthProvider>(context, listen: false).user?.name ??
          'Customer';
    } catch (_) {
      return 'Customer';
    }
  }

  String _userFallbackPhone(BuildContext context) {
    try {
      return Provider.of<AuthProvider>(context, listen: false).user?.phone ??
          '';
    } catch (_) {
      return '';
    }
  }

  void _copyOrderNumber(String orderNumber) {
    Clipboard.setData(ClipboardData(text: orderNumber));
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Order ID copied to clipboard'),
        backgroundColor: AppColors.surfaceElevated,
        duration: Duration(seconds: 2),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  void _openSupportDialog() {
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
              'Order Support',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        content: Text(
          'Need help with Order #${_order?.orderNumber ?? widget.orderId}? Write to support@bannasprays.com with your Order ID and our team will respond promptly.',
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
                  content: Text('Support email copied to clipboard'),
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

  @override
  Widget build(BuildContext context) {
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
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : _error != null || _order == null
              ? _buildErrorView()
              : _buildOrderBody(context, _order!),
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

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              LucideIcons.alertCircle,
              size: 36,
              color: Color(0xFFF87171),
            ),
            const SizedBox(height: 12),
            Text(
              _error ?? 'Order not found',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchOrderDetail,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderBody(BuildContext context, CustomerOrder order) {
    final activeShipment =
        order.shipments.isNotEmpty ? order.shipments.first : null;
    final shipmentLower =
        (_trackData?.shipmentStatus ?? activeShipment?.status ?? '')
            .toLowerCase();
    final orderLower = order.normalizedStatus;

    final bool isCancelled =
        orderLower == 'cancelled' || (_trackData?.isCancelled ?? false);
    final bool isReturned = !isCancelled &&
        (orderLower == 'returned' ||
            (_trackData?.isRto ?? false) ||
            shipmentLower.startsWith('rto'));
    final bool isDelivered = !isCancelled &&
        !isReturned &&
        (_trackData?.stage == 'delivered' ||
            orderLower == 'delivered' ||
            shipmentLower == 'delivered');
    final bool isOutForDelivery = !isCancelled &&
        !isReturned &&
        !isDelivered &&
        (_trackData?.stage == 'out_for_delivery' ||
            shipmentLower == 'out_for_delivery');

    int currentStageIdx = 0;
    if (!isCancelled && !isReturned) {
      if (_trackData != null) {
        if (_trackData!.stage == 'delivered') {
          currentStageIdx = 3;
        } else if (_trackData!.stage == 'shipped' ||
            _trackData!.stage == 'out_for_delivery') {
          currentStageIdx = 2;
        } else if (_trackData!.stage == 'packed') {
          currentStageIdx = 1;
        }
      } else if (isDelivered) {
        currentStageIdx = 3;
      } else if (['shipped', 'out_for_delivery'].contains(orderLower) ||
          ['picked_up', 'shipped', 'in_transit', 'out_for_delivery']
              .contains(shipmentLower)) {
        currentStageIdx = 2;
      } else if ([
            'accepted',
            'in_progress',
            'processing',
            'packed',
            'confirmed',
          ].contains(orderLower) ||
          [
            'pickup_pending',
            'awb_assigned',
            'pickup_scheduled',
            'out_for_pickup',
          ].contains(shipmentLower)) {
        currentStageIdx = 1;
      }
    }

    final rawCourier = _trackData?.courier ?? activeShipment?.partner;
    final rawAwb = _trackData?.awb ?? activeShipment?.trackingNumber;
    final String? realAwb = (rawAwb != null &&
            rawAwb.trim().isNotEmpty &&
            rawAwb.trim().toLowerCase() != 'pending')
        ? rawAwb.trim()
        : null;

    final shippingMap =
        order.shippingAddress is Map ? order.shippingAddress as Map : null;
    final receiverName =
        shippingMap?['name']?.toString() ?? _userFallbackName(context);
    final receiverPhone =
        shippingMap?['phone']?.toString() ?? _userFallbackPhone(context);

    final mrpDiscount = (order.subtotal * 0.15).round();
    final couponDiscount = order.discountAmount;
    const deliverySavings = 60.0;
    final totalSavings = mrpDiscount + couponDiscount + deliverySavings;

    final deliveredTimestamp = _trackData?.timeline['delivered'];
    final placedDate = _formatDate(order.createdAt);

    final String statusHeadline;
    final String statusSubtitle;
    final IconData statusIcon;
    final Color statusColor;

    if (isDelivered) {
      statusHeadline = 'DELIVERED';
      statusSubtitle = deliveredTimestamp != null
          ? 'Delivered on $deliveredTimestamp'
          : 'Your order has been delivered';
      statusIcon = LucideIcons.checkCircle2;
      statusColor = const Color(0xFF34D399);
    } else if (isReturned) {
      statusHeadline =
          (shipmentLower == 'rto_delivered' || orderLower == 'returned')
              ? 'RETURNED'
              : 'RETURN IN PROGRESS';
      statusSubtitle =
          (shipmentLower == 'rto_delivered' || orderLower == 'returned')
              ? 'Shipment was returned to origin'
              : 'Shipment is returning to origin (RTO)';
      statusIcon = LucideIcons.rotateCcw;
      statusColor = const Color(0xFFFB923C);
    } else if (isCancelled) {
      statusHeadline = 'CANCELLED';
      statusSubtitle = 'This order was cancelled';
      statusIcon = LucideIcons.xCircle;
      statusColor = const Color(0xFFF87171);
    } else if (isOutForDelivery) {
      statusHeadline = 'OUT FOR DELIVERY';
      statusSubtitle =
          _trackData?.eta ?? 'Your order is out for delivery today';
      statusIcon = LucideIcons.truck;
      statusColor = const Color(0xFFFBBF24);
    } else {
      statusHeadline =
          currentStageIdx >= 2 ? 'IN TRANSIT' : 'ORDER IN PROGRESS';
      statusSubtitle = _trackData?.eta ??
          'Shipment updates will appear as your order progresses';
      statusIcon = LucideIcons.truck;
      statusColor = const Color(0xFFFBBF24);
    }

    final events = _trackData?.trackingEvents ?? const [];

    return RefreshIndicator(
      onRefresh: _fetchOrderDetail,
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          // Top Order Header + Help button
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${order.orderNumber}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${order.itemsCount} item${order.itemsCount == 1 ? '' : 's'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFA3A3A3),
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: _openSupportDialog,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1D22),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.helpCircle,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Help',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 1. Order Status Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF121318),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.30),
                    ),
                  ),
                  child: Icon(statusIcon, size: 20, color: statusColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        statusHeadline,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        statusSubtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFA3A3A3),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2. 4-Step Tracking Stepper (active forward orders)
          if (!isDelivered && !isCancelled && !isReturned) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF121318),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'ORDER STATUS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                          color: Colors.white,
                        ),
                      ),
                      if (rawCourier != null || realAwb != null)
                        Text(
                          '${rawCourier ?? 'Courier'}${realAwb != null ? ' • $realAwb' : ''}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFA3A3A3),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ...[
                    ('Order placed', _trackData?.timeline['placed'] ?? placedDate),
                    (
                      'Processing',
                      _trackData?.timeline['packed'] ??
                          (currentStageIdx >= 1 ? 'In progress' : 'Pending'),
                    ),
                    (
                      isOutForDelivery ? 'Out for Delivery' : 'Shipped',
                      _trackData?.timeline['out_for_delivery'] ??
                          _trackData?.timeline['shipped'] ??
                          (currentStageIdx >= 2 ? 'Completed' : 'Pending'),
                    ),
                    (
                      'Delivered',
                      deliveredTimestamp ??
                          (_trackData?.eta ?? 'Pending'),
                    ),
                  ].asMap().entries.map((entry) {
                    final idx = entry.key;
                    final label = entry.value.$1;
                    final sub = entry.value.$2;
                    final reached = idx <= currentStageIdx;
                    final isLast = idx == 3;
                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                margin: const EdgeInsets.only(top: 3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: reached
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFF404040),
                                ),
                              ),
                              if (!isLast)
                                Expanded(
                                  child: Container(
                                    width: 2,
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 3,
                                    ),
                                    color: idx < currentStageIdx
                                        ? const Color(0xFF10B981)
                                        : const Color(0xFF262626),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: reached
                                          ? Colors.white
                                          : const Color(0xFF737373),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    sub.isEmpty ? 'Pending' : sub,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: reached
                                          ? const Color(0xFFA3A3A3)
                                          : const Color(0xFF525252),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],

          // 3. Shipment Tracking Checkpoints
          if (!isCancelled || events.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF121318),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(LucideIcons.truck, size: 15, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text(
                        'SHIPMENT TRACKING UPDATES',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_trackingLoading)
                    const Row(
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Loading live courier tracking updates...',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFFA3A3A3),
                          ),
                        ),
                      ],
                    )
                  else if (_trackingError != null)
                    Text(
                      _trackingError!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFA3A3A3),
                      ),
                    )
                  else if (events.isEmpty)
                    Text(
                      realAwb != null
                          ? 'Shipment created — courier scan updates will appear here once picked up.'
                          : 'Awaiting courier assignment. Tracking checkpoints will appear once your order is dispatched.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFA3A3A3),
                      ),
                    )
                  else
                    ...events.map(
                      (ev) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(top: 5),
                              decoration: const BoxDecoration(
                                color: Color(0xFF10B981),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ev.activity.isNotEmpty
                                        ? ev.activity
                                        : ev.status,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    [
                                      if (ev.location != null &&
                                          ev.location!.isNotEmpty)
                                        ev.location!,
                                      if (ev.eventTime.isNotEmpty) ev.eventTime,
                                    ].join(' • '),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFFA3A3A3),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],

          // 4. Items in Order
          const SizedBox(height: 18),
          Text(
            '${order.itemsCount} ${order.itemsCount == 1 ? 'ITEM' : 'ITEMS'} IN ORDER',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
              color: Color(0xFFA3A3A3),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF121318),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
            ),
            child: Column(
              children: order.items.asMap().entries.map((entry) {
                final idx = entry.key;
                final item = entry.value;
                final origMrp = (item.unitPrice * 1.25).round();
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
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
                                    errorBuilder: (_, __, ___) => const Icon(
                                      LucideIcons.package,
                                      size: 24,
                                      color: Color(0xFF737373),
                                    ),
                                  )
                                : const Icon(
                                    LucideIcons.package,
                                    size: 24,
                                    color: Color(0xFF737373),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.productName,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${item.variantInfo ?? '400ml'} • ${item.quantity} ${item.quantity == 1 ? 'unit' : 'units'}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFFA3A3A3),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '₹${(item.unitPrice * item.quantity).round()}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                '₹${origMrp * item.quantity}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  decoration: TextDecoration.lineThrough,
                                  color: Color(0xFF737373),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (idx < order.items.length - 1)
                      Divider(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.06),
                      ),
                  ],
                );
              }).toList(),
            ),
          ),

          // 5. Savings on Order
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF10B981).withValues(alpha: 0.25),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          LucideIcons.percent,
                          size: 16,
                          color: Color(0xFF34D399),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'SAVINGS ON THIS ORDER',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '₹${totalSavings.round()}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _summaryRow('Discount on MRP', '₹$mrpDiscount'),
                if (couponDiscount > 0) ...[
                  const SizedBox(height: 6),
                  _summaryRow(
                    'Discount on coupons',
                    '-₹${couponDiscount.round()}',
                    valueColor: const Color(0xFF34D399),
                  ),
                ],
                const SizedBox(height: 6),
                _summaryRow(
                  'FREE delivery savings',
                  '₹${deliverySavings.round()}',
                  valueColor: const Color(0xFF34D399),
                ),
              ],
            ),
          ),

          // 6. Bill Summary
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF121318),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      LucideIcons.fileText,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'BILL SUMMARY',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        color: Color(0xFFD4D4D4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _summaryRow('Item total', '₹${order.subtotal.round()}'),
                if (couponDiscount > 0) ...[
                  const SizedBox(height: 6),
                  _summaryRow(
                    'Coupon applied',
                    '-₹${couponDiscount.round()}',
                    valueColor: const Color(0xFF34D399),
                  ),
                ],
                const SizedBox(height: 6),
                _summaryRow(
                  'Delivery Fee',
                  'FREE',
                  valueColor: const Color(0xFF34D399),
                ),
                Divider(
                  height: 22,
                  color: Colors.white.withValues(alpha: 0.10),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TOTAL BILL',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFA3A3A3),
                          ),
                        ),
                        Text(
                          '₹${order.totalAmount.round()}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        order.paymentMethod.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 7. Order Details (Order ID copy, Receiver, Address, Timestamp)
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF121318),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ORDER DETAILS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                    color: Color(0xFFA3A3A3),
                  ),
                ),
                Divider(
                  height: 20,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                const Text(
                  'ORDER ID',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFA3A3A3),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '#${order.orderNumber}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'monospace',
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => _copyOrderNumber(order.orderNumber),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          _copied ? LucideIcons.check : LucideIcons.copy,
                          size: 15,
                          color: _copied
                              ? const Color(0xFF34D399)
                              : const Color(0xFFA3A3A3),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'RECEIVER DETAILS',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFA3A3A3),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  receiverPhone.isNotEmpty
                      ? '$receiverName, $receiverPhone'
                      : receiverName,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'DELIVERY ADDRESS',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFA3A3A3),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatAddress(order.shippingAddress),
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFFD4D4D4),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Order placed at',
                  style: TextStyle(fontSize: 11.5, color: Color(0xFFA3A3A3)),
                ),
                const SizedBox(height: 2),
                Text(
                  placedDate,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // 8. Order Again Bottom CTA
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: order.items.isEmpty
                  ? null
                  : () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${order.items.length} item(s) added to cart',
                          ),
                          backgroundColor: AppColors.surfaceElevated,
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(LucideIcons.rotateCcw, size: 16),
              label: const Text(
                'ORDER AGAIN',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: Color(0xFFD4D4D4)),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: valueColor ?? Colors.white,
          ),
        ),
      ],
    );
  }
}

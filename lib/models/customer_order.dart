class OrderLineItem {
  final String productId;
  final String? variantId;
  final String productName;
  final String? variantInfo;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? imageUrl;

  const OrderLineItem({
    required this.productId,
    this.variantId,
    required this.productName,
    this.variantInfo,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.imageUrl,
  });

  factory OrderLineItem.fromJson(Map<String, dynamic> json) {
    final qty = (json['quantity'] is num) ? (json['quantity'] as num).toInt() : 1;
    final unit = (json['unit_price'] is num)
        ? (json['unit_price'] as num).toDouble()
        : 0.0;
    final total = (json['total_price'] is num)
        ? (json['total_price'] as num).toDouble()
        : unit * qty;
    return OrderLineItem(
      productId: (json['product_id'] ?? '').toString(),
      variantId: json['variant_id']?.toString(),
      productName: (json['product_name'] ?? 'Product').toString(),
      variantInfo: json['variant_info']?.toString(),
      quantity: qty,
      unitPrice: unit,
      totalPrice: total,
      imageUrl: json['image_url']?.toString(),
    );
  }
}

class CustomerOrder {
  final String id;
  final String orderNumber;
  final double totalAmount;
  final double subtotal;
  final double discountAmount;
  final double shippingCharge;
  final String orderStatus;
  final String paymentMethod;
  final String paymentStatus;
  final int itemsCount;
  final String createdAt;
  final dynamic shippingAddress;
  final List<OrderLineItem> items;
  final List<OrderShipmentInfo> shipments;

  const CustomerOrder({
    required this.id,
    required this.orderNumber,
    required this.totalAmount,
    this.subtotal = 0,
    this.discountAmount = 0,
    this.shippingCharge = 0,
    required this.orderStatus,
    this.paymentMethod = 'prepaid',
    this.paymentStatus = 'paid',
    this.itemsCount = 1,
    required this.createdAt,
    this.shippingAddress,
    this.items = const [],
    this.shipments = const [],
  });

  String get normalizedStatus => orderStatus.trim().toLowerCase();

  bool get isDelivered => normalizedStatus == 'delivered';

  bool get isCancelled =>
      normalizedStatus == 'cancelled' || normalizedStatus == 'returned';

  bool get isOnTheWay => const [
        'pending',
        'accepted',
        'shipped',
        'in_progress',
        'out_for_delivery',
        'processing',
        'packed',
        'confirmed',
      ].contains(normalizedStatus);

  factory CustomerOrder.fromJson(Map<String, dynamic> json) {
    final parsedItems = (json['items'] is List)
        ? (json['items'] as List)
            .whereType<Map>()
            .map((m) => OrderLineItem.fromJson(Map<String, dynamic>.from(m)))
            .toList()
        : <OrderLineItem>[];

    final parsedShipments = (json['shipment'] is List)
        ? (json['shipment'] as List)
            .whereType<Map>()
            .map((m) => OrderShipmentInfo.fromJson(Map<String, dynamic>.from(m)))
            .toList()
        : <OrderShipmentInfo>[];

    final total = (json['total_amount'] is num)
        ? (json['total_amount'] as num).toDouble()
        : 0.0;
    final sub = (json['subtotal'] is num)
        ? (json['subtotal'] as num).toDouble()
        : total;

    return CustomerOrder(
      id: (json['id'] ?? '').toString(),
      orderNumber: (json['order_number'] ?? '').toString(),
      totalAmount: total,
      subtotal: sub,
      discountAmount: (json['discount_amount'] is num)
          ? (json['discount_amount'] as num).toDouble()
          : 0.0,
      shippingCharge: (json['shipping_charge'] is num)
          ? (json['shipping_charge'] as num).toDouble()
          : 0.0,
      orderStatus: (json['order_status'] ?? 'pending').toString(),
      paymentMethod: (json['payment_method'] ?? 'prepaid').toString(),
      paymentStatus: (json['payment_status'] ?? 'pending').toString(),
      itemsCount: (json['items_count'] is num)
          ? (json['items_count'] as num).toInt()
          : (parsedItems.isNotEmpty ? parsedItems.length : 1),
      createdAt: (json['created_at'] ?? '').toString(),
      shippingAddress: json['shipping_address'],
      items: parsedItems,
      shipments: parsedShipments,
    );
  }
}

class OrderShipmentInfo {
  final String? partner;
  final String? trackingNumber;
  final String? status;
  final String? estimatedDelivery;

  const OrderShipmentInfo({
    this.partner,
    this.trackingNumber,
    this.status,
    this.estimatedDelivery,
  });

  factory OrderShipmentInfo.fromJson(Map<String, dynamic> json) {
    return OrderShipmentInfo(
      partner: json['partner']?.toString(),
      trackingNumber: json['tracking_number']?.toString(),
      status: json['status']?.toString(),
      estimatedDelivery: json['estimated_delivery']?.toString(),
    );
  }
}

class OrderTrackingEvent {
  final String status;
  final String activity;
  final String? location;
  final String eventTime;

  const OrderTrackingEvent({
    required this.status,
    required this.activity,
    this.location,
    required this.eventTime,
  });

  factory OrderTrackingEvent.fromJson(Map<String, dynamic> json) {
    return OrderTrackingEvent(
      status: (json['status'] ?? '').toString(),
      activity: (json['activity'] ?? '').toString(),
      location: json['location']?.toString(),
      eventTime: (json['event_time'] ?? '').toString(),
    );
  }
}

class OrderTrackingData {
  final String id;
  final String stage;
  final String? courier;
  final String? awb;
  final String? trackingUrl;
  final String? shipmentStatus;
  final bool isCancelled;
  final bool isRto;
  final String? eta;
  final Map<String, String> timeline;
  final List<OrderTrackingEvent> trackingEvents;

  const OrderTrackingData({
    required this.id,
    required this.stage,
    this.courier,
    this.awb,
    this.trackingUrl,
    this.shipmentStatus,
    this.isCancelled = false,
    this.isRto = false,
    this.eta,
    this.timeline = const {},
    this.trackingEvents = const [],
  });

  factory OrderTrackingData.fromJson(Map<String, dynamic> json) {
    final Map<String, String> map = {};
    if (json['timeline'] is List) {
      for (final entry in json['timeline'] as List) {
        if (entry is Map && entry['stage'] != null && entry['at'] != null) {
          map[entry['stage'].toString()] = entry['at'].toString();
        }
      }
    }

    final events = (json['tracking_events'] is List)
        ? (json['tracking_events'] as List)
            .whereType<Map>()
            .map((m) => OrderTrackingEvent.fromJson(Map<String, dynamic>.from(m)))
            .toList()
        : <OrderTrackingEvent>[];

    return OrderTrackingData(
      id: (json['id'] ?? '').toString(),
      stage: (json['stage'] ?? 'placed').toString(),
      courier: json['courier']?.toString(),
      awb: json['awb']?.toString(),
      trackingUrl: json['tracking_url']?.toString(),
      shipmentStatus: json['shipment_status']?.toString(),
      isCancelled: json['is_cancelled'] == true,
      isRto: json['is_rto'] == true,
      eta: json['eta']?.toString(),
      timeline: map,
      trackingEvents: events,
    );
  }
}

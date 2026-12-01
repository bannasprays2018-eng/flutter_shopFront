/// Models for `/web/addresses/*` mirroring `banna-sprays/lib/store/addresses.ts`.
class CustomerAddress {
  final String id;
  final String label;
  final String line1;
  final String line2;
  final String landmark;
  final String city;
  final String state;
  final String pincode;
  final String phone;
  final String receiverName;
  final String distance;
  final bool isDefault;
  final String tag; // 'home' | 'work' | 'others'

  const CustomerAddress({
    required this.id,
    required this.label,
    required this.line1,
    this.line2 = '',
    this.landmark = '',
    required this.city,
    required this.state,
    required this.pincode,
    this.phone = '',
    this.receiverName = '',
    this.distance = '',
    this.isDefault = false,
    this.tag = 'home',
  });

  CustomerAddress copyWith({
    String? id,
    String? label,
    String? line1,
    String? line2,
    String? landmark,
    String? city,
    String? state,
    String? pincode,
    String? phone,
    String? receiverName,
    String? distance,
    bool? isDefault,
    String? tag,
  }) {
    return CustomerAddress(
      id: id ?? this.id,
      label: label ?? this.label,
      line1: line1 ?? this.line1,
      line2: line2 ?? this.line2,
      landmark: landmark ?? this.landmark,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      phone: phone ?? this.phone,
      receiverName: receiverName ?? this.receiverName,
      distance: distance ?? this.distance,
      isDefault: isDefault ?? this.isDefault,
      tag: tag ?? this.tag,
    );
  }

  String get formattedSummary {
    return [
      line1,
      line2,
      if (landmark.trim().isNotEmpty) 'Near ${landmark.trim()}',
      '$city, $state $pincode',
    ].where((s) => s.trim().isNotEmpty).join(', ');
  }

  Map<String, dynamic> toApiPayload() {
    return {
      'label': label.trim(),
      'address_line_1': line1.trim(),
      'address_line_2': [
        line2.trim(),
        landmark.trim(),
        phone.trim(),
        receiverName.trim(),
        distance.trim(),
      ].join('|'),
      'city': city.trim(),
      'state': state.trim(),
      'pincode': pincode.trim(),
      'is_default': isDefault,
    };
  }

  factory CustomerAddress.fromJson(Map<String, dynamic> json) {
    final rawLine2 = (json['address_line_2'] ?? '').toString();
    String line2 = '';
    String landmark = '';
    String phone = '';
    String receiverName = '';
    String distance = '';

    if (rawLine2.contains('|')) {
      final parts = rawLine2.split('|').map((p) => p.trim()).toList();
      if (parts.isNotEmpty) line2 = parts[0];
      if (parts.length > 1) landmark = parts[1];
      if (parts.length > 2) phone = parts[2];
      if (parts.length > 3) receiverName = parts[3];
      if (parts.length > 4) distance = parts[4];
    } else {
      line2 = rawLine2.trim();
    }

    if (phone.isNotEmpty && !RegExp(r'^\+?[0-9\s-]{7,15}$').hasMatch(phone)) {
      if (receiverName.isEmpty) receiverName = phone;
      phone = '';
    }
    final landmarkPhoneMatch = RegExp(r'([6-9]\d{9})').firstMatch(landmark);
    if (landmarkPhoneMatch != null && phone.isEmpty) {
      phone = landmarkPhoneMatch.group(1) ?? '';
      landmark = landmark
          .replaceAll(RegExp(r'(?:,\s*)?(?:Near\s+)?[6-9]\d{9}'), '')
          .trim();
    }

    final resolvedLabel = (json['label'] ?? 'Saved Address').toString();
    final lowerLabel = resolvedLabel.toLowerCase();
    final inferredTag = lowerLabel.contains('home')
        ? 'home'
        : (lowerLabel.contains('work') || lowerLabel.contains('office'))
            ? 'work'
            : 'others';

    return CustomerAddress(
      id: (json['id'] ?? '').toString(),
      label: resolvedLabel,
      line1: (json['address_line_1'] ?? json['line1'] ?? '').toString(),
      line2: line2,
      landmark: landmark,
      city: (json['city'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      pincode: (json['pincode'] ?? '').toString(),
      phone: phone.isNotEmpty ? phone : (json['phone'] ?? '').toString(),
      receiverName: receiverName.isNotEmpty
          ? receiverName
          : (json['receiver_name'] ?? json['name'] ?? '').toString(),
      distance: distance,
      isDefault: json['is_default'] == true || json['isDefault'] == true,
      tag: inferredTag,
    );
  }
}

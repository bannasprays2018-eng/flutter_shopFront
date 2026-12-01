/// Storefront public coupon model matching `/web/catalog/coupons` and
/// `banna-sprays/lib/data/coupons.ts` (`PublicCoupon`).
class PublicCoupon {
  final String? id;
  final String code;
  final String type;
  final double value;
  final double minOrderAmount;
  final double? maxDiscountAmount;
  final String title;
  final String description;
  final String expiresOn;
  final String? validTill;
  final List<String> terms;

  const PublicCoupon({
    this.id,
    required this.code,
    required this.type,
    required this.value,
    required this.minOrderAmount,
    this.maxDiscountAmount,
    required this.title,
    required this.description,
    required this.expiresOn,
    this.validTill,
    required this.terms,
  });

  factory PublicCoupon.fromJson(Map<String, dynamic> json) {
    final rawTerms = json['terms'];
    final parsedTerms = rawTerms is List
        ? rawTerms
            .map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];

    return PublicCoupon(
      id: json['id']?.toString(),
      code: (json['code'] ?? '').toString().trim().toUpperCase(),
      type: (json['type'] ?? '').toString(),
      value: (json['value'] is num)
          ? (json['value'] as num).toDouble()
          : double.tryParse(json['value']?.toString() ?? '') ?? 0.0,
      minOrderAmount: (json['min_order_amount'] is num)
          ? (json['min_order_amount'] as num).toDouble()
          : double.tryParse(json['min_order_amount']?.toString() ?? '') ?? 0.0,
      maxDiscountAmount: (json['max_discount_amount'] is num)
          ? (json['max_discount_amount'] as num).toDouble()
          : double.tryParse(json['max_discount_amount']?.toString() ?? ''),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      expiresOn: (json['expires_on'] ?? 'Ongoing').toString(),
      validTill: json['valid_till']?.toString(),
      terms: parsedTerms,
    );
  }
}

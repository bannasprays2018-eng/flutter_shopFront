import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../models/product.dart';
import 'pdp_data.dart';

class PdpAccordions extends StatefulWidget {
  final Product product;
  final ProductVariant? selectedVariant;

  const PdpAccordions({
    super.key,
    required this.product,
    this.selectedVariant,
  });

  @override
  State<PdpAccordions> createState() => _PdpAccordionsState();
}

class _PdpAccordionsState extends State<PdpAccordions> {
  int _openIndex = -1;

  List<Map<String, String>> get _sections {
    final p = widget.product;
    final pdpType = p.pdpType;

    final String benefitsText = p.benefits.isNotEmpty
        ? p.benefits.map((b) => '• $b').join('\n')
        : '';

    final String detailsBody = PdpData.stripHtml(
      (p.description != null && p.description!.isNotEmpty)
          ? p.description!
          : (benefitsText.isNotEmpty
              ? benefitsText
              : 'High-coverage professional product engineered for crisp finish and lasting durability.'),
    );

    final String deliveryCombinedBody =
        '• Fast Shipping Across India: Free delivery on orders above ₹999. Dispatched within 24–48 hours; delivery in 3–5 business days.\n'
        '• Payment Options: UPI (GPay, PhonePe, Paytm), Credit & Debit Cards, Net Banking, and Cash on Delivery (COD) available.\n'
        '• Easy 7-Day Returns: Hassle-free replacement for defective, damaged, or incorrect items received in original packaging.';

    // 1. Merchandise
    if (pdpType == ProductPdpType.merchandise) {
      return [
        {'title': 'Product Details', 'body': detailsBody},
        {
          'title': 'Specifications',
          'body':
              '• Brand: Banna Sprays\n• Fit: Oversized Streetwear\n• Fabric: 100% Combed Heavyweight Cotton (240 GSM)\n• Pack / Size: ${widget.selectedVariant?.label ?? "M"}',
        },
        {'title': 'Delivery Time & Returns', 'body': deliveryCombinedBody},
      ];
    }

    // 2. Simplified Blueprint (Anti-Rust & Gloves ONLY on website)
    if (pdpType == ProductPdpType.antiRust ||
        pdpType == ProductPdpType.gloves) {
      return [
        {'title': 'Product Details', 'body': detailsBody},
        {
          'title': 'Delivery',
          'body':
              'Fast Shipping Across India: Free delivery on orders above ₹999. Dispatched within 24–48 hours; delivery in 3–5 business days.',
        },
        {
          'title': 'Cash on Delivery (COD)',
          'body':
              'Cash on Delivery (COD) is available pan-India along with UPI (GPay, PhonePe, Paytm), Credit & Debit Cards, and Net Banking.',
        },
        {
          'title': 'Returns',
          'body':
              'Easy 7-Day Replacement: Hassle-free replacement for defective, damaged, or incorrect items received in original packaging.',
        },
      ];
    }

    // 3. Full Accordions (Caps, Declogger, Graffiti, DIY, Fluorescent, Heat, Wood, Metallic, Automotive, Lacquer, Pre-Coat)
    final String featuresBody = PdpData.stripHtml(
      benefitsText.isNotEmpty
          ? benefitsText
          : (pdpType == ProductPdpType.caps
              ? '• Precision spray pattern control\n• Universal female valve fit\n• Clog-resistant nozzle engineering'
              : '• High-opacity pigment load for single-pass coverage\n• Fast touch-dry in 10–15 minutes\n• Weather & UV resistant finish'),
    );

    final List<String> specLines = [
      '• Brand: Banna Sprays',
      if ((p.category ?? '').isNotEmpty) '• Category: ${p.category}',
      if ((p.finish ?? '').isNotEmpty) '• Finish: ${p.finish}',
      if ((widget.selectedVariant?.label ?? '').isNotEmpty)
        '• Pack / Volume: ${widget.selectedVariant!.label}',
    ];

    final String surfacesText = p.surfaces.isNotEmpty
        ? 'Recommended Surfaces: ${p.surfaces.join(", ")}\n\n'
        : '';

    final String applicationBody = pdpType == ProductPdpType.caps
        ? '${surfacesText}Attach firmly to any standard female valve spray can. Press cleanly for crisp lines or wide fills. Rinse or pair with Banna Declogger after use to prevent clogging.'
        : '${surfacesText}1. Clean and dry the surface.\n2. Shake the can vigorously for 60 seconds.\n3. Spray 15–20 cm away in smooth sweeping passes.\n4. Invert can and spray briefly after use to clear nozzle.';

    final String? compatibilityBody = pdpType == ProductPdpType.automotive
        ? 'OEM precision color match. Formulated for original factory automotive surfaces, primers, and clear topcoats. Always test on a small hidden spot to verify shade match.'
        : (pdpType == ProductPdpType.graffiti ||
                pdpType == ProductPdpType.diy ||
                pdpType == ProductPdpType.caps)
            ? 'Standard modular female valve system. 100% compatible with Banna Skinny, Soft Touch, and Lightning actuator caps, as well as standard graffiti spray accessories.'
            : null;

    return [
      {'title': 'Product Details', 'body': detailsBody},
      {'title': 'Features', 'body': featuresBody},
      {'title': 'Specifications', 'body': specLines.join('\n')},
      {'title': 'Application', 'body': applicationBody},
      if (compatibilityBody != null)
        {'title': 'Compatibility', 'body': compatibilityBody},
      {'title': 'Delivery Time & Returns', 'body': deliveryCombinedBody},
    ];
  }

  @override
  Widget build(BuildContext context) {
    final items = _sections;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      child: Column(
        children: List.generate(items.length, (i) {
          final isOpen = _openIndex == i;
          return Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => setState(() => _openIndex = isOpen ? -1 : i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            items[i]['title']!,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Icon(
                          isOpen
                              ? LucideIcons.chevronUp
                              : LucideIcons.chevronDown,
                          size: 18,
                          color: const Color(0xFFA3A3A3),
                        ),
                      ],
                    ),
                  ),
                ),
                if (isOpen)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(
                      items[i]['body']!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFFD4D4D8),
                        height: 1.5,
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

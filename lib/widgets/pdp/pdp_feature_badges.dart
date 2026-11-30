import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../models/product.dart';

class _BadgeSpec {
  final IconData icon;
  final String line1;
  final String line2;
  const _BadgeSpec(this.icon, this.line1, this.line2);
}

class PdpFeatureBadges extends StatelessWidget {
  final ProductPdpType pdpType;

  const PdpFeatureBadges({super.key, required this.pdpType});

  List<_BadgeSpec> get _badges {
    switch (pdpType) {
      case ProductPdpType.caps:
        return const [
          _BadgeSpec(LucideIcons.slidersHorizontal, 'Precision', 'Control'),
          _BadgeSpec(LucideIcons.layers, 'Universal', 'Fit'),
          _BadgeSpec(LucideIcons.shieldCheck, 'Clog', 'Resistant'),
        ];
      case ProductPdpType.gloves:
        return const [
          _BadgeSpec(LucideIcons.hand, 'Non Slip', 'Grip'),
          _BadgeSpec(LucideIcons.refreshCw, 'Washable &', 'Reusable'),
          _BadgeSpec(LucideIcons.shieldCheck, 'Solvent & Paint', 'Resistant'),
        ];
      case ProductPdpType.declogger:
        return const [
          _BadgeSpec(LucideIcons.sparkles, 'Eliminates', 'Glue Residue'),
          _BadgeSpec(LucideIcons.droplets, 'Unclogs', 'Spray Caps'),
          _BadgeSpec(LucideIcons.refreshCw, 'Removes', 'Overspray'),
        ];
      case ProductPdpType.antiRust:
        return const [
          _BadgeSpec(LucideIcons.layers, 'Multi', 'Purpose'),
          _BadgeSpec(LucideIcons.droplets, 'Easy', 'to Spray'),
          _BadgeSpec(LucideIcons.shieldCheck, 'Stops', 'Rust'),
        ];
      case ProductPdpType.wood:
      case ProductPdpType.automotive:
        return const [
          _BadgeSpec(LucideIcons.clock, 'Quick', 'Dry'),
          _BadgeSpec(LucideIcons.shieldCheck, 'Weather', 'Resistant'),
          _BadgeSpec(LucideIcons.sparkles, 'Long', 'Lasting'),
        ];
      case ProductPdpType.metallic:
      case ProductPdpType.diy:
      case ProductPdpType.fluorescent:
        return const [
          _BadgeSpec(LucideIcons.clock, 'Quick', 'Dry'),
          _BadgeSpec(LucideIcons.shieldCheck, 'Weather', 'Resistant'),
          _BadgeSpec(LucideIcons.sparkles, 'Long', 'Lasting'),
          _BadgeSpec(LucideIcons.layers, 'Multi', 'Surface'),
        ];
      case ProductPdpType.heatResistant:
        return const [
          _BadgeSpec(LucideIcons.flame, 'Heat', 'Resistant'),
          _BadgeSpec(LucideIcons.clock, 'Quick', 'Drying'),
          _BadgeSpec(LucideIcons.shieldCheck, 'Weather', 'Resistant'),
        ];
      case ProductPdpType.lacquer:
        return const [
          _BadgeSpec(LucideIcons.sparkles, 'High-Gloss', 'Finish'),
          _BadgeSpec(LucideIcons.shieldCheck, 'Scratch & UV', 'Protection'),
          _BadgeSpec(LucideIcons.clock, 'Fast-Drying', 'Formula'),
        ];
      case ProductPdpType.preCoat:
        return const [
          _BadgeSpec(LucideIcons.clock, 'Fast-Drying', 'Formula'),
          _BadgeSpec(LucideIcons.shieldCheck, 'Enhanced', 'Paint Adhesion'),
          _BadgeSpec(LucideIcons.sparkles, 'Smooth', 'Matte Finish'),
        ];
      case ProductPdpType.merchandise:
        return const [
          _BadgeSpec(LucideIcons.shirt, 'Premium', 'Cotton'),
          _BadgeSpec(LucideIcons.scissors, 'Oversized', 'Drop Fit'),
          _BadgeSpec(LucideIcons.sparkles, 'Bold Graffiti', 'Print'),
        ];
      case ProductPdpType.graffiti:
        return const [
          _BadgeSpec(LucideIcons.zap, 'High', 'Pressure'),
          _BadgeSpec(LucideIcons.clock, 'Fast', 'Dry'),
          _BadgeSpec(LucideIcons.shieldCheck, 'Matte', 'Finish'),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _badges;
    return Container(
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
      ),
      child: Row(
        children: items.map((b) {
          return Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  b.icon,
                  size: items.length == 4 ? 19 : 22,
                  color: const Color(0xFFD4D4D8),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        b.line1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFD4D4D8),
                          height: 1.15,
                        ),
                      ),
                      Text(
                        b.line2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

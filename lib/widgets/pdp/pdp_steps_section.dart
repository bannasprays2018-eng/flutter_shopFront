import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../models/product.dart';

class PdpStepsSection extends StatelessWidget {
  final ProductPdpType pdpType;

  const PdpStepsSection({super.key, required this.pdpType});

  @override
  Widget build(BuildContext context) {
    final config = _stepsConfig;
    if (config == null) return const SizedBox.shrink();

    final Color accent = config['accent'] as Color;
    final List<Map<String, String>> steps = config['steps'] as List<Map<String, String>>;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (config['eyebrow'] as String).toUpperCase(),
            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1.3, color: accent),
          ),
          const SizedBox(height: 4),
          Text(
            config['title'] as String,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5, color: Colors.white),
          ),
          const SizedBox(height: 14),
          for (final s in steps)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0E0E11),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      s['step']!,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: accent),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s['title']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                        const SizedBox(height: 3),
                        Text(s['body']!, style: const TextStyle(fontSize: 12, color: Color(0xFFA3A3A3), height: 1.45)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Map<String, dynamic>? get _stepsConfig {
    switch (pdpType) {
      case ProductPdpType.antiRust:
        return {
          'eyebrow': 'Metal Protection',
          'title': 'Protect metal in 2 simple steps',
          'accent': AppColors.primary,
          'steps': const [
            {'step': '01', 'title': 'Target Active Rust', 'body': 'Spray TS-50 directly onto rusted bolts, hinges, gates, chains, or bare steel.'},
            {'step': '02', 'title': 'Penetrate & Shield', 'body': 'Allow 2–3 minutes to penetrate crevices, displace moisture, and leave a corrosion-blocking barrier.'},
          ],
        };
      case ProductPdpType.heatResistant:
        return {
          'eyebrow': 'High-Temp Coating',
          'title': 'Heat-proof in 3 simple steps',
          'accent': const Color(0xFFFF6B00),
          'steps': const [
            {'step': '01', 'title': 'Degrease & Clean', 'body': 'Remove oil, loose rust, and soot from exhausts, calipers, or engine blocks.'},
            {'step': '02', 'title': 'Apply Thin Coats', 'body': 'Spray 2–3 light passes from 20–25 cm away, waiting 10 minutes between coats.'},
            {'step': '03', 'title': 'Heat Cure', 'body': 'Let dry 1 hour, then run engine/heat source briefly to thermally cure up to 600°C.'},
          ],
        };
      case ProductPdpType.fluorescent:
        return {
          'eyebrow': 'Fluorescent Finish',
          'title': 'Maximum neon glow in 3 steps',
          'accent': const Color(0xFF10B981),
          'steps': const [
            {'step': '01', 'title': 'Prime White Base', 'body': 'For maximum neon brightness, start with a clean white primer coat.'},
            {'step': '02', 'title': 'Light Neon Coats', 'body': 'Shake 60 seconds and apply 2–3 light, even passes.'},
            {'step': '03', 'title': 'UV Clear Seal', 'body': 'Finish with clear lacquer to lock in UV resistance and glow.'},
          ],
        };
      case ProductPdpType.diy:
        return {
          'eyebrow': 'Krayon DIY',
          'title': 'Refresh. Restore. Recreate.',
          'accent': const Color(0xFFFFB703),
          'steps': const [
            {'step': '01', 'title': 'Prep Surface', 'body': 'Ensure surface is dry, dust-free, and lightly keyed if glossy.'},
            {'step': '02', 'title': 'Shake 60 Seconds', 'body': 'Shake vigorously for 1 minute until the mixing ball rattles evenly.'},
            {'step': '03', 'title': 'Spray & Enjoy', 'body': 'Apply 2–3 light coats 20–25 cm away. Touch dry in 15–20 minutes.'},
          ],
        };
      case ProductPdpType.automotive:
        return {
          'eyebrow': 'OEM Touch-Up',
          'title': 'How to get the perfect finish',
          'accent': AppColors.primary,
          'steps': const [
            {'step': '01', 'title': 'Prepare the Surface', 'body': 'Clean, lightly sand the scratch, and apply Pre-Coat Primer if bare metal shows.'},
            {'step': '02', 'title': 'Match & Mist', 'body': 'Build your OEM factory colour in 2–3 thin mist coats, 10 minutes apart.'},
            {'step': '03', 'title': 'Seal with Lacquer', 'body': 'Lock in gloss and weather protection with Banna Clear Coat Lacquer.'},
          ],
        };
      case ProductPdpType.wood:
        return {
          'eyebrow': 'Wood Care',
          'title': 'Your perfect wood finish, made simple',
          'accent': const Color(0xFFE09F3E),
          'steps': const [
            {'step': '01', 'title': 'Sand Along Grain', 'body': 'Lightly sand with 220-grit paper along the wood grain and wipe clean.'},
            {'step': '02', 'title': 'Seal & Polish', 'body': 'Apply Sanding Sealer for bare wood, then 2 smooth passes of Wood Polish Spray.'},
          ],
        };
      default:
        return null;
    }
  }
}

import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../models/product.dart';

class PdpFeaturesSection extends StatelessWidget {
  final ProductPdpType pdpType;

  const PdpFeaturesSection({super.key, required this.pdpType});

  @override
  Widget build(BuildContext context) {
    if (pdpType == ProductPdpType.graffiti) {
      return _buildImageScroller(
        titleSpan: const [
          TextSpan(text: 'Make your Mark', style: TextStyle(color: AppColors.primary)),
          TextSpan(text: ', Make it Last'),
        ],
        assets: const [
          'assets/griffitiDetail/Creative1.webp',
          'assets/griffitiDetail/Creative2.webp',
          'assets/griffitiDetail/Creative3.webp',
        ],
      );
    }

    if (pdpType == ProductPdpType.automotive) {
      return _buildImageScroller(
        titleSpan: const [
          TextSpan(text: 'Why choose '),
          TextSpan(text: 'Banna automotive', style: TextStyle(color: AppColors.primary)),
        ],
        assets: const [
          'assets/fixacar/toWEBP/img1.webp',
          'assets/fixacar/toWEBP/img2.webp',
          'assets/fixacar/toWEBP/img3.webp',
        ],
      );
    }

    final list = _featureCards;
    if (list == null) return const SizedBox.shrink();

    final Color accent = list['accent'] as Color;
    final List<Map<String, String>> cards = list['cards'] as List<Map<String, String>>;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            list['title'] as String,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5, color: Colors.white),
          ),
          const SizedBox(height: 12),
          for (final c in cards)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0E0E11),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accent.withValues(alpha: 0.22)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c['title']!, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: accent)),
                  const SizedBox(height: 4),
                  Text(c['body']!, style: const TextStyle(fontSize: 12, color: Color(0xFFA3A3A3), height: 1.45)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImageScroller({
    required List<InlineSpan> titleSpan,
    required List<String> assets,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.6, color: Colors.white),
              children: titleSpan,
            ),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 410,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: assets.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, idx) {
              return Container(
                width: 275,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  assets[idx],
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceElevated),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Map<String, dynamic>? get _featureCards {
    switch (pdpType) {
      case ProductPdpType.antiRust:
        return {
          'title': 'Why TS-50 Anti-Rust',
          'accent': AppColors.primary,
          'cards': const [
            {'title': 'Moisture Displacement', 'body': 'Drives out trapped water and humidity from electrical & mechanical joints.'},
            {'title': 'Penetrating Lubrication', 'body': 'Frees rusted nuts, hinges, chains, and sticky sliding tracks in seconds.'},
            {'title': 'Corrosion Barrier', 'body': 'Leaves a protective micro-film that prevents future rust and oxidation.'},
          ],
        };
      case ProductPdpType.heatResistant:
        return {
          'title': 'Engineered for 600°C',
          'accent': const Color(0xFFFF6B00),
          'cards': const [
            {'title': 'Thermal Stability', 'body': 'Resists blistering, flaking, and peeling on exhausts, headers, and stoves.'},
            {'title': 'Oil & Fuel Resistant', 'body': 'Withstands road grime, engine heat cycles, and splashes.'},
          ],
        };
      case ProductPdpType.metallic:
        return {
          'title': 'Mirror-Like Metallic Finish',
          'accent': const Color(0xFFFBBF24),
          'cards': const [
            {'title': 'Reflective Pigments', 'body': 'Rich chrome, brass, and gold flake pigments for authentic metallic sheen.'},
            {'title': 'Multi-Surface Adhesion', 'body': 'Works cleanly on metal, wood, idols, decor, and primed plastics.'},
          ],
        };
      case ProductPdpType.fluorescent:
        return {
          'title': 'High-Visibility Neon Glow',
          'accent': const Color(0xFF10B981),
          'cards': const [
            {'title': 'Daylight & UV Pop', 'body': 'Intense fluorescent pigments built for signage, safety gear, and street art.'},
            {'title': 'Fast-Dry Formula', 'body': 'Touch dry in 15 minutes with smooth, even nozzle atomisation.'},
          ],
        };
      case ProductPdpType.diy:
        return {
          'title': 'Made for Every DIY Project',
          'accent': const Color(0xFFFFB703),
          'cards': const [
            {'title': 'Zero Brush Marks', 'body': 'Fine aerosol mist delivers a smooth factory-like coat every time.'},
            {'title': 'Multi-Surface Ready', 'body': 'Ideal for furniture upcycling, planters, metal frames, and crafts.'},
          ],
        };
      default:
        return null;
    }
  }
}

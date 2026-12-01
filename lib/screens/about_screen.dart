import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/constants.dart';
import '../widgets/common/banna_logo.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/common/shopfront_footer.dart';

/// About Banna storefront screen matching `banna-sprays/app/about/page.tsx`.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BannaLogo(height: 40),
                  const SizedBox(height: 18),
                  const Text(
                    'ABOUT BANNA',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "India's spray brand for people who Create, Restore and Protect.",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                      letterSpacing: -0.6,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    "Born in Bengaluru, Banna Sprays builds high-pigment spray paints across 120+ Graffiti Art Series shades, exact-match Automotive OEM paints, Wood & Metal protection, and everyday Krayon DIY sprays — while helping grow India's street art and creator community.",
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: Color(0xFFA3A3A3),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _AboutPillarCard(
                    title: 'CREATE',
                    accent: Color(0xFF7C5CFF),
                    description:
                        '120 artist-grade Graffiti shades, precision actuator caps, neon fluorescents and Krayon DIY colours built for crisp control and bold coverage.',
                  ),
                  const SizedBox(height: 12),
                  _AboutPillarCard(
                    title: 'RESTORE',
                    accent: Color(0xFFE8A33D),
                    description:
                        'Exact factory-matched automotive touch-up sprays, primers, clear coats, and nourishing wood polishes made to bring surfaces back to life.',
                  ),
                  const SizedBox(height: 12),
                  _AboutPillarCard(
                    title: 'PROTECT',
                    accent: Color(0xFF5B8DEF),
                    description:
                        'Heavy-duty anti-rust primers and 600°C heat-resistant coatings engineered for Indian weather and demanding surfaces.',
                  ),
                ],
              ),
            ),
            const ShopfrontFooter(),
          ],
        ),
      ),
    );
  }
}

class _AboutPillarCard extends StatelessWidget {
  final String title;
  final Color accent;
  final String description;

  const _AboutPillarCard({
    required this.title,
    required this.accent,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3,
              color: accent,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Color(0xFFD4D4D4),
            ),
          ),
        ],
      ),
    );
  }
}

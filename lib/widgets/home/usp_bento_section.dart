import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class UspBentoSection extends StatelessWidget {
  const UspBentoSection({super.key});

  @override
  Widget build(BuildContext context) {
    // Matches banna-sprays/components/content/usp-bento.tsx mobile view
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'WHY BANNA',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.6,
              color: Color(0xFFFF3B1F),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Built for creators.\nTrusted for results.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.7,
              height: 1.14,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 22),

          // 1. Tall Spray Can Card (maker.webp, SINCE 2020, Makers. Artists. Builders.)
          Container(
            width: double.infinity,
            height: 380,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFF08080A),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/home/maker.webp',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.30),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                        ),
                        child: Text(
                          'SINCE 2020',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                            color: Colors.white.withValues(alpha: 0.65),
                          ),
                        ),
                      ),
                      const Text(
                        'Makers.\nArtists.\nBuilders.',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          height: 1.05,
                          letterSpacing: -0.6,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 2. Our Promise Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF08080A),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.10),
                    border: Border.all(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.22),
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      LucideIcons.shield,
                      size: 20,
                      color: Color(0xFFFBBF24),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'OUR PROMISE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    color: Color(0xFFFBBF24),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Consistent colour.\nReliable finish.\nBuilt to last.',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.18,
                    letterSpacing: -0.4,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Every Banna product is formulated to deliver dependable coverage, smooth application and durable performance—whether you're restoring, creating or protecting.",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.55,
                    color: Color(0xFFA3A3A3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 3. 120+ Colours & Finishes Card
          Container(
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFF08080A),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Image.asset(
                'assets/home/120-colours-finishes.webp',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

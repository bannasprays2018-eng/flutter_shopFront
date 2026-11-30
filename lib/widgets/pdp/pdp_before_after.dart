import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/constants.dart';
import '../../models/product.dart';

class BeforeAfterSlider extends StatefulWidget {
  final String beforeAsset;
  final String afterAsset;
  final double aspectRatio;

  const BeforeAfterSlider({
    super.key,
    required this.beforeAsset,
    required this.afterAsset,
    this.aspectRatio = 4 / 3,
  });

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _split = 0.5;

  void _updateSplit(Offset localPos, double width) {
    if (width <= 0) return;
    setState(() {
      _split = (localPos.dx / width).clamp(0.04, 0.96);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: widget.aspectRatio,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final dividerX = width * _split;

            return GestureDetector(
              onHorizontalDragDown: (d) => _updateSplit(d.localPosition, width),
              onHorizontalDragUpdate: (d) => _updateSplit(d.localPosition, width),
              onTapDown: (d) => _updateSplit(d.localPosition, width),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    widget.afterAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceElevated),
                  ),
                  ClipRect(
                    clipper: _LeftClipper(_split),
                    child: Image.asset(
                      widget.beforeAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: AppColors.surface),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: _badge('BEFORE'),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _badge('AFTER'),
                  ),
                  Positioned(
                    left: dividerX - 1,
                    top: 0,
                    bottom: 0,
                    child: Container(width: 2, color: Colors.white),
                  ),
                  Positioned(
                    left: dividerX - 18,
                    top: (constraints.maxHeight / 2) - 18,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.45),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.chevronLeft, size: 13, color: Colors.black),
                          Icon(LucideIcons.chevronRight, size: 13, color: Colors.black),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _badge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 1.0, color: Colors.white),
      ),
    );
  }
}

class _LeftClipper extends CustomClipper<Rect> {
  final double fraction;
  _LeftClipper(this.fraction);

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(_LeftClipper oldClipper) => oldClipper.fraction != fraction;
}

class WoodTransformationSection extends StatefulWidget {
  final Product product;

  const WoodTransformationSection({super.key, required this.product});

  @override
  State<WoodTransformationSection> createState() => _WoodTransformationSectionState();
}

class _WoodTransformationSectionState extends State<WoodTransformationSection> {
  static const List<Map<String, String>> _finishes = [
    {'key': 'red-brown', 'label': 'RED BROWN', 'image': 'assets/woods/beforeAfter/RedBrown.webp'},
    {'key': 'walnut', 'label': 'WALNUT WOOD', 'image': 'assets/woods/beforeAfter/Walnut.webp'},
    {'key': 'oak', 'label': 'OAK WOOD', 'image': 'assets/woods/beforeAfter/Oak.webp'},
    {'key': 'teak', 'label': 'TEAK WOOD', 'image': 'assets/woods/beforeAfter/TeakWood.webp'},
    {'key': 'rose-wood', 'label': 'ROSE WOOD', 'image': 'assets/woods/beforeAfter/RoseWood.webp'},
  ];

  late String _activeKey;

  @override
  void initState() {
    super.initState();
    final slug = widget.product.slug.toLowerCase();
    final title = widget.product.title.toLowerCase();
    if (slug.contains('teak') || title.contains('teak')) {
      _activeKey = 'teak';
    } else if (slug.contains('walnut') || title.contains('walnut')) {
      _activeKey = 'walnut';
    } else if (slug.contains('oak') || title.contains('oak')) {
      _activeKey = 'oak';
    } else if (slug.contains('rose') || title.contains('rose')) {
      _activeKey = 'rose-wood';
    } else {
      _activeKey = 'red-brown';
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _finishes.where((f) => f['key'] == _activeKey).firstOrNull ?? _finishes.first;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          RichText(
            textAlign: TextAlign.center,
            text: const TextSpan(
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.6, color: Colors.white),
              children: [
                TextSpan(text: 'See the '),
                TextSpan(text: 'transformation', style: TextStyle(color: Color(0xFFE09F3E))),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'From dull and tired to smooth, rich and refreshed.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Color(0xFFA3A3A3)),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _finishes.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final f = _finishes[idx];
                final active = f['key'] == _activeKey;
                return GestureDetector(
                  onTap: () => setState(() => _activeKey = f['key']!),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: active ? const Color(0xFFE09F3E) : const Color(0xFF141416),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: active ? const Color(0xFFE09F3E) : Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        f['label']!,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: active ? Colors.black : const Color(0xFFD4D4D4),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          BeforeAfterSlider(
            beforeAsset: 'assets/woods/beforeAfter/before.webp',
            afterAsset: current['image']!,
            aspectRatio: 4 / 3,
          ),
        ],
      ),
    );
  }
}

class AutomotiveBeforeAfterSection extends StatelessWidget {
  const AutomotiveBeforeAfterSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          RichText(
            textAlign: TextAlign.center,
            text: const TextSpan(
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.6, color: Colors.white),
              children: [
                TextSpan(text: 'From scratched to '),
                TextSpan(text: 'like new', style: TextStyle(color: AppColors.primary)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const BeforeAfterSlider(
            beforeAsset: 'assets/automotive/beforeAfter/Before.webp',
            afterAsset: 'assets/automotive/beforeAfter/after.webp',
            aspectRatio: 4 / 3,
          ),
        ],
      ),
    );
  }
}

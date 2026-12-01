import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants.dart';

/// Vertical floating right-edge "Offers" pill button matching
/// `banna-sprays/components/brand/sticky-offers-button.tsx`.
class StickyOffersButton extends StatefulWidget {
  final VoidCallback onTap;
  final bool visible;

  const StickyOffersButton({
    super.key,
    required this.onTap,
    this.visible = true,
  });

  @override
  State<StickyOffersButton> createState() => _StickyOffersButtonState();
}

class _StickyOffersButtonState extends State<StickyOffersButton> {
  static const double _defaultTopPct = 74.0;
  static const double _minSavedPct = 12.0;
  static const double _maxSavedPct = 88.0;

  final GlobalKey _buttonKey = GlobalKey();

  double _topPct = _defaultTopPct;
  bool _isDragging = false;
  bool _isPressed = false;
  double _dragStartCenterY = 0;
  double _dragAccumulatedDy = 0;
  double _buttonHeight = 136.0;

  @override
  void initState() {
    super.initState();
    _loadSavedPosition();
  }

  Future<void> _loadSavedPosition() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getDouble(AppConstants.keyOffersButtonYPct);
      if (saved != null &&
          !saved.isNaN &&
          saved >= _minSavedPct &&
          saved <= _maxSavedPct &&
          mounted) {
        setState(() => _topPct = saved);
      }
    } catch (_) {
      // Ignore storage read errors cleanly
    }
  }

  Future<void> _savePosition(double pct) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(
        AppConstants.keyOffersButtonYPct,
        double.parse(pct.toStringAsFixed(2)),
      );
    } catch (_) {
      // Ignore storage write errors cleanly
    }
  }

  void _measureHeightIfNeeded() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final box = _buttonKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize && mounted) {
        final h = box.size.height;
        if ((h - _buttonHeight).abs() > 1.0) {
          setState(() => _buttonHeight = h);
        }
      }
    });
  }

  double _clampCenterY(double rawCenterY, double viewportH) {
    final halfH = _buttonHeight / 2;
    final safePad = 16.0 + halfH;
    final minY = math.min(safePad, viewportH / 2);
    final maxY = math.max(minY, viewportH - safePad);
    return rawCenterY.clamp(minY, maxY).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) return const SizedBox.shrink();

    if (!_isDragging) {
      _measureHeightIfNeeded();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportH = constraints.maxHeight;
        if (viewportH <= 0) return const SizedBox.shrink();

        final centerY = _clampCenterY((_topPct / 100.0) * viewportH, viewportH);
        final topOffset = (centerY - (_buttonHeight / 2))
            .clamp(0.0, math.max(0.0, viewportH - _buttonHeight))
            .toDouble();

        final borderColor = _isDragging
            ? const Color(0x99FF3B1F)
            : Colors.white.withValues(alpha: _isPressed ? 0.40 : 0.20);

        return Stack(
          children: [
            Positioned(
              right: 0,
              top: topOffset,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (_) => setState(() => _isPressed = true),
                onTapUp: (_) => setState(() => _isPressed = false),
                onTapCancel: () => setState(() => _isPressed = false),
                onTap: () {
                  if (_isDragging) return;
                  widget.onTap();
                },
                onVerticalDragStart: (_) {
                  setState(() {
                    _isDragging = true;
                    _isPressed = true;
                    _dragStartCenterY = (_topPct / 100.0) * viewportH;
                    _dragAccumulatedDy = 0;
                  });
                },
                onVerticalDragUpdate: (details) {
                  _dragAccumulatedDy += details.delta.dy;
                  final nextCenterY = _clampCenterY(
                    _dragStartCenterY + _dragAccumulatedDy,
                    viewportH,
                  );
                  setState(() {
                    _topPct = (nextCenterY / viewportH) * 100.0;
                  });
                },
                onVerticalDragEnd: (_) {
                  final latestPct = _topPct;
                  setState(() {
                    _isDragging = false;
                    _isPressed = false;
                  });
                  _savePosition(latestPct);
                },
                onVerticalDragCancel: () {
                  setState(() {
                    _isDragging = false;
                    _isPressed = false;
                  });
                },
                child: AnimatedScale(
                  scale: _isDragging ? 1.05 : 1.0,
                  duration: _isDragging
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  child: Semantics(
                    button: true,
                    label: 'Open Available Offers and Coupons',
                    child: Container(
                      key: _buttonKey,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.95),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          bottomLeft: Radius.circular(16),
                        ),
                        border: Border(
                          left: BorderSide(color: borderColor, width: 1),
                          top: BorderSide(color: borderColor, width: 1),
                          bottom: BorderSide(color: borderColor, width: 1),
                        ),
                        boxShadow: _isDragging
                            ? const [
                                BoxShadow(
                                  color: Color(0x59FF3B1F),
                                  blurRadius: 30,
                                  offset: Offset(0, 8),
                                ),
                              ]
                            : [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.80),
                                  blurRadius: 25,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Two horizontal grip dots matching website design
                          Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Opacity(
                              opacity: _isDragging || _isPressed ? 0.8 : 0.4,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _GripDot(),
                                  const SizedBox(width: 4),
                                  _GripDot(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Vertical bottom-to-top "Offers" label
                          RotatedBox(
                            quarterTurns: 3,
                            child: Text(
                              'Offers',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                                height: 28 / 20,
                                letterSpacing: 0,
                                color: _isPressed
                                    ? AppColors.primary
                                    : Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Scalloped % badge oriented to match reference & website (-rotate-90)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 2),
                            child: RotatedBox(
                              quarterTurns: 3,
                              child: ScallopPercentBadge(size: 24),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GripDot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        shape: BoxShape.circle,
      ),
    );
  }
}

/// 8-lobed scalloped white badge with black `%` icon, matching `ScallopPercentBadge`
/// in `banna-sprays/components/brand/sticky-offers-button.tsx`.
class ScallopPercentBadge extends StatelessWidget {
  final double size;

  const ScallopPercentBadge({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ScallopPercentBadgePainter()),
    );
  }
}

class _ScallopPercentBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final arcRadius = Radius.circular(4.0 * s);

    // Exact 8-lobed badge path from SVG viewBox 0 0 24 24
    final badgePath = Path()
      ..moveTo(3.85 * s, 8.62 * s)
      ..arcToPoint(Offset(8.63 * s, 3.85 * s), radius: arcRadius, clockwise: true)
      ..arcToPoint(Offset(15.37 * s, 3.85 * s), radius: arcRadius, clockwise: true)
      ..arcToPoint(Offset(20.15 * s, 8.63 * s), radius: arcRadius, clockwise: true)
      ..arcToPoint(Offset(20.15 * s, 15.37 * s), radius: arcRadius, clockwise: true)
      ..arcToPoint(Offset(15.38 * s, 20.15 * s), radius: arcRadius, clockwise: true)
      ..arcToPoint(Offset(8.63 * s, 20.15 * s), radius: arcRadius, clockwise: true)
      ..arcToPoint(Offset(3.85 * s, 15.38 * s), radius: arcRadius, clockwise: true)
      ..arcToPoint(Offset(3.85 * s, 8.62 * s), radius: arcRadius, clockwise: true)
      ..close();

    final fillWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawPath(badgePath, fillWhite);

    final slashPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.4 * s
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(15.0 * s, 9.0 * s), Offset(9.0 * s, 15.0 * s), slashPaint);

    final dotPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(9.0 * s, 9.0 * s), 1.25 * s, dotPaint);
    canvas.drawCircle(Offset(15.0 * s, 15.0 * s), 1.25 * s, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

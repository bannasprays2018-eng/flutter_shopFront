import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/api_client.dart';
import '../../core/constants.dart';
import '../../models/public_coupon.dart';
import 'coupon_card.dart';

/// Opens the right-side sliding Offers & Coupons drawer matching
/// `banna-sprays/components/commerce/offers-drawer.tsx`.
Future<void> showOffersDrawer(
  BuildContext context, {
  ApiClient? apiClient,
  List<PublicCoupon>? cachedCoupons,
  bool alreadyFetched = false,
  ValueChanged<List<PublicCoupon>>? onCouponsLoaded,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close offers drawer',
    barrierColor: Colors.black.withValues(alpha: 0.70),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (dialogContext, _, __) {
      return OffersDrawerPanel(
        apiClient: apiClient,
        cachedCoupons: cachedCoupons,
        alreadyFetched: alreadyFetched,
        onCouponsLoaded: onCouponsLoaded,
        onClose: () => Navigator.of(dialogContext).pop(),
      );
    },
    transitionBuilder: (_, animation, __, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
  );
}

class OffersDrawerPanel extends StatefulWidget {
  final ApiClient? apiClient;
  final List<PublicCoupon>? cachedCoupons;
  final bool alreadyFetched;
  final ValueChanged<List<PublicCoupon>>? onCouponsLoaded;
  final VoidCallback onClose;

  const OffersDrawerPanel({
    super.key,
    this.apiClient,
    this.cachedCoupons,
    this.alreadyFetched = false,
    this.onCouponsLoaded,
    required this.onClose,
  });

  @override
  State<OffersDrawerPanel> createState() => _OffersDrawerPanelState();
}

class _OffersDrawerPanelState extends State<OffersDrawerPanel> {
  late List<PublicCoupon> _coupons;
  late bool _loading;
  late bool _hasFetched;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _coupons = widget.cachedCoupons ?? [];
    _hasFetched = widget.alreadyFetched;
    _loading = !widget.alreadyFetched;

    if (!widget.alreadyFetched) {
      _loadCoupons();
    }
  }

  Future<void> _loadCoupons() async {
    setState(() {
      _loading = true;
      _hasError = false;
    });

    try {
      final client = widget.apiClient ?? ApiClient();
      final res = await client.get(AppConstants.catalogCouponsEndpoint);
      final parsed = <PublicCoupon>[];
      if (res is Map && res['data'] is List) {
        for (final item in res['data'] as List) {
          if (item is Map<String, dynamic>) {
            parsed.add(PublicCoupon.fromJson(item));
          } else if (item is Map) {
            parsed.add(
              PublicCoupon.fromJson(Map<String, dynamic>.from(item)),
            );
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _coupons = parsed;
        _hasFetched = true;
        _loading = false;
      });
      widget.onCouponsLoaded?.call(parsed);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _coupons = [];
        _hasFetched = true;
        _hasError = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final panelWidth = math.min(screenW, 448.0); // w-full max-w-md

    return Align(
      alignment: Alignment.centerRight,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: panelWidth,
          height: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFF0F0F0F),
            border: Border(
              left: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.8),
                blurRadius: 32,
                offset: const Offset(-8, 0),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header: Available Coupons (count) + Close X
              Container(
                color: const Color(0xFF141414),
                child: SafeArea(
                  bottom: false,
                  child: Container(
                    height: 64,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Available Coupons ',
                                style: GoogleFonts.bricolageGrotesque(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                  color: Colors.white,
                                ),
                              ),
                              TextSpan(
                                text: '(${_coupons.length})',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFFA1A1A1),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: widget.onClose,
                          tooltip: 'Close offers drawer',
                          icon: Icon(
                            LucideIcons.x,
                            size: 20,
                            color: Colors.white.withValues(alpha: 0.70),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Coupons List
              Expanded(
                child: _loading && _coupons.isEmpty
                    ? const _CouponsSkeletonList()
                    : _coupons.isEmpty && _hasFetched
                        ? _EmptyCouponsState(
                            hasError: _hasError,
                            onRetry: _loadCoupons,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _coupons.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 16),
                            itemBuilder: (context, idx) =>
                                CouponCard(coupon: _coupons[idx]),
                          ),
              ),

              // Footer Tip
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF141414),
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                ),
                child: const SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          LucideIcons.alertCircle,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Copy a code above and paste it at checkout for instant savings.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFFA1A1A1),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CouponsSkeletonList extends StatefulWidget {
  const _CouponsSkeletonList();

  @override
  State<_CouponsSkeletonList> createState() => _CouponsSkeletonListState();
}

class _CouponsSkeletonListState extends State<_CouponsSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      lowerBound: 0.45,
      upperBound: 1.0,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _pulseController,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (_, __) => Container(
          height: 144,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
        ),
      ),
    );
  }
}

class _EmptyCouponsState extends StatelessWidget {
  final bool hasError;
  final VoidCallback onRetry;

  const _EmptyCouponsState({
    required this.hasError,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                LucideIcons.tag,
                size: 32,
                color: Color(0xFFA1A1A1),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'No active coupons right now',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Check back soon or sign up for announcements to receive exclusive promo codes!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFFA1A1A1),
              ),
            ),
            if (hasError) ...[
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: onRetry,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                ),
                child: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

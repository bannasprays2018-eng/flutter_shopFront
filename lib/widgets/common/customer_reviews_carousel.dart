import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/api_client.dart';
import '../../core/constants.dart';
import '../../models/product.dart';
import '../../screens/product_detail_screen.dart';

class CustomerReviewCardData {
  final String id;
  final String author;
  final String image; // Local asset path ('assets/...') or remote URL
  final String comment;
  final String productName;
  final String productSlug;
  final String productImage;

  const CustomerReviewCardData({
    required this.id,
    required this.author,
    required this.image,
    required this.comment,
    required this.productName,
    required this.productSlug,
    required this.productImage,
  });
}

/// Reusable horizontal UGC / testimonial carousel matching
/// `banna-sprays/components/home/auto-reviews.tsx` and
/// `banna-sprays/components/content/wood-ugc.tsx`.
class CustomerReviewsCarousel extends StatefulWidget {
  final String titlePrefix;
  final String titleHighlight;
  final String? titleSuffix;
  final String subtitle;
  final Color accentColor;
  final TextStyle? titleHighlightStyle;
  final List<CustomerReviewCardData> initialReviews;
  final String? apiEndpoint;
  final ApiClient? apiClient;
  final List<CustomerReviewCardData> Function(List<dynamic> raw, List<CustomerReviewCardData> fallback)? mapApiResponse;
  final ValueChanged<CustomerReviewCardData>? onShopProduct;

  const CustomerReviewsCarousel({
    super.key,
    required this.titlePrefix,
    required this.titleHighlight,
    this.titleSuffix,
    required this.subtitle,
    this.accentColor = AppColors.primary,
    this.titleHighlightStyle,
    required this.initialReviews,
    this.apiEndpoint,
    this.apiClient,
    this.mapApiResponse,
    this.onShopProduct,
  });

  @override
  State<CustomerReviewsCarousel> createState() =>
      _CustomerReviewsCarouselState();
}

class _CustomerReviewsCarouselState extends State<CustomerReviewsCarousel> {
  final ScrollController _scrollController = ScrollController();

  late List<CustomerReviewCardData> _reviews;
  int _activeDot = 0;

  @override
  void initState() {
    super.initState();
    _reviews = widget.initialReviews;
    _scrollController.addListener(_handleScroll);
    if (widget.apiEndpoint != null && widget.apiEndpoint!.isNotEmpty) {
      _loadRemoteReviews();
    }
  }

  @override
  void didUpdateWidget(covariant CustomerReviewsCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialReviews != widget.initialReviews &&
        _reviews == oldWidget.initialReviews) {
      _reviews = widget.initialReviews;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (!_scrollController.hasClients || _reviews.length <= 1) return;
    final pos = _scrollController.position;
    final maxScroll = pos.maxScrollExtent;
    final progress = maxScroll > 0 ? (pos.pixels / maxScroll) : 0.0;
    final nextDot =
        (progress * (_reviews.length - 1)).round().clamp(0, _reviews.length - 1);
    if (nextDot != _activeDot && mounted) {
      setState(() => _activeDot = nextDot);
    }
  }

  Future<void> _loadRemoteReviews() async {
    try {
      final client = widget.apiClient ?? ApiClient();
      final res = await client.get(widget.apiEndpoint!).catchError((_) => null);
      if (!mounted || res is! List || res.isEmpty) return;

      final List<CustomerReviewCardData> mapped;
      if (widget.mapApiResponse != null) {
        mapped = widget.mapApiResponse!(res, widget.initialReviews);
      } else {
        mapped = res
            .whereType<Map>()
            .map((raw) {
              final r = Map<String, dynamic>.from(raw);
              final photos = r['photos'] is List ? (r['photos'] as List) : [];
              final firstPhoto =
                  photos.isNotEmpty ? photos.first.toString() : '';
              return CustomerReviewCardData(
                id: r['id']?.toString() ?? '',
                author: (r['author_name']?.toString() ?? 'customer')
                    .replaceFirst(RegExp(r'^@'), ''),
                image: firstPhoto,
                comment: (r['body'] ?? r['title'] ?? '').toString(),
                productName: (r['product_name'] ?? '').toString(),
                productSlug: (r['product_slug'] ?? '').toString(),
                productImage: (r['product_image'] ?? '').toString(),
              );
            })
            .where((item) => item.comment.isNotEmpty)
            .toList();
      }

      if (mapped.isNotEmpty && mounted) {
        setState(() => _reviews = mapped);
      }
    } catch (_) {}
  }

  void _defaultOpenProduct(CustomerReviewCardData review) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          product: Product(
            id: review.productSlug,
            title: review.productName,
            slug: review.productSlug,
            price: 399,
            primaryImage: review.productImage,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_reviews.isEmpty) return const SizedBox.shrink();

    final horizontalPad = (MediaQuery.sizeOf(context).width * 0.05).clamp(
      16.0,
      24.0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  style: GoogleFonts.bricolageGrotesque(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    height: 1.05,
                    letterSpacing: -0.9,
                    color: Colors.white,
                  ),
                  children: [
                    TextSpan(text: widget.titlePrefix),
                    TextSpan(
                      text: widget.titleHighlight,
                      style: widget.titleHighlightStyle ??
                          TextStyle(color: widget.accentColor),
                    ),
                    if (widget.titleSuffix != null)
                      TextSpan(text: widget.titleSuffix),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.subtitle,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFA3A3A3),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Naturally-sized horizontal card track (prevents excess gap inside details)
        SingleChildScrollView(
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.only(
            left: horizontalPad,
            right: horizontalPad,
            bottom: 8,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < _reviews.length; i++) ...[
                _CustomerReviewCard(
                  review: _reviews[i],
                  accentColor: widget.accentColor,
                  onShopProduct: () {
                    if (widget.onShopProduct != null) {
                      widget.onShopProduct!(_reviews[i]);
                    } else {
                      _defaultOpenProduct(_reviews[i]);
                    }
                  },
                ),
                if (i < _reviews.length - 1) const SizedBox(width: 20),
              ],
            ],
          ),
        ),

        // Pagination Indicators
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_reviews.length, (idx) {
            final isActive = _activeDot == idx;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 6,
              width: isActive ? 24 : 6,
              decoration: BoxDecoration(
                color: isActive ? widget.accentColor : const Color(0xFF262626),
                borderRadius: BorderRadius.circular(999),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _CustomerReviewCard extends StatelessWidget {
  final CustomerReviewCardData review;
  final Color accentColor;
  final VoidCallback onShopProduct;

  const _CustomerReviewCard({
    required this.review,
    required this.accentColor,
    required this.onShopProduct,
  });

  Widget _buildHeroImage(String src) {
    if (src.isEmpty) {
      return Container(color: const Color(0xFF171717));
    }
    final isNet = src.startsWith('http://') || src.startsWith('https://');
    if (isNet) {
      return Image.network(
        src,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(color: const Color(0xFF171717)),
      );
    }
    return Image.asset(
      src,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(color: const Color(0xFF171717)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF020202),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Portrait 3:4 UGC Media Container matching website aspect-[3/4]
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF171717),
              border: Border(
                bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
              ),
            ),
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildHeroImage(review.image),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.25),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.55),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Details Panel with tight p-4 (16px) padding and exact 14px gap (space-y-3.5)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  review.author,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: Color(0xFFD4D4D4),
                  ),
                ),
                const SizedBox(height: 4),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 34),
                  child: Text(
                    review.comment,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.45,
                      color: Color(0xFFA3A3A3),
                    ),
                  ),
                ),
                if (review.productName.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _InnerProductShowcaseCard(
                    review: review,
                    accentColor: accentColor,
                    onTap: onShopProduct,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InnerProductShowcaseCard extends StatelessWidget {
  final CustomerReviewCardData review;
  final Color accentColor;
  final VoidCallback onTap;

  const _InnerProductShowcaseCard({
    required this.review,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF111216),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Ambient glow in bottom-left matching website bg-[#FF3B1F] blur-2xl opacity-25
            Positioned(
              left: -28,
              bottom: -28,
              child: IgnorePointer(
                child: Container(
                  width: 128,
                  height: 128,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        accentColor.withValues(alpha: 0.25),
                        accentColor.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  SizedBox(
                    width: 60,
                    height: 82,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: review.productImage.startsWith('http')
                          ? Image.network(
                              review.productImage,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(
                                LucideIcons.sprayCan,
                                color: Colors.white54,
                              ),
                            )
                          : Image.asset(
                              review.productImage,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(
                                LucideIcons.sprayCan,
                                color: Colors.white54,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          review.productName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6.5,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.35),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Builder(
                            builder: (_) {
                              final ctaFg =
                                  accentColor.computeLuminance() > 0.45
                                      ? Colors.black
                                      : Colors.white;
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'SHOP NOW',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.8,
                                      color: ctaFg,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    LucideIcons.arrowRight,
                                    size: 12,
                                    color: ctaFg,
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

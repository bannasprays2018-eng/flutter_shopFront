import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../models/banner_slide.dart';

class RangeBannerCard extends StatelessWidget {
  final BannerSlide banner;
  final VoidCallback? onTap;

  const RangeBannerCard({
    super.key,
    required this.banner,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final src = banner.resolvedMobileImage;
    final bool isNetwork = src.startsWith('http://') || src.startsWith('https://');

    // Matches banna-sprays RangeBanner mobile view: full-width 1125x1710 portrait image
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 1125 / 1710,
        child: isNetwork
            ? Image.network(
                src,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceElevated),
              )
            : Image.asset(
                src,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceElevated),
              ),
      ),
    );
  }
}

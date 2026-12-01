import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/common/shopfront_bottom_nav.dart';
import '../widgets/common/shopfront_footer.dart';
import 'search_screen.dart';
import 'shade_card_screen.dart';

class _StoryCardItem {
  final int id;
  final bool isTextCard;
  final String? headline;
  final String? image;
  final String? text;

  const _StoryCardItem({
    required this.id,
    this.isTextCard = false,
    this.headline,
    this.image,
    this.text,
  });
}

class _CultureCardItem {
  final String title;
  final String description;
  final String image;

  const _CultureCardItem({
    required this.title,
    required this.description,
    required this.image,
  });
}

/// About Banna storefront screen matching `banna-sprays/app/about/page.tsx`:
/// `AboutHero` -> `AboutFounder` -> `AboutStoryCards` -> `AboutCultureCards` -> `AboutVideo`.
class AboutScreen extends StatefulWidget {
  final ApiClient? apiClient;

  const AboutScreen({super.key, this.apiClient});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  static const List<_StoryCardItem> _storyCards = [
    _StoryCardItem(
      id: 1,
      isTextCard: true,
      headline: 'COLOUR FOR\nEVERY KIND\nOF CREATION',
    ),
    _StoryCardItem(
      id: 2,
      image: 'assets/aboutUs/about-us-page/card-2.webp',
      text:
          'Banna began in Sunkadakatte with a passion for colour & a vision to make spray paint more accessible.',
    ),
    _StoryCardItem(
      id: 3,
      image: 'assets/aboutUs/about-us-page/card-3.webp',
      text:
          'From skinny caps to wider-spray caps, we give graffiti artists more ways to bring their ideas to life.',
    ),
    _StoryCardItem(
      id: 4,
      image: 'assets/aboutUs/about-us-page/card-4.webp',
      text:
          'From blank walls to bold murals, our graffiti range helps artists bring their ideas to life in colour.',
    ),
    _StoryCardItem(
      id: 5,
      image: 'assets/aboutUs/about-us-page/card-5.webp',
      text:
          'From automotive touch-ups to wood finishing & DIY projects, Banna sprays find their place far beyond the canvas.',
    ),
    _StoryCardItem(
      id: 6,
      image: 'assets/aboutUs/about-us-page/card-6.webp',
      text:
          'Our automotive range makes it easier to find colours for popular car brands & refresh vehicle finishes.',
    ),
    _StoryCardItem(
      id: 7,
      image: 'assets/aboutUs/about-us-page/card-7.webp',
      text:
          'With Krayon DIY, metallic & fluorescent colours, creators can experiment with new shades, finishes & projects.',
    ),
  ];

  static const List<_CultureCardItem> _cultureCards = [
    _CultureCardItem(
      title: 'Brands, Events & Creative Collaborations',
      description:
          'We partner with brands, artists and events that share our passion for colour, creativity and self-expression',
      image: 'assets/aboutUs/brands-events-creative-collaborations.webp',
    ),
    _CultureCardItem(
      title: 'Artist Collaborations',
      description:
          'We team up with artists to bring bold ideas to life through colour, creativity & Banna sprays.',
      image: 'assets/aboutUs/artist-collaborations.webp',
    ),
  ];

  final ScrollController _storyScrollController = ScrollController();

  double _storyProgress = 0.0;
  bool _canScrollLeft = false;
  bool _canScrollRight = true;

  // Optional API config overrides from `/webUser/pages/about`
  String _heroImage = 'assets/aboutUs/heross.webp';
  String _founderImage = 'assets/aboutUs/amogh.webp';
  String _founderBadge = 'FOUNDER & CREATOR';
  String _founderName = 'Amogh Vishwanath';
  String _founderQuote =
      "A chemical engineer with a master's degree in Chemical Engineering and a second-generation entrepreneur, Amogh grew up around aerosol manufacturing.";
  String _fatherCompany = 'Technosprayon';
  String _fatherExperience = '27 years of experience';
  String _founderVision =
      "Banna became Amogh's way of taking that technical foundation somewhere different — into art, graffiti, creativity and everyday expression.";
  String _youtubeId = 'Dq_FYtJ9cOI';
  String _videoBadge = 'BRAND FILM';
  String _videoTitle = 'This is Banna.';
  String _videoSubtitle = 'Colour, creativity, community.';

  @override
  void initState() {
    super.initState();
    _storyScrollController.addListener(_onStoryScroll);
    _loadAboutConfig();
  }

  @override
  void dispose() {
    _storyScrollController.removeListener(_onStoryScroll);
    _storyScrollController.dispose();
    super.dispose();
  }

  void _onStoryScroll() {
    if (!_storyScrollController.hasClients) return;
    final pos = _storyScrollController.position;
    final maxScroll = pos.maxScrollExtent;
    final progress = maxScroll > 0 ? (pos.pixels / maxScroll).clamp(0.0, 1.0) : 0.0;
    final left = pos.pixels > 10;
    final right = pos.pixels < maxScroll - 10;
    if (progress != _storyProgress ||
        left != _canScrollLeft ||
        right != _canScrollRight) {
      setState(() {
        _storyProgress = progress;
        _canScrollLeft = left;
        _canScrollRight = right;
      });
    }
  }

  Future<void> _loadAboutConfig() async {
    final client = widget.apiClient ?? ApiClient();
    try {
      final res = await client.get('/webUser/pages/about').catchError((_) => null);
      if (!mounted || res is! Map || res['sections'] is! List) return;

      for (final raw in res['sections'] as List) {
        if (raw is! Map) continue;
        final type = raw['type']?.toString() ?? '';
        final cfg = raw['config'] is Map
            ? Map<String, dynamic>.from(raw['config'] as Map)
            : const <String, dynamic>{};

        if (type == 'about_hero' &&
            cfg['hero_image']?.toString().isNotEmpty == true) {
          _heroImage = _normalizeAssetOrUrl(cfg['hero_image'].toString());
        } else if (type == 'about_founder') {
          final img = cfg['founder_image']?.toString() ?? '';
          if (img.isNotEmpty &&
              !img.contains('51e6b8e3-0c99-4914-9094-cd818651b268.jpg')) {
            _founderImage = _normalizeAssetOrUrl(img);
          }
          if (cfg['founder_badge']?.toString().isNotEmpty == true) {
            _founderBadge = cfg['founder_badge'].toString();
          }
          if (cfg['founder_name']?.toString().isNotEmpty == true) {
            _founderName = cfg['founder_name'].toString();
          }
          if (cfg['quote']?.toString().isNotEmpty == true) {
            _founderQuote = cfg['quote'].toString();
          }
          if (cfg['father_company']?.toString().isNotEmpty == true) {
            _fatherCompany = cfg['father_company'].toString();
          }
          if (cfg['father_experience']?.toString().isNotEmpty == true) {
            _fatherExperience = cfg['father_experience'].toString();
          }
          if (cfg['vision']?.toString().isNotEmpty == true) {
            _founderVision = cfg['vision'].toString();
          }
        } else if (type == 'about_video') {
          final id = cfg['youtube_id']?.toString();
          if (id != null && id.isNotEmpty) _youtubeId = id;
          if (cfg['badge_text']?.toString().isNotEmpty == true) {
            _videoBadge = cfg['badge_text'].toString().toUpperCase();
          }
          if (cfg['title']?.toString().isNotEmpty == true) {
            _videoTitle = cfg['title'].toString();
          }
          if (cfg['subtitle']?.toString().isNotEmpty == true) {
            _videoSubtitle = cfg['subtitle'].toString();
          }
        }
      }

      if (mounted) setState(() {});
    } catch (_) {}
  }

  String _normalizeAssetOrUrl(String src) {
    if (src.startsWith('http://') || src.startsWith('https://')) return src;
    if (src.startsWith('/aboutUs/')) return 'assets$src';
    return src;
  }

  Widget _buildImage(String src, {BoxFit fit = BoxFit.cover}) {
    if (src.startsWith('http://') || src.startsWith('https://')) {
      return Image.network(
        src,
        fit: fit,
        width: double.infinity,
        errorBuilder: (_, __, ___) =>
            Container(color: AppColors.surfaceElevated),
      );
    }
    return Image.asset(
      src,
      fit: fit,
      width: double.infinity,
      errorBuilder: (_, __, ___) =>
          Container(color: AppColors.surfaceElevated),
    );
  }

  void _scrollStoryBy(int direction) {
    if (!_storyScrollController.hasClients) return;
    final target = (_storyScrollController.offset + direction * 260)
        .clamp(0.0, _storyScrollController.position.maxScrollExtent);
    _storyScrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _openVideoSheet() {
    final watchUrl = 'https://www.youtube.com/watch?v=$_youtubeId';
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0A0A0D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: Color(0x26FFFFFF)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Text(
                  _videoTitle,
                  style: GoogleFonts.bricolageGrotesque(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _videoSubtitle,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFFA3A3A3),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141418),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Text(
                    watchUrl,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFD4D4D4),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(LucideIcons.copy, size: 15),
                    label: const Text(
                      'Copy Brand Film Link',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: watchUrl));
                      Navigator.pop(sheetCtx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Copied YouTube link to clipboard'),
                          backgroundColor: AppColors.surfaceElevated,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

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
      body: RefreshIndicator(
        onRefresh: _loadAboutConfig,
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. AboutHero (16:9 full bleed)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: _buildImage(_heroImage),
              ),

              // 2. AboutFounder ("The story behind Banna")
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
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
                        children: const [
                          TextSpan(
                            text: 'The story',
                            style: TextStyle(color: AppColors.primary),
                          ),
                          TextSpan(text: ' behind Banna'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF111115), Color(0xFF0A0A0D)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.65),
                            blurRadius: 24,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Subtle background BANNA watermark
                          Positioned(
                            right: -12,
                            bottom: -18,
                            child: IgnorePointer(
                              child: Text(
                                'BANNA',
                                style: GoogleFonts.bricolageGrotesque(
                                  fontSize: 92,
                                  fontWeight: FontWeight.w900,
                                  height: 1,
                                  color: AppColors.primary.withValues(alpha: 0.18),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Portrait 4:5 with overlay badge & name
                                Container(
                                  clipBehavior: Clip.antiAlias,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.15),
                                    ),
                                    color: const Color(0xFF171717),
                                  ),
                                  child: AspectRatio(
                                    aspectRatio: 4 / 5,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        _buildImage(_founderImage),
                                        Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Colors.transparent,
                                                Colors.black.withValues(
                                                  alpha: 0.30,
                                                ),
                                                Colors.black.withValues(
                                                  alpha: 0.90,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          left: 18,
                                          right: 18,
                                          bottom: 18,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primary,
                                                  borderRadius:
                                                      BorderRadius.circular(999),
                                                ),
                                                child: Text(
                                                  _founderBadge,
                                                  style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: 0.9,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                _founderName,
                                                style: GoogleFonts
                                                    .bricolageGrotesque(
                                                  fontSize: 24,
                                                  fontWeight: FontWeight.w900,
                                                  height: 1.05,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 22),

                                Icon(
                                  LucideIcons.quote,
                                  size: 32,
                                  color:
                                      AppColors.primary.withValues(alpha: 0.45),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _founderQuote,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    height: 1.55,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                RichText(
                                  text: TextSpan(
                                    style: const TextStyle(
                                      fontSize: 15,
                                      height: 1.55,
                                      color: Color(0xFFD4D4D4),
                                    ),
                                    children: [
                                      const TextSpan(
                                        text: 'His father founded ',
                                      ),
                                      TextSpan(
                                        text: _fatherCompany,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const TextSpan(
                                        text:
                                            ', an industrial spray-paint manufacturer with more than ',
                                      ),
                                      TextSpan(
                                        text: _fatherExperience,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const TextSpan(text: '.'),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  _founderVision,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    height: 1.55,
                                    color: Color(0xFFA3A3A3),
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

              // 3. AboutStoryCards ("We're here to make colour go further")
              const SizedBox(height: 36),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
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
                        children: const [
                          TextSpan(
                            text: "We're here",
                            style: TextStyle(color: AppColors.primary),
                          ),
                          TextSpan(text: ' to make colour go further'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "From Bengaluru’s aerosol factories to graffiti, art, automotive & DIY, Banna brings colour to every new idea.",
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: Color(0xFFA3A3A3),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 440,
                child: ListView.separated(
                  controller: _storyScrollController,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _storyCards.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (_, idx) {
                    final card = _storyCards[idx];
                    if (card.isTextCard) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ShadeCardScreen(),
                            ),
                          );
                        },
                        child: Container(
                          width: 280,
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F0F12),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.10),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 12),
                              Text(
                                card.headline ??
                                    'COLOUR FOR\nEVERY KIND\nOF CREATION',
                                style: GoogleFonts.bricolageGrotesque(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  height: 1.08,
                                  letterSpacing: -0.8,
                                  color: Colors.white,
                                ),
                              ),
                              const Align(
                                alignment: Alignment.bottomRight,
                                child: Icon(
                                  LucideIcons.arrowRight,
                                  size: 28,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return Container(
                      width: 280,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: const Color(0xFF171717),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (card.image != null) _buildImage(card.image!),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.40),
                                  Colors.black.withValues(alpha: 0.95),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: 22,
                            right: 22,
                            bottom: 22,
                            child: Text(
                              card.text ?? '',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),

              // Interactive scrub indicator bar
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _CircleNavButton(
                    icon: LucideIcons.chevronLeft,
                    enabled: _canScrollLeft,
                    onTap: () => _scrollStoryBy(-1),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 180,
                    height: 4,
                    child: LayoutBuilder(
                      builder: (_, box) {
                        const thumbFraction = 0.28;
                        final thumbW = box.maxWidth * thumbFraction;
                        final maxLeft = box.maxWidth - thumbW;
                        return Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF262626),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                left: _storyProgress * maxLeft,
                                top: 0,
                                bottom: 0,
                                width: thumbW,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 14),
                  _CircleNavButton(
                    icon: LucideIcons.chevronRight,
                    enabled: _canScrollRight,
                    onTap: () => _scrollStoryBy(1),
                  ),
                ],
              ),

              // 4. AboutCultureCards ("A platform for creative culture")
              const SizedBox(height: 36),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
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
                        children: const [
                          TextSpan(
                            text: 'A platform',
                            style: TextStyle(color: AppColors.primary),
                          ),
                          TextSpan(text: ' for creative culture'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Supporting the artists, collaborations and communities that bring India's graffiti and street art culture to life.",
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: Color(0xFFA3A3A3),
                      ),
                    ),
                    const SizedBox(height: 18),
                    for (int i = 0; i < _cultureCards.length; i++) ...[
                      Container(
                        width: double.infinity,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F0F12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.10),
                          ),
                        ),
                        child: AspectRatio(
                          aspectRatio: 4 / 5,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _buildImage(_cultureCards[i].image),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withValues(alpha: 0.20),
                                      Colors.black.withValues(alpha: 0.40),
                                      Colors.black.withValues(alpha: 0.95),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 22,
                                right: 22,
                                bottom: 22,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _cultureCards[i].title,
                                      style: GoogleFonts.bricolageGrotesque(
                                        fontSize: 23,
                                        fontWeight: FontWeight.w900,
                                        height: 1.15,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _cultureCards[i].description,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        height: 1.45,
                                        color: Color(0xFFD4D4D4),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (i < _cultureCards.length - 1)
                        const SizedBox(height: 18),
                    ],
                  ],
                ),
              ),

              // 5. AboutVideo ("Brand Film - This is Banna.")
              const SizedBox(height: 36),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTap: _openVideoSheet,
                  child: Container(
                    width: double.infinity,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.10),
                      ),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFF3B1F), Color(0xFF050507)],
                      ),
                    ),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            'https://img.youtube.com/vi/$_youtubeId/maxresdefault.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.50),
                                  Colors.black.withValues(alpha: 0.15),
                                  Colors.black.withValues(alpha: 0.85),
                                ],
                              ),
                            ),
                          ),
                          Center(
                            child: Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                ),
                              ),
                              child: const Icon(
                                LucideIcons.play,
                                size: 22,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Positioned(
                            left: 20,
                            right: 20,
                            bottom: 18,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.60),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.12),
                                    ),
                                  ),
                                  child: Text(
                                    _videoBadge,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.2,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _videoTitle,
                                  style: GoogleFonts.bricolageGrotesque(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    height: 1.05,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _videoSubtitle,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFFD4D4D4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 36),
              const ShopfrontFooter(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ShopfrontBottomNav(
        currentIndex: 1,
        activeRoute: '/about',
        onTabSelected: (idx) {
          if (idx == 0) {
            Navigator.of(context).popUntil((r) => r.isFirst);
          } else if (idx == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            );
          }
        },
      ),
    );
  }
}

class _CircleNavButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _CircleNavButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: enabled ? 0.25 : 0.08),
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? Colors.white : Colors.white.withValues(alpha: 0.30),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../models/product.dart';
import '../models/public_coupon.dart';
import '../providers/auth_provider.dart';
import '../providers/home_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/common/mobile_nav_drawer.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/common/shopfront_bottom_nav.dart';
import '../widgets/common/shopfront_footer.dart';
import '../widgets/home/announcement_ticker.dart';
import '../widgets/home/hero_carousel.dart';
import '../widgets/home/offers_drawer.dart';
import '../widgets/home/pill_filter_bar.dart';
import '../widgets/home/product_card_item.dart';
import '../widgets/home/range_banner_card.dart';
import '../widgets/home/sticky_offers_button.dart';
import '../widgets/home/usp_bento_section.dart';
import '../widgets/home/view_all_card_item.dart';
import 'search_screen.dart';
import 'automotive_shop_screen.dart';
import 'fix_car_scratch_screen.dart';
import 'graffiti_shop_screen.dart';
import 'metal_protect_screen.dart';
import 'product_detail_screen.dart';
import 'restore_wood_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  bool _isOffersDrawerOpen = false;
  List<PublicCoupon> _cachedCoupons = [];
  bool _hasFetchedCoupons = false;
  bool? _syncedForAuth;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    try {
      final isAuth = Provider.of<AuthProvider>(context).isAuthenticated;
      if (_syncedForAuth != isAuth) {
        _syncedForAuth = isAuth;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          try {
            final wishlist = Provider.of<WishlistProvider>(context, listen: false);
            final catalog = Provider.of<HomeProvider>(context, listen: false).allProducts;
            wishlist.sync(
              isAuthenticated: isAuth,
              catalogFallback: catalog,
            );
          } catch (_) {}
        });
      }
    } catch (_) {}
  }

  Future<void> _openOffersDrawer() async {
    if (_isOffersDrawerOpen) return;
    setState(() => _isOffersDrawerOpen = true);
    try {
      await showOffersDrawer(
        context,
        cachedCoupons: _cachedCoupons,
        alreadyFetched: _hasFetchedCoupons,
        onCouponsLoaded: (coupons) {
          if (!mounted) return;
          setState(() {
            _cachedCoupons = coupons;
            _hasFetchedCoupons = true;
          });
        },
      );
    } finally {
      if (mounted) {
        setState(() => _isOffersDrawerOpen = false);
      }
    }
  }

  final List<PillFilterOption> _bestsellerTabs = const [
    PillFilterOption(key: 'all', label: 'All Products'),
    PillFilterOption(key: 'graffiti', label: 'Graffiti Spray Paints'),
    PillFilterOption(key: 'auto', label: 'Auto Spray Paints'),
    PillFilterOption(key: 'wood', label: 'Wood Polish Sprays'),
    PillFilterOption(key: 'accessories', label: 'Accessories'),
  ];

  // Matches banna-sprays/app/page.tsx mobileImage (900x1200) cards
  final List<Map<String, String>> _needs = const [
    {
      'title': 'Fix a Car Scratch',
      'description': 'Match your car’s colour and finish.',
      'image': 'assets/home/mobile/shop_by_need/fix_a_scratch_900x1200.webp',
    },
    {
      'title': 'Metallic Sprays',
      'description': 'Add a smooth metallic finish.',
      'image': 'assets/home/mobile/shop_by_need/Metallic_Spray_900x1200.webp',
    },
    {
      'title': 'Restore Wood',
      'description': 'Refresh and protect wooden surfaces.',
      'image': 'assets/home/mobile/shop_by_need/Restore_Wood_900x1200.webp',
    },
    {
      'title': 'Anti-Rust Spray',
      'description': 'Protect metal from rust and corrosion.',
      'image': 'assets/home/mobile/shop_by_need/Anti_Rust_900x1200.webp',
    },
    {
      'title': 'Create Graffiti',
      'description': '120+ colours for bold graffiti art.',
      'image': 'assets/home/mobile/shop_by_need/Create_Graffiti_900x1200.webp',
    },
    {
      'title': 'DIY Projects',
      'description': 'Easy sprays for your next DIY project.',
      'image': 'assets/home/mobile/shop_by_need/DIY_Projects_900x1200.webp',
    },
  ];

  Widget _buildSectionHeader({
    required String title,
    String? subtitle,
    String? eyebrow,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrow != null) ...[
            Text(
              eyebrow.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 3),
          ],
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.6,
              height: 1.1,
              color: AppColors.textPrimary,
            ),
          ),
          if (subtitle != null && subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildShopByNeedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          eyebrow: 'Start with your problem, not our products',
          title: 'Shop by need',
          subtitle: "Tell us what you're trying to do. We'll take you straight to the answer.",
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 215,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _needs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, idx) {
              final need = _needs[idx];
              return GestureDetector(
                onTap: () {
                  if (need['title'] == 'Fix a Car Scratch') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FixCarScratchScreen()),
                    );
                  } else if (need['title'] == 'Restore Wood') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RestoreWoodScreen()),
                    );
                  } else if (need['title'] == 'Anti-Rust Spray') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MetalProtectScreen()),
                    );
                  }
                },
                child: Container(
                  width: 160,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      need['image']!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceElevated),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.85),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            need['title']!,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.15,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            need['description']!,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFD4D4D4),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProductTrack({
    required List<Product> products,
    required bool isLoading,
    required String viewAllSublabel,
    VoidCallback? onViewAllTap,
  }) {
    if (products.isEmpty && isLoading) {
      return const SizedBox(
        height: 275,
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (products.isEmpty) {
      return const SizedBox(
        height: 140,
        child: Center(
          child: Text(
            'No products found for this filter.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ),
      );
    }

    return SizedBox(
      height: 278,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: products.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, idx) {
          if (idx == products.length) {
            return ViewAllCardItem(
              sublabel: viewAllSublabel,
              onTap: onViewAllTap,
            );
          }
          final prod = products[idx];
          return ProductCardItem(
            product: prod,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProductDetailScreen(product: prod)),
              );
            },
            onAddToCart: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Added "${prod.title}" to cart'),
                  backgroundColor: AppColors.surfaceElevated,
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTabbedShowcase({
    required String title,
    String? subtitle,
    required List<PillFilterOption> tabs,
    required String selectedKey,
    required ValueChanged<String> onSelected,
    required List<Product> products,
    required bool isLoading,
    required String viewAllSublabel,
    VoidCallback? onViewAllTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(title: title, subtitle: subtitle),
        const SizedBox(height: 12),
        PillFilterBar(
          options: tabs,
          selectedKey: selectedKey,
          onSelected: onSelected,
        ),
        const SizedBox(height: 14),
        _buildProductTrack(
          products: products,
          isLoading: isLoading,
          viewAllSublabel: viewAllSublabel,
          onViewAllTap: onViewAllTap,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeProvider>();

    final Widget homeBody = Scaffold(
      backgroundColor: const Color(0xFF020202),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(84),
        child: SafeArea(
          bottom: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnnouncementTicker(offers: home.announcements),
              const ShopfrontAppBar(),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () => home.loadHomeData(),
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Mobile Hero Auto Carousel (1125x1710 portrait)
              HeroCarousel(slides: home.heroSlides),
              const SizedBox(height: 28),

              // 2. USP Bento (Why Banna)
              const UspBentoSection(),
              const SizedBox(height: 32),

              // 3. Best Sellers
              _buildTabbedShowcase(
                title: 'Our bestsellers.\nLoved by creators.',
                tabs: _bestsellerTabs,
                selectedKey: home.selectedBestsellerTab,
                onSelected: home.setBestsellerTab,
                products: home.currentBestsellers,
                isLoading: home.isLoading,
                viewAllSublabel: 'Explore Best Sellers',
              ),
              const SizedBox(height: 28),

              // 4. Shop by Need
              _buildShopByNeedSection(),
              const SizedBox(height: 28),

              // 5. Graffiti Range Banner + Popular Graffiti Shades
              RangeBannerCard(banner: home.getRangeBanner('range-graffiti')),
              const SizedBox(height: 20),
              _buildTabbedShowcase(
                title: 'Popular graffiti shades',
                subtitle: 'Explore the colours artists love most',
                tabs: home.graffitiTabs,
                selectedKey: home.selectedGraffitiTab,
                onSelected: home.setGraffitiTab,
                products: home.currentGraffitiProducts,
                isLoading: home.isLoading,
                viewAllSublabel: 'Explore Graffiti Shades',
              ),
              const SizedBox(height: 28),

              // 6. Wood Care Range Banner + Bring Old Wood Back to Life
              RangeBannerCard(
                banner: home.getRangeBanner('range-wood'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RestoreWoodScreen()),
                  );
                },
              ),
              const SizedBox(height: 20),
              _buildTabbedShowcase(
                title: 'Bring old wood back to life',
                subtitle: 'Restore shine and protect your wooden surfaces',
                tabs: home.woodTabs,
                selectedKey: home.selectedWoodTab,
                onSelected: home.setWoodTab,
                products: home.currentWoodProducts,
                isLoading: home.isLoading,
                viewAllSublabel: 'Explore Wood Care',
                onViewAllTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RestoreWoodScreen()),
                  );
                },
              ),
              const SizedBox(height: 28),

              // 7. DIY Series Banner + Make More with Krayon
              RangeBannerCard(banner: home.getRangeBanner('range-diy')),
              const SizedBox(height: 20),
              _buildTabbedShowcase(
                title: 'Make more with Krayon',
                subtitle: 'Easy spray paint for all your DIY projects.',
                tabs: home.krayonTabs,
                selectedKey: home.selectedKrayonTab,
                onSelected: home.setKrayonTab,
                products: home.currentKrayonProducts,
                isLoading: home.isLoading,
                viewAllSublabel: 'Explore Krayon DIY',
              ),
              const SizedBox(height: 28),

              // 8. Automotive Range Banner + Bring Back the Perfect Finish
              RangeBannerCard(
                banner: home.getRangeBanner('range-automotive'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AutomotiveShopScreen()),
                  );
                },
              ),
              const SizedBox(height: 20),
              _buildTabbedShowcase(
                title: 'Bring back the perfect finish',
                subtitle: 'Restore, match and refresh your vehicle with ease.',
                tabs: home.autoTabs,
                selectedKey: home.selectedAutoTab,
                onSelected: home.setAutoTab,
                products: home.currentAutoProducts,
                isLoading: home.isLoading,
                viewAllSublabel: 'Explore Automotive',
                onViewAllTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AutomotiveShopScreen()),
                  );
                },
              ),
              const SizedBox(height: 36),

              // 9. Website Footer
              const ShopfrontFooter(),
            ],
          ),
        ),
      ),
          StickyOffersButton(
            visible: _navIndex == 0 && !_isOffersDrawerOpen,
            onTap: _openOffersDrawer,
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF020202),
      body: IndexedStack(
        index: _navIndex == 1 ? 1 : 0,
        children: [
          homeBody,
          const GraffitiShopScreen(embedded: true),
        ],
      ),
      bottomNavigationBar: ShopfrontBottomNav(
        currentIndex: _navIndex,
        activeRoute: _navIndex == 1 ? '/graffiti/shop' : '/',
        onTabSelected: (idx) {
          if (idx == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            );
            return;
          }
          setState(() => _navIndex = idx);
        },
        onMenuTap: () => showMobileNavDrawer(
          context,
          activeRoute: _navIndex == 1 ? '/graffiti/shop' : '/',
          onNavigateRoute: (route) {
            if (route == '/graffiti/shop') {
              setState(() => _navIndex = 1);
            } else {
              navigateFromMobileDrawer(context, route);
            }
          },
        ),
      ),
    );
  }
}

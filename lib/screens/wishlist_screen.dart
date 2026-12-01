import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/product.dart';
import '../providers/auth_provider.dart';
import '../providers/home_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/common/shopfront_bottom_nav.dart';
import '../widgets/common/shopfront_footer.dart';
import '../widgets/home/product_card_item.dart';
import 'login_screen.dart';
import 'product_detail_screen.dart';
import 'search_screen.dart';

/// Saved favorites / Wishlist screen mirroring `banna-sprays/app/account/wishlist/page.tsx`.
class WishlistScreen extends StatefulWidget {
  final ApiClient? apiClient;
  final bool? isAuthenticatedOverride;

  const WishlistScreen({
    super.key,
    this.apiClient,
    this.isAuthenticatedOverride,
  });

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  WishlistProvider? _fallbackProvider;
  bool _initialSyncScheduled = false;
  bool? _lastKnownAuth;

  WishlistProvider _resolveProvider(BuildContext context, {bool listen = true}) {
    try {
      return Provider.of<WishlistProvider>(context, listen: listen);
    } catch (_) {
      _fallbackProvider ??= WishlistProvider(apiClient: widget.apiClient);
      return _fallbackProvider!;
    }
  }

  bool _resolveIsAuthenticated(BuildContext context, {bool listen = true}) {
    if (widget.isAuthenticatedOverride != null) {
      return widget.isAuthenticatedOverride!;
    }
    try {
      return Provider.of<AuthProvider>(context, listen: listen)
          .isAuthenticated;
    } catch (_) {
      return false;
    }
  }

  List<Product> _resolveCatalogFallback(BuildContext context) {
    try {
      return Provider.of<HomeProvider>(context, listen: false).allProducts;
    } catch (_) {
      return const [];
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isAuth = _resolveIsAuthenticated(context, listen: false);
    if (!_initialSyncScheduled) {
      _initialSyncScheduled = true;
      _lastKnownAuth = isAuth;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _syncWishlist(force: true);
      });
    } else if (_lastKnownAuth != isAuth) {
      _lastKnownAuth = isAuth;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _syncWishlist(force: true);
      });
    }
  }

  @override
  void dispose() {
    _fallbackProvider?.dispose();
    super.dispose();
  }

  Future<void> _syncWishlist({bool force = false}) async {
    final provider = _resolveProvider(context, listen: false);
    final isAuth = _resolveIsAuthenticated(context, listen: false);
    final catalogFallback = _resolveCatalogFallback(context);
    await provider.sync(
      isAuthenticated: isAuth,
      catalogFallback: catalogFallback,
      force: force,
    );
  }

  Future<void> _openLogin() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
    if (!mounted) return;
    final provider = _resolveProvider(context, listen: false);
    final isAuth = _resolveIsAuthenticated(context, listen: false);
    if (isAuth) {
      await provider.mergeGuestWishlistToAccount();
    } else {
      await _syncWishlist(force: true);
    }
  }

  void _browseProducts() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else {
      Navigator.of(context).pushReplacementNamed('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = _resolveProvider(context, listen: true);
    final isAuth = _resolveIsAuthenticated(context, listen: true);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final int crossAxisCount = screenWidth >= 760 ? 3 : 2;

    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final items = provider.items;
        final isInitialLoading =
            provider.isLoading && !provider.hasLoaded && items.isEmpty;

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
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.pop(context);
                    } else {
                      Navigator.of(context).pushReplacementNamed('/');
                    }
                  },
                ),
              ),
            ),
          ),
          body: RefreshIndicator(
            onRefresh: () => _syncWishlist(force: true),
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            const Text(
                              'Wishlist',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.6,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '(${items.length})',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFA3A3A3),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isAuth
                              ? 'Your saved Banna favourites synced to your account.'
                              : 'Products you heart while browsing are saved here.',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFFA3A3A3),
                            height: 1.4,
                          ),
                        ),
                        if (!isAuth && items.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _GuestSyncBanner(onSignIn: _openLogin),
                        ],
                      ],
                    ),
                  ),
                ),
                if (isInitialLoading)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.59,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (_, __) => const _WishlistSkeletonCard(),
                        childCount: 4,
                      ),
                    ),
                  )
                else if (provider.error != null && items.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 36),
                      child: _WishlistErrorCard(
                        message: provider.error!,
                        onRetry: () => _syncWishlist(force: true),
                      ),
                    ),
                  )
                else if (items.isEmpty)
                  SliverToBoxAdapter(
                    child: _WishlistEmptyState(
                      isAuthenticated: isAuth,
                      onBrowse: _browseProducts,
                      onSignIn: _openLogin,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.59,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final product = items[index];
                          return ProductCardItem(
                            product: product,
                            isWishlisted: true,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ProductDetailScreen(product: product),
                                ),
                              );
                            },
                            onToggleWishlist: () {
                              provider.remove(
                                product.id,
                                isAuthenticated: isAuth,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Removed "${product.title}" from wishlist',
                                  ),
                                  backgroundColor: AppColors.surfaceElevated,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                            onAddToCart: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Added "${product.title}" to cart',
                                  ),
                                  backgroundColor: AppColors.surfaceElevated,
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                          );
                        },
                        childCount: items.length,
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                const SliverToBoxAdapter(child: ShopfrontFooter()),
              ],
            ),
          ),
          bottomNavigationBar: ShopfrontBottomNav(
            currentIndex: 3,
            activeRoute: '/wishlist',
            onTabSelected: (idx) {
              if (idx == 0) {
                _browseProducts();
              } else if (idx == 2) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SearchScreen()),
                );
              }
            },
          ),
        );
      },
    );
  }
}

class _GuestSyncBanner extends StatelessWidget {
  final VoidCallback onSignIn;

  const _GuestSyncBanner({required this.onSignIn});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Row(
        children: [
          const Icon(
            LucideIcons.sparkles,
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Sign in to sync your wishlist across devices.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFFD4D4D4),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: onSignIn,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Sign in',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WishlistSkeletonCard extends StatelessWidget {
  const _WishlistSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Container(color: const Color(0xFF1A1A1A)),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 12,
                  width: 105,
                  decoration: BoxDecoration(
                    color: const Color(0xFF222222),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 10,
                  width: 72,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1C1C),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  height: 32,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF202020),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WishlistErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _WishlistErrorCard({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(
        children: [
          const Icon(
            LucideIcons.alertCircle,
            size: 28,
            color: AppColors.primary,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFFD4D4D4),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Try again',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _WishlistEmptyState extends StatelessWidget {
  final bool isAuthenticated;
  final VoidCallback onBrowse;
  final VoidCallback onSignIn;

  const _WishlistEmptyState({
    required this.isAuthenticated,
    required this.onBrowse,
    required this.onSignIn,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: const Icon(
              LucideIcons.heart,
              size: 32,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Your wishlist is empty',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const SizedBox(
            width: 300,
            child: Text(
              'Tap the heart on any product to save it here for later.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: Color(0xFFA3A3A3),
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton(
                onPressed: onBrowse,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Browse products',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (!isAuthenticated)
                OutlinedButton(
                  onPressed: onSignIn,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Sign in to sync',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

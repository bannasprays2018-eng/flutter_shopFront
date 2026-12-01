import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/banner_slide.dart';
import '../providers/auth_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/common/banna_logo.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/common/shopfront_bottom_nav.dart';
import '../widgets/home/offers_drawer.dart';
import 'addresses_screen.dart';
import 'login_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'wishlist_screen.dart';

/// Customer account hub mirroring `banna-sprays/components/account/mobile-account-hub.tsx`.
class AccountScreen extends StatefulWidget {
  final String initialSection;
  final ApiClient? apiClient;
  final bool? isAuthenticatedOverride;
  final UserModel? userOverride;

  const AccountScreen({
    super.key,
    this.initialSection = 'hub',
    this.apiClient,
    this.isAuthenticatedOverride,
    this.userOverride,
  });

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final ApiClient _apiClient;

  bool _loadingExtras = false;
  List<Map<String, dynamic>> _orders = [];
  List<Map<String, dynamic>> _addresses = [];

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient ?? ApiClient();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadAccountData();
    });
  }

  AuthProvider? _maybeAuth({bool listen = false}) {
    try {
      return Provider.of<AuthProvider>(context, listen: listen);
    } catch (_) {
      return null;
    }
  }

  bool _resolveIsAuthenticated({bool listen = true}) {
    if (widget.isAuthenticatedOverride != null) {
      return widget.isAuthenticatedOverride!;
    }
    return _maybeAuth(listen: listen)?.isAuthenticated ?? false;
  }

  UserModel? _resolveUser({bool listen = true}) {
    if (widget.userOverride != null) return widget.userOverride;
    return _maybeAuth(listen: listen)?.user;
  }

  int _wishlistCount(BuildContext context) {
    try {
      return Provider.of<WishlistProvider>(context).count;
    } catch (_) {
      return 0;
    }
  }

  Future<void> _loadAccountData() async {
    if (!_resolveIsAuthenticated(listen: false)) return;

    setState(() => _loadingExtras = true);
    try {
      final results = await Future.wait([
        _apiClient.get('/web/orders').catchError((_) => null),
        _apiClient.get('/web/addresses').catchError((_) => null),
      ]);

      List<Map<String, dynamic>> extract(dynamic res) {
        if (res is List) {
          return res
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
        if (res is Map && res['data'] is List) {
          return (res['data'] as List)
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
        return [];
      }

      if (!mounted) return;
      setState(() {
        _orders = extract(results[0]);
        _addresses = extract(results[1]);
        _loadingExtras = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingExtras = false);
    }
  }

  void _openSupportDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF141416),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
        title: const Row(
          children: [
            Icon(LucideIcons.messageCircle, color: AppColors.primary, size: 20),
            SizedBox(width: 8),
            Text(
              'Customer Support',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        content: const Text(
          'Need help with an order, colour recommendation, or account inquiry? Reach out to support@bannasprays.com.',
          style: TextStyle(
            color: Color(0xFFD4D4D4),
            fontSize: 13,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(
                const ClipboardData(text: 'support@bannasprays.com'),
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Support email copied to clipboard'),
                  backgroundColor: AppColors.surfaceElevated,
                ),
              );
            },
            child: const Text(
              'Copy email',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAuth = _resolveIsAuthenticated(listen: true);
    final user = _resolveUser(listen: true);
    final wishCount = _wishlistCount(context);

    final String userName =
        (user?.name?.trim().isNotEmpty == true) ? user!.name!.trim() : 'Banna Creator';
    final String rawPhone = user?.phone.trim() ?? '';
    final String displayPhone = rawPhone.isEmpty
        ? ''
        : (rawPhone.startsWith('+91') ? rawPhone : '+91 $rawPhone');
    final String avatarLetter = userName.substring(0, 1).toUpperCase();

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
      body: !isAuth || user == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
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
                        LucideIcons.user,
                        size: 32,
                        color: Color(0xFFA3A3A3),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Sign in to your account',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Manage your orders, saved addresses, and exclusive savings.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFFA3A3A3),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'SIGN IN / REGISTER',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadAccountData,
              color: AppColors.primary,
              backgroundColor: AppColors.surface,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                children: [
                  const Text(
                    'My Account',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.6,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Sleek Gradient User Details Card matching MobileAccountHub
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF26153A),
                          Color(0xFF161220),
                          Color(0xFF0D0A14),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.bottomLeft,
                              end: Alignment.topRight,
                              colors: [
                                Color(0xFFF59E0B),
                                Color(0xFFA855F7),
                                Color(0xFFF43F5E),
                              ],
                            ),
                          ),
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF161220),
                            ),
                            child: Center(
                              child: Text(
                                avatarLetter,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFFCD34D),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                userName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              if (displayPhone.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  displayPhone,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontFamily: 'monospace',
                                    color: Color(0xFFD4D4D4),
                                  ),
                                ),
                              ],
                              if (user.email?.isNotEmpty == true) ...[
                                const SizedBox(height: 2),
                                Text(
                                  user.email!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFFA3A3A3),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Grouped Navigation Card mirroring MobileAccountHub
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF121212),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.10),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _HubMenuTile(
                          icon: LucideIcons.shoppingBag,
                          label: 'Orders',
                          subtitle: _loadingExtras
                              ? 'Checking orders...'
                              : (_orders.isEmpty
                                  ? 'No orders placed yet'
                                  : '${_orders.length} order(s)'),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const OrdersScreen(),
                            ),
                          ),
                        ),
                        _tileDivider(),
                        _HubMenuTile(
                          icon: LucideIcons.heart,
                          label: 'Wishlist',
                          subtitle: 'Saved products and colours',
                          badge: wishCount > 0 ? '$wishCount' : null,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const WishlistScreen(),
                            ),
                          ),
                        ),
                        _tileDivider(),
                        _HubMenuTile(
                          icon: LucideIcons.mapPin,
                          label: 'Saved Addresses',
                          subtitle: _loadingExtras
                              ? 'Loading addresses...'
                              : (_addresses.isEmpty
                                  ? 'Add a delivery address'
                                  : '${_addresses.length} saved address(es)'),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddressesScreen(),
                            ),
                          ),
                        ),
                        _tileDivider(),
                        _HubMenuTile(
                          icon: LucideIcons.user,
                          label: 'Profile',
                          subtitle: 'Edit name, email & preferences',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfileScreen(),
                            ),
                          ),
                        ),
                        _tileDivider(),
                        _HubMenuTile(
                          icon: LucideIcons.tag,
                          label: 'Coupons & Offers',
                          subtitle: 'View and copy active promo codes',
                          onTap: () => showOffersDrawer(context),
                        ),
                        _tileDivider(),
                        _HubMenuTile(
                          icon: LucideIcons.messageCircle,
                          label: 'Customer Support',
                          subtitle: 'Get help with orders or delivery',
                          onTap: _openSupportDialog,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  Center(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await _maybeAuth(listen: false)?.logout();
                        if (!context.mounted) return;
                        try {
                          await context.read<WishlistProvider>().clear();
                        } catch (_) {}
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Signed out successfully'),
                            backgroundColor: AppColors.surfaceElevated,
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFFB7185),
                        side: BorderSide(
                          color: const Color(0xFFF43F5E)
                              .withValues(alpha: 0.45),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 36,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(LucideIcons.logOut, size: 16),
                      label: const Text(
                        'Log Out',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Center(
                    child: Opacity(
                      opacity: 0.4,
                      child: BannaLogo(height: 28),
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: ShopfrontBottomNav(
        currentIndex: 4,
        activeRoute: '/account',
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

  Widget _tileDivider() {
    return Divider(
      height: 1,
      color: Colors.white.withValues(alpha: 0.06),
    );
  }
}

class _HubMenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;

  const _HubMenuTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 19, color: const Color(0xFFD4D4D4)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFFA3A3A3),
                    ),
                  ),
                ],
              ),
            ),
            if (badge != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            const Icon(
              LucideIcons.chevronRight,
              size: 16,
              color: Color(0xFFF43F5E),
            ),
          ],
        ),
      ),
    );
  }
}

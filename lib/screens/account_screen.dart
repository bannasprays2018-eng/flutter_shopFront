import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../providers/auth_provider.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/home/offers_drawer.dart';
import 'login_screen.dart';

/// Customer account & profile screen reached from the side drawer's Account section.
class AccountScreen extends StatefulWidget {
  final String initialSection;

  const AccountScreen({
    super.key,
    this.initialSection = 'profile',
  });

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final ApiClient _apiClient = ApiClient();

  bool _loadingExtras = false;
  List<Map<String, dynamic>> _orders = [];
  List<Map<String, dynamic>> _addresses = [];

  @override
  void initState() {
    super.initState();
    _loadAccountData();
  }

  Future<void> _loadAccountData() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) return;

    setState(() => _loadingExtras = true);
    try {
      final results = await Future.wait([
        _apiClient.get('/web/orders').catchError((_) => null),
        _apiClient.get('/web/addresses').catchError((_) => null),
      ]);

      List<Map<String, dynamic>> extract(dynamic res) {
        if (res is List) {
          return res.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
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

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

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
      body: !auth.isAuthenticated || user == null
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
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'YOUR ACCOUNT',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    user.name?.isNotEmpty == true ? user.name! : 'Customer',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                      color: Colors.white,
                    ),
                  ),
                  if (user.phone.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      user.phone,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFFA3A3A3),
                      ),
                    ),
                  ],
                  if (user.email?.isNotEmpty == true) ...[
                    const SizedBox(height: 2),
                    Text(
                      user.email!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFFA3A3A3),
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),

                  _AccountSectionCard(
                    icon: LucideIcons.package,
                    title: 'Order history',
                    subtitle: _loadingExtras
                        ? 'Loading orders...'
                        : _orders.isEmpty
                            ? 'No orders placed yet'
                            : '${_orders.length} order(s) found',
                  ),
                  const SizedBox(height: 12),
                  _AccountSectionCard(
                    icon: LucideIcons.mapPin,
                    title: 'Saved addresses',
                    subtitle: _loadingExtras
                        ? 'Loading addresses...'
                        : _addresses.isEmpty
                            ? 'No saved delivery addresses yet'
                            : '${_addresses.length} saved address(es)',
                  ),
                  const SizedBox(height: 12),
                  _AccountSectionCard(
                    icon: LucideIcons.tag,
                    title: 'Available coupons & offers',
                    subtitle: 'View and copy active promo codes',
                    onTap: () => showOffersDrawer(context),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await auth.logout();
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
                        foregroundColor: const Color(0xFFFF4D4F),
                        side: BorderSide(
                          color: const Color(0xFFFF4D4F).withValues(alpha: 0.4),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(LucideIcons.logOut, size: 16),
                      label: const Text(
                        'LOGOUT',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _AccountSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _AccountSectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFA3A3A3),
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: Color(0xFFA3A3A3),
              ),
          ],
        ),
      ),
    );
  }
}

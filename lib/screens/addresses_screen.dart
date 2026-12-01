import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/customer_address.dart';
import '../providers/auth_provider.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/common/shopfront_bottom_nav.dart';
import '../widgets/common/shopfront_footer.dart';
import 'login_screen.dart';
import 'search_screen.dart';

/// Saved delivery addresses screen mirroring `banna-sprays/app/account/addresses/page.tsx`
/// and Step 2 of `banna-sprays/components/account/add-address-dialog.tsx`.
class AddressesScreen extends StatefulWidget {
  final ApiClient? apiClient;
  final bool? isAuthenticatedOverride;

  const AddressesScreen({
    super.key,
    this.apiClient,
    this.isAuthenticatedOverride,
  });

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  late final ApiClient _apiClient;
  List<CustomerAddress> _addresses = [];
  bool _loading = true;
  String? _error;
  bool _initialLoadTriggered = false;

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient ?? ApiClient();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialLoadTriggered) {
      _initialLoadTriggered = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_resolveIsAuthenticated(listen: false)) {
          _fetchAddresses();
        } else {
          setState(() => _loading = false);
        }
      });
    }
  }

  bool _resolveIsAuthenticated({bool listen = true}) {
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

  Future<void> _fetchAddresses() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await _apiClient.get('/web/addresses');
      if (!mounted) return;

      final List<CustomerAddress> parsed = [];
      final rawList = res is List
          ? res
          : (res is Map && res['data'] is List ? res['data'] as List : const []);
      for (final raw in rawList) {
        if (raw is Map) {
          parsed.add(CustomerAddress.fromJson(Map<String, dynamic>.from(raw)));
        }
      }

      setState(() {
        _addresses = _dedupe(parsed);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  List<CustomerAddress> _dedupe(List<CustomerAddress> list) {
    final List<CustomerAddress> result = [];
    final Set<String> seenIds = {};
    for (final item in list) {
      if (item.line1.trim().isEmpty) continue;
      if (item.id.isNotEmpty && seenIds.contains(item.id)) continue;
      if (item.id.isNotEmpty) seenIds.add(item.id);
      result.add(item);
    }
    if (result.isNotEmpty && !result.any((a) => a.isDefault)) {
      result[0] = result[0].copyWith(isDefault: true);
    }
    return result;
  }

  Future<void> _openAddressForm([CustomerAddress? existing]) async {
    final CustomerAddress? savedInput =
        await showModalBottomSheet<CustomerAddress>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141416),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddressFormSheet(initial: existing),
    );

    if (savedInput == null || !mounted) return;

    try {
      if (existing != null && existing.id.isNotEmpty) {
        await _apiClient.put(
          '/web/addresses/${existing.id}',
          savedInput.toApiPayload(),
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Address updated successfully'),
            backgroundColor: AppColors.surfaceElevated,
          ),
        );
      } else {
        await _apiClient.post('/web/addresses', savedInput.toApiPayload());
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Address added successfully'),
            backgroundColor: AppColors.surfaceElevated,
          ),
        );
      }
      await _fetchAddresses();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: const Color(0xFFB91C1C),
        ),
      );
    }
  }

  Future<void> _setAsDefault(CustomerAddress address) async {
    try {
      await _apiClient.put('/web/addresses/${address.id}', {
        'is_default': true,
      });
      if (!mounted) return;
      await _fetchAddresses();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${address.label}" set as default address'),
          backgroundColor: AppColors.surfaceElevated,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: const Color(0xFFB91C1C),
        ),
      );
    }
  }

  Future<void> _confirmDeleteAddress(CustomerAddress address) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF161618),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
        title: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFF43F5E).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFF43F5E).withValues(alpha: 0.25),
                ),
              ),
              child: const Icon(
                LucideIcons.trash2,
                color: Color(0xFFF43F5E),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Delete this address?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to delete "${address.label}" from your saved addresses? This action cannot be undone.',
              style: const TextStyle(
                color: Color(0xFFA3A3A3),
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E22),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    address.formattedSummary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFA3A3A3),
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFD4D4D4),
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE11D48),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(LucideIcons.trash2, size: 15),
                  label: const Text(
                    'Delete',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await _apiClient.delete('/web/addresses/${address.id}');
      if (!mounted) return;
      await _fetchAddresses();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Deleted "${address.label}"'),
          backgroundColor: AppColors.surfaceElevated,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: const Color(0xFFB91C1C),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAuth = _resolveIsAuthenticated(listen: true);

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
      body: !isAuth
          ? _buildSignedOutView(context)
          : RefreshIndicator(
              onRefresh: _fetchAddresses,
              color: AppColors.primary,
              backgroundColor: AppColors.surface,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Saved Addresses',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.6,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Top Add New Address Card matching website
                          InkWell(
                            onTap: () => _openAddressForm(),
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFF121212),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.10),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      LucideIcons.plus,
                                      size: 20,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Text(
                                      'Add New Address',
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    LucideIcons.chevronRight,
                                    size: 18,
                                    color: Color(0xFFA3A3A3),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_loading)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 56),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    )
                  else if (_error != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444)
                                .withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFEF4444)
                                  .withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Unable to load addresses',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFF87171),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _error!,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFFFCA5A5),
                                ),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: _fetchAddresses,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFEF4444),
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else if (_addresses.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: const Color(0xFF121212),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.14),
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  LucideIcons.mapPin,
                                  size: 24,
                                  color: Color(0xFFA3A3A3),
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'No saved addresses yet',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Add your delivery addresses to enjoy fast one-click checkout.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFFA3A3A3),
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 18),
                              ElevatedButton.icon(
                                onPressed: () => _openAddressForm(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 11,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(LucideIcons.plus, size: 16),
                                label: const Text(
                                  'Add your first address',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF121212),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.10),
                            ),
                          ),
                          child: Column(
                            children: _addresses.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final addr = entry.value;
                              final isHome =
                                  addr.label.toLowerCase().contains('home') ||
                                      addr.tag == 'home';
                              final isWork =
                                  addr.label.toLowerCase().contains('work') ||
                                      addr.tag == 'work';

                              return Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 42,
                                          height: 42,
                                          decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.05),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: Colors.white
                                                  .withValues(alpha: 0.10),
                                            ),
                                          ),
                                          child: Icon(
                                            isHome
                                                ? LucideIcons.home
                                                : isWork
                                                    ? LucideIcons.briefcase
                                                    : LucideIcons.mapPin,
                                            size: 19,
                                            color: const Color(0xFFD4D4D4),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Wrap(
                                                crossAxisAlignment:
                                                    WrapCrossAlignment.center,
                                                spacing: 8,
                                                runSpacing: 4,
                                                children: [
                                                  Text(
                                                    addr.label,
                                                    style: const TextStyle(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  if (addr.distance.isNotEmpty)
                                                    Text(
                                                      '• ${addr.distance}',
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color:
                                                            Color(0xFFA3A3A3),
                                                      ),
                                                    ),
                                                  if (addr.isDefault)
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 8,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                          0xFF10B981,
                                                        ).withValues(
                                                          alpha: 0.15,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(999),
                                                        border: Border.all(
                                                          color: const Color(
                                                            0xFF10B981,
                                                          ).withValues(
                                                            alpha: 0.30,
                                                          ),
                                                        ),
                                                      ),
                                                      child: const Text(
                                                        'DEFAULT',
                                                        style: TextStyle(
                                                          fontSize: 9.5,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          color: Color(
                                                            0xFF34D399,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                addr.formattedSummary,
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  color: Color(0xFFA3A3A3),
                                                  height: 1.45,
                                                ),
                                              ),
                                              if (addr.receiverName
                                                      .isNotEmpty ||
                                                  addr.phone.isNotEmpty) ...[
                                                const SizedBox(height: 8),
                                                Wrap(
                                                  spacing: 6,
                                                  runSpacing: 2,
                                                  children: [
                                                    if (addr.receiverName
                                                        .isNotEmpty)
                                                      Text.rich(
                                                        TextSpan(
                                                          text:
                                                              'Receiver Name: ',
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: Colors.white,
                                                          ),
                                                          children: [
                                                            TextSpan(
                                                              text: addr
                                                                  .receiverName,
                                                              style:
                                                                  const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                color: Color(
                                                                  0xFFD4D4D4,
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    if (addr.phone.isNotEmpty)
                                                      Text.rich(
                                                        TextSpan(
                                                          text:
                                                              'Phone Number: ',
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: Colors.white,
                                                          ),
                                                          children: [
                                                            TextSpan(
                                                              text: addr.phone,
                                                              style:
                                                                  const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                color: Color(
                                                                  0xFFD4D4D4,
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ],
                                              if (!addr.isDefault) ...[
                                                const SizedBox(height: 8),
                                                InkWell(
                                                  onTap: () =>
                                                      _setAsDefault(addr),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  child: const Padding(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                      vertical: 2,
                                                    ),
                                                    child: Text(
                                                      'Set as default',
                                                      style: TextStyle(
                                                        fontSize: 11.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color:
                                                            AppColors.primary,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              tooltip: 'Edit address',
                                              onPressed: () =>
                                                  _openAddressForm(addr),
                                              icon: const Icon(
                                                LucideIcons.pencil,
                                                size: 16,
                                                color: Color(0xFFA3A3A3),
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                            IconButton(
                                              tooltip: 'Delete address',
                                              onPressed: () =>
                                                  _confirmDeleteAddress(addr),
                                              icon: const Icon(
                                                LucideIcons.trash2,
                                                size: 16,
                                                color: Color(0xFFA3A3A3),
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (idx < _addresses.length - 1)
                                    Divider(
                                      height: 1,
                                      color: Colors.white
                                          .withValues(alpha: 0.08),
                                    ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: ShopfrontFooter()),
                ],
              ),
            ),
      bottomNavigationBar: ShopfrontBottomNav(
        currentIndex: 4,
        activeRoute: '/account/addresses',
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

  Widget _buildSignedOutView(BuildContext context) {
    return Center(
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
                LucideIcons.mapPin,
                size: 32,
                color: Color(0xFFA3A3A3),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Sign in to manage addresses',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Save delivery locations and set your default checkout address.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFFA3A3A3)),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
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
    );
  }
}

class _AddressFormSheet extends StatefulWidget {
  final CustomerAddress? initial;

  const _AddressFormSheet({this.initial});

  @override
  State<_AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends State<_AddressFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late String _saveAs; // 'home' | 'work' | 'others'
  late final TextEditingController _otherLabelController;
  late final TextEditingController _line1Controller;
  late final TextEditingController _line2Controller;
  late final TextEditingController _landmarkController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _pincodeController;
  late final TextEditingController _receiverNameController;
  late final TextEditingController _phoneController;
  bool _isDefault = false;

  @override
  void initState() {
    super.initState();
    final init = widget.initial;
    _saveAs = init?.tag ?? 'home';
    _otherLabelController = TextEditingController(
      text: (init != null && init.tag == 'others') ? init.label : '',
    );
    _line1Controller = TextEditingController(text: init?.line1 ?? '');
    _line2Controller = TextEditingController(text: init?.line2 ?? '');
    _landmarkController = TextEditingController(text: init?.landmark ?? '');
    _cityController = TextEditingController(text: init?.city ?? '');
    _stateController = TextEditingController(text: init?.state ?? '');
    _pincodeController = TextEditingController(text: init?.pincode ?? '');
    _receiverNameController =
        TextEditingController(text: init?.receiverName ?? '');
    _phoneController = TextEditingController(text: init?.phone ?? '');
    _isDefault = init?.isDefault ?? false;
  }

  @override
  void dispose() {
    _otherLabelController.dispose();
    _line1Controller.dispose();
    _line2Controller.dispose();
    _landmarkController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _receiverNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final String label = _saveAs == 'home'
        ? 'Home'
        : _saveAs == 'work'
            ? 'Work'
            : (_otherLabelController.text.trim().isNotEmpty
                ? _otherLabelController.text.trim()
                : 'Other');

    Navigator.pop(
      context,
      CustomerAddress(
        id: widget.initial?.id ?? '',
        label: label,
        line1: _line1Controller.text.trim(),
        line2: _line2Controller.text.trim(),
        landmark: _landmarkController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        pincode: _pincodeController.text.trim(),
        receiverName: _receiverNameController.text.trim(),
        phone: _phoneController.text.trim(),
        isDefault: _isDefault,
        tag: _saveAs,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.65,
        maxChildSize: 0.95,
        builder: (_, scrollController) {
          return Form(
            key: _formKey,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          isEdit
                              ? 'Edit Address Details'
                              : 'Add Address Details',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          LucideIcons.x,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: Colors.white.withValues(alpha: 0.10)),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(18),
                    children: [
                      const Text(
                        'SAVE ADDRESS AS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: Color(0xFFA3A3A3),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        children: [
                          for (final opt in const [
                            ('home', 'Home', LucideIcons.home),
                            ('work', 'Work', LucideIcons.briefcase),
                            ('others', 'Others', LucideIcons.mapPin),
                          ])
                            ChoiceChip(
                              selected: _saveAs == opt.$1,
                              onSelected: (_) =>
                                  setState(() => _saveAs = opt.$1),
                              avatar: Icon(
                                opt.$3,
                                size: 15,
                                color: _saveAs == opt.$1
                                    ? AppColors.primary
                                    : const Color(0xFFA3A3A3),
                              ),
                              label: Text(
                                opt.$2,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: _saveAs == opt.$1
                                      ? AppColors.primary
                                      : const Color(0xFFA3A3A3),
                                ),
                              ),
                              backgroundColor: const Color(0xFF1A1A1D),
                              selectedColor:
                                  AppColors.primary.withValues(alpha: 0.15),
                              side: BorderSide(
                                color: _saveAs == opt.$1
                                    ? AppColors.primary
                                    : Colors.white.withValues(alpha: 0.10),
                              ),
                              showCheckmark: false,
                            ),
                        ],
                      ),
                      if (_saveAs == 'others') ...[
                        const SizedBox(height: 14),
                        _AddressInputField(
                          label: 'Custom Label',
                          hint: 'e.g. Studio, Hostel, Friend\'s house',
                          controller: _otherLabelController,
                        ),
                      ],
                      const SizedBox(height: 14),
                      _AddressInputField(
                        label: 'Complete Address *',
                        hint: 'House / Flat / Floor / Block No.',
                        controller: _line1Controller,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Complete address is required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      _AddressInputField(
                        label: 'Building / Area',
                        hint: 'Apartment or street name',
                        controller: _line2Controller,
                      ),
                      const SizedBox(height: 12),
                      _AddressInputField(
                        label: 'Landmark',
                        hint: 'Nearby landmark',
                        controller: _landmarkController,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _AddressInputField(
                              label: 'City *',
                              hint: 'City',
                              controller: _cityController,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Required'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _AddressInputField(
                              label: 'Pincode *',
                              hint: '6-digit',
                              controller: _pincodeController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              validator: (v) {
                                final s = (v ?? '').trim();
                                if (!RegExp(r'^\d{6}$').hasMatch(s)) {
                                  return 'Enter 6 digits';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _AddressInputField(
                        label: 'State *',
                        hint: 'State',
                        controller: _stateController,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'State is required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _AddressInputField(
                              label: 'Receiver Name',
                              hint: 'e.g. Rohan Verma',
                              controller: _receiverNameController,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _AddressInputField(
                              label: 'Receiver Phone',
                              hint: '10-digit number',
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      CheckboxListTile(
                        value: _isDefault,
                        onChanged: (v) =>
                            setState(() => _isDefault = v ?? false),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        activeColor: AppColors.primary,
                        title: const Text(
                          'Set as default delivery address',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFD4D4D4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.10),
                      ),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          isEdit ? 'Save Changes' : 'Save Address',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AddressInputField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;

  const _AddressInputField({
    required this.label,
    required this.hint,
    required this.controller,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFFD4D4D4),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          style: const TextStyle(fontSize: 13.5, color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF737373), fontSize: 12.5),
            filled: true,
            fillColor: const Color(0xFF1A1A1D),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}

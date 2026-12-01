import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/banner_slide.dart';
import '../providers/auth_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/common/shopfront_app_bar.dart';
import '../widgets/common/shopfront_bottom_nav.dart';
import '../widgets/common/shopfront_footer.dart';
import 'login_screen.dart';
import 'search_screen.dart';

/// My Profile screen mirroring `banna-sprays/app/account/page.tsx` (`profileFormPanel`).
class ProfileScreen extends StatefulWidget {
  final ApiClient? apiClient;
  final bool? isAuthenticatedOverride;
  final UserModel? userOverride;

  const ProfileScreen({
    super.key,
    this.apiClient,
    this.isAuthenticatedOverride,
    this.userOverride,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const String _newsletterKey = 'banna_newsletter_optin';

  late final ApiClient _apiClient;
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool _isEditingPersonal = false;
  bool _isEditingEmail = false;
  bool _showPhoneInfo = false;
  bool _savingPersonal = false;
  bool _savingEmail = false;
  bool _newsletterEnabled = true;
  bool _syncedFromServer = false;
  String _loadedUserKey = '';

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient ?? ApiClient();
    _loadNewsletterPreference();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = _resolveUser(listen: false);
    final key = '${user?.id}|${user?.name}|${user?.email}|${user?.phone}';
    if (_loadedUserKey != key) {
      _loadedUserKey = key;
      if (!_isEditingPersonal) {
        _syncNameFields(user?.name);
      }
      if (!_isEditingEmail) {
        _emailController.text = user?.email ?? '';
      }
      _phoneController.text =
          (user?.phone ?? '').replaceFirst('+91', '').trim();
    }

    if (!_syncedFromServer && _resolveIsAuthenticated(listen: false)) {
      _syncedFromServer = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fetchServerProfile();
      });
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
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

  void _syncNameFields(String? fullName) {
    final parts = (fullName ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    _firstNameController.text = parts.isNotEmpty ? parts.first : '';
    _lastNameController.text =
        parts.length > 1 ? parts.sublist(1).join(' ') : '';
  }

  Future<void> _loadNewsletterPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getBool(_newsletterKey);
      if (saved != null && mounted) {
        setState(() => _newsletterEnabled = saved);
      }
    } catch (_) {}
  }

  Future<void> _fetchServerProfile() async {
    try {
      final res = await _apiClient.get('/web/profile/me');
      if (!mounted || res is! Map) return;
      final fetched = UserModel.fromJson(Map<String, dynamic>.from(res));
      if (fetched.id.isEmpty && fetched.phone.isEmpty) return;

      final auth = _maybeAuth(listen: false);
      if (auth != null) {
        await auth.updateLocalUser(fetched);
      }
      if (!mounted) return;
      setState(() {
        if (!_isEditingPersonal) _syncNameFields(fetched.name);
        if (!_isEditingEmail) _emailController.text = fetched.email ?? '';
        _phoneController.text = fetched.phone.replaceFirst('+91', '').trim();
      });
    } catch (_) {
      // Keep cached user profile quietly if offline.
    }
  }

  Future<void> _savePersonalInfo() async {
    final user = _resolveUser(listen: false);
    final fullName =
        '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'
            .trim();
    if (fullName.isEmpty) {
      _showToast('Please enter your name', isError: true);
      return;
    }

    setState(() => _savingPersonal = true);
    try {
      final res = await _apiClient.put('/web/profile/me', {
        'name': fullName,
        'email': (user?.email?.isNotEmpty == true)
            ? user!.email
            : (_emailController.text.trim().isNotEmpty
                ? _emailController.text.trim()
                : null),
      });

      final customerJson =
          (res is Map && res['customer'] is Map) ? res['customer'] as Map : null;
      final updatedName = customerJson?['name']?.toString() ?? fullName;

      final auth = _maybeAuth(listen: false);
      if (auth != null && user != null) {
        await auth.updateLocalUser(
          UserModel(
            id: user.id,
            name: updatedName,
            phone: user.phone,
            email: customerJson?['email']?.toString() ?? user.email,
          ),
        );
      }

      if (!mounted) return;
      setState(() {
        _syncNameFields(updatedName);
        _isEditingPersonal = false;
      });
      _showToast('Personal info updated successfully');
    } catch (e) {
      if (!mounted) return;
      _showToast(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _savingPersonal = false);
    }
  }

  Future<void> _saveEmail() async {
    final user = _resolveUser(listen: false);
    final cleanEmail = _emailController.text.trim();
    if (cleanEmail.isEmpty ||
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(cleanEmail)) {
      _showToast('Please enter a valid email address', isError: true);
      return;
    }

    setState(() => _savingEmail = true);
    try {
      final fallbackName = (user?.name?.trim().isNotEmpty == true)
          ? user!.name!
          : '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'
              .trim();
      final res = await _apiClient.put('/web/profile/me', {
        'name': fallbackName.isNotEmpty ? fallbackName : 'Banna Customer',
        'email': cleanEmail,
      });

      final customerJson =
          (res is Map && res['customer'] is Map) ? res['customer'] as Map : null;
      final updatedEmail = customerJson?['email']?.toString() ?? cleanEmail;

      final auth = _maybeAuth(listen: false);
      if (auth != null && user != null) {
        await auth.updateLocalUser(
          UserModel(
            id: user.id,
            name: customerJson?['name']?.toString() ?? user.name,
            phone: user.phone,
            email: updatedEmail,
          ),
        );
      }

      if (!mounted) return;
      setState(() {
        _emailController.text = updatedEmail;
        _isEditingEmail = false;
      });
      _showToast('Email address updated successfully');
    } catch (e) {
      if (!mounted) return;
      _showToast(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _savingEmail = false);
    }
  }

  Future<void> _toggleNewsletter(bool nextVal) async {
    setState(() => _newsletterEnabled = nextVal);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_newsletterKey, nextVal);
    } catch (_) {}
    if (!mounted) return;
    _showToast(
      nextVal
          ? 'Notifications & offers enabled'
          : 'Notifications & offers disabled',
    );
  }

  Future<void> _openDeleteAccountDialog() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0D0D0D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _DeleteAccountSheet(
        apiClient: _apiClient,
        onDeleted: () async {
          try {
            await _maybeAuth(listen: false)?.logout();
          } catch (_) {}
          try {
            if (mounted) {
              await Provider.of<WishlistProvider>(context, listen: false)
                  .clear();
            }
          } catch (_) {}
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Your account has been permanently deleted.'),
              backgroundColor: AppColors.surfaceElevated,
            ),
          );
          Navigator.of(context).popUntil((r) => r.isFirst);
        },
      ),
    );
  }

  void _showToast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? const Color(0xFFB91C1C) : AppColors.surfaceElevated,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAuth = _resolveIsAuthenticated(listen: true);
    final user = _resolveUser(listen: true);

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
              onRefresh: _fetchServerProfile,
              color: AppColors.primary,
              backgroundColor: AppColors.surface,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MY ACCOUNT',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.3,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'My Profile',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF121212),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Personal Information
                          _SectionEditHeader(
                            title: 'Personal Information',
                            isEditing: _isEditingPersonal,
                            isSaving: _savingPersonal,
                            onEdit: () =>
                                setState(() => _isEditingPersonal = true),
                            onCancel: () {
                              setState(() {
                                _syncNameFields(user?.name);
                                _isEditingPersonal = false;
                              });
                            },
                            onSave: _savePersonalInfo,
                          ),
                          const SizedBox(height: 14),
                          _LabeledDarkField(
                            label: 'First Name',
                            hint: 'First Name',
                            controller: _firstNameController,
                            enabled: _isEditingPersonal && !_savingPersonal,
                          ),
                          const SizedBox(height: 12),
                          _LabeledDarkField(
                            label: 'Last Name',
                            hint: 'Last Name',
                            controller: _lastNameController,
                            enabled: _isEditingPersonal && !_savingPersonal,
                          ),

                          _divider(),

                          // 2. Email Address
                          _SectionEditHeader(
                            title: 'Email Address',
                            isEditing: _isEditingEmail,
                            isSaving: _savingEmail,
                            onEdit: () =>
                                setState(() => _isEditingEmail = true),
                            onCancel: () {
                              setState(() {
                                _emailController.text = user?.email ?? '';
                                _isEditingEmail = false;
                              });
                            },
                            onSave: _saveEmail,
                          ),
                          const SizedBox(height: 14),
                          _LabeledDarkField(
                            label: 'Email Address',
                            hint: 'Enter your email address',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            enabled: _isEditingEmail && !_savingEmail,
                          ),

                          _divider(),

                          // 3. Mobile Number
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Mobile Number',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              InkWell(
                                onTap: () => setState(
                                  () => _showPhoneInfo = !_showPhoneInfo,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        LucideIcons.edit3,
                                        size: 14,
                                        color: Color(0xFF34D399),
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        'Edit',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF34D399),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            height: 46,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.03),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.10),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Text(
                                  '+91',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFA3A3A3),
                                  ),
                                ),
                                Container(
                                  height: 18,
                                  width: 1,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  color: Colors.white.withValues(alpha: 0.10),
                                ),
                                Expanded(
                                  child: Text(
                                    _phoneController.text.isEmpty
                                        ? 'Not linked'
                                        : _phoneController.text,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontFamily: 'monospace',
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF10B981)
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFF10B981)
                                          .withValues(alpha: 0.25),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        LucideIcons.check,
                                        size: 12,
                                        color: Color(0xFF34D399),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Verified',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF34D399),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_showPhoneInfo) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.03),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.10),
                                ),
                              ),
                              child: const Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    LucideIcons.helpCircle,
                                    size: 16,
                                    color: Color(0xFF34D399),
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Your mobile number is the primary security identifier for OTP sign-in. To transfer this account to a new mobile number, please contact customer support or sign in with your new number.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFFD4D4D4),
                                        height: 1.45,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          _divider(),

                          // 4. Notifications
                          const Text(
                            'Notifications',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Newsletter',
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(height: 3),
                                    Text(
                                      'Receive newsletters, promotions, and news from Banna',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: Color(0xFFD4D4D4),
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Switch.adaptive(
                                value: _newsletterEnabled,
                                onChanged: _toggleNewsletter,
                                activeTrackColor: Colors.white,
                                activeThumbColor: Colors.black,
                                inactiveTrackColor: const Color(0xFF262626),
                                inactiveThumbColor: const Color(0xFFA3A3A3),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Banna will process your data to send you information about our products and services, promotions, surveys, based on our legitimate interest, and updates from the creators you follow. You can opt out of our notifications at any time with the slider.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFFA3A3A3),
                              height: 1.45,
                            ),
                          ),

                          _divider(),

                          // 5. Delete Account
                          OutlinedButton.icon(
                            onPressed: _openDeleteAccountDialog,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFF87171),
                              backgroundColor: const Color(0xFFEF4444)
                                  .withValues(alpha: 0.10),
                              side: BorderSide(
                                color: const Color(0xFFEF4444)
                                    .withValues(alpha: 0.30),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(LucideIcons.trash2, size: 16),
                            label: const Text(
                              'Delete Account',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const ShopfrontFooter(),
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

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Divider(
        height: 1,
        color: Colors.white.withValues(alpha: 0.10),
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
                LucideIcons.user,
                size: 32,
                color: Color(0xFFA3A3A3),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Sign in to manage your profile',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Update your personal info, email address, and notification preferences.',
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

class _SectionEditHeader extends StatelessWidget {
  final String title;
  final bool isEditing;
  final bool isSaving;
  final VoidCallback onEdit;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  const _SectionEditHeader({
    required this.title,
    required this.isEditing,
    required this.isSaving,
    required this.onEdit,
    required this.onCancel,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        if (!isEditing)
          InkWell(
            onTap: onEdit,
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.edit3,
                    size: 14,
                    color: Color(0xFF34D399),
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Edit',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF34D399),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Row(
            children: [
              TextButton(
                onPressed: isSaving ? null : onCancel,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFA3A3A3),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 6),
              ElevatedButton(
                onPressed: isSaving ? null : onSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF059669),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  isSaving ? 'Saving...' : 'Save',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _LabeledDarkField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool enabled;
  final TextInputType? keyboardType;

  const _LabeledDarkField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.enabled,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFFD4D4D4),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF737373), fontSize: 13),
            filled: true,
            fillColor: enabled
                ? const Color(0xFF171717)
                : Colors.white.withValues(alpha: 0.03),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: const Color(0xFF10B981).withValues(alpha: 0.5),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF10B981)),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DeleteAccountSheet extends StatefulWidget {
  final ApiClient apiClient;
  final Future<void> Function() onDeleted;

  const _DeleteAccountSheet({
    required this.apiClient,
    required this.onDeleted,
  });

  @override
  State<_DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends State<_DeleteAccountSheet> {
  final TextEditingController _reasonController = TextEditingController();
  bool _check1 = false;
  bool _check2 = false;
  bool _check3 = false;
  bool _deleting = false;
  String? _error;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  bool get _allChecked => _check1 && _check2 && _check3;

  Future<void> _confirmDelete() async {
    if (!_allChecked || _deleting) return;
    setState(() {
      _deleting = true;
      _error = null;
    });
    try {
      final reason = _reasonController.text.trim();
      final endpoint = reason.isNotEmpty
          ? '/web/profile/me?reason=${Uri.encodeComponent(reason)}'
          : '/web/profile/me';
      await widget.apiClient.delete(endpoint);
      if (!mounted) return;
      Navigator.pop(context);
      await widget.onDeleted();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _deleting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.65,
        maxChildSize: 0.95,
        builder: (_, scrollController) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 12, 12),
                child: Row(
                  children: [
                    const Icon(
                      LucideIcons.alertTriangle,
                      size: 18,
                      color: Color(0xFFFBBF24),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Delete Account Request',
                        style: TextStyle(
                          fontSize: 17,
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
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                              const Color(0xFFF59E0B).withValues(alpha: 0.30),
                        ),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Deleting account is a permanent action',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFFBBF24),
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Please be advised that the deletion of your account is a permanent action. Once your account is deleted, you will lose all Banna data including order history, saved addresses, wishlists, and custom palettes. It will no longer be accessible and cannot be restored under any circumstances.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFFFDE68A),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Before proceeding, please ensure that you understand the following:',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...[
                      'There are no pending orders, cancellations, returns, refunds, or active transactions.',
                      'If you hold any coupons, member discounts, or promotional benefits, they will be forfeited immediately.',
                      'You will not be able to access order history, download past invoices, or access saved shipping addresses and wishlists.',
                      'After your account is deleted, if you log in using the same mobile number in the future, a fresh new account will be created.',
                    ].map(
                      (line) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '•  ',
                              style: TextStyle(
                                color: Color(0xFFA3A3A3),
                                fontSize: 12,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                line,
                                style: const TextStyle(
                                  color: Color(0xFFA3A3A3),
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF171717),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                      ),
                      child: Column(
                        children: [
                          CheckboxListTile(
                            value: _check1,
                            onChanged: (v) =>
                                setState(() => _check1 = v ?? false),
                            controlAffinity: ListTileControlAffinity.leading,
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            activeColor: const Color(0xFFEF4444),
                            title: const Text(
                              'I have read and agree to the account deletion terms and conditions.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFFD4D4D4),
                              ),
                            ),
                          ),
                          CheckboxListTile(
                            value: _check2,
                            onChanged: (v) =>
                                setState(() => _check2 = v ?? false),
                            controlAffinity: ListTileControlAffinity.leading,
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            activeColor: const Color(0xFFEF4444),
                            title: const Text(
                              'I acknowledge that I do not have any pending orders, and I am willing to forfeit all saved benefits.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFFD4D4D4),
                              ),
                            ),
                          ),
                          CheckboxListTile(
                            value: _check3,
                            onChanged: (v) =>
                                setState(() => _check3 = v ?? false),
                            controlAffinity: ListTileControlAffinity.leading,
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            activeColor: const Color(0xFFEF4444),
                            title: const Text(
                              'I acknowledge that I will not be able to return, replace, or seek service for any past orders.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFFD4D4D4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      "Please tell us why you're leaving us (optional)",
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFD4D4D4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _reasonController,
                      maxLines: 3,
                      style: const TextStyle(fontSize: 12.5, color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Your feedback will help us improve Banna...',
                        hintStyle: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF737373),
                        ),
                        filled: true,
                        fillColor: const Color(0xFF171717),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.white.withValues(alpha: 0.10),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.white.withValues(alpha: 0.10),
                          ),
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _error!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFF87171),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed:
                              _deleting ? null : () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'KEEP ACCOUNT',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed:
                              (!_allChecked || _deleting) ? null : _confirmDelete,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            disabledBackgroundColor:
                                Colors.white.withValues(alpha: 0.08),
                            foregroundColor: Colors.white,
                            disabledForegroundColor: const Color(0xFF737373),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            _deleting ? 'DELETING...' : 'DELETE ACCOUNT',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

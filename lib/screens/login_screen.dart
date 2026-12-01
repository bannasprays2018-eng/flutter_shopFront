import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/constants.dart';
import '../providers/auth_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/common/shopfront_app_bar.dart';

enum LoginStep { details, otp }

class LoginScreen extends StatefulWidget {
  final bool isSignUp;

  const LoginScreen({super.key, this.isSignUp = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late bool _isSignUpMode;
  LoginStep _step = LoginStep.details;

  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _phoneFocusNode = FocusNode();
  final FocusNode _nameFocusNode = FocusNode();
  final List<TextEditingController> _otpControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  int _resendSeconds = 0;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _isSignUpMode = widget.isSignUp;
    _phoneFocusNode.addListener(() => setState(() {}));
    _nameFocusNode.addListener(() => setState(() {}));
    for (var f in _otpFocusNodes) {
      f.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _phoneFocusNode.dispose();
    _nameFocusNode.dispose();
    _phoneController.dispose();
    _nameController.dispose();
    for (var c in _otpControllers) {
      c.dispose();
    }
    for (var f in _otpFocusNodes) {
      f.dispose();
    }
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    setState(() => _resendSeconds = 30);
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds <= 0) {
        timer.cancel();
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  bool get _isDetailsValid {
    final phone = _phoneController.text.trim();
    final isPhoneValid = phone.length == 10 && RegExp(r'^[6-9]').hasMatch(phone);
    if (_isSignUpMode) {
      return isPhoneValid && _nameController.text.trim().length > 1;
    }
    return isPhoneValid;
  }

  bool get _isOtpValid {
    return _otpControllers.every((c) => c.text.isNotEmpty);
  }

  Future<void> _handleSendOtp() async {
    if (!_isDetailsValid) return;

    final phone = _phoneController.text.trim();
    final auth = context.read<AuthProvider>();
    final success = await auth.requestOtp(phone);

    if (success && mounted) {
      setState(() => _step = LoginStep.otp);
      _startResendTimer();
      _otpFocusNodes[0].requestFocus();

      if (auth.demoOtp != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Demo OTP: ${auth.demoOtp} (Click to auto-fill)'),
            backgroundColor: const Color(0xFFC2410C),
            duration: const Duration(seconds: 6),
          ),
        );
      }
    }
  }

  Future<void> _handleVerifyOtp() async {
    if (!_isOtpValid) return;

    final code = _otpControllers.map((c) => c.text).join();
    final phone = _phoneController.text.trim();
    final auth = context.read<AuthProvider>();
    final success = await auth.verifyOtp(phone, code);

    if (success && mounted) {
      try {
        await context.read<WishlistProvider>().mergeGuestWishlistToAccount();
      } catch (_) {}
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Signed in successfully!'),
          backgroundColor: AppColors.discountGreen,
        ),
      );
      Navigator.pop(context);
    }
  }

  // 1. Details Step: Phone & Name Input
  Widget _buildDetailsView(AuthProvider auth) {
    final isPhoneFocused = _phoneFocusNode.hasFocus;
    final phoneText = _phoneController.text.trim();
    final hasPhoneError = phoneText.isNotEmpty && !RegExp(r'^[6-9]').hasMatch(phoneText);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title: SIGNUP OR LOGIN
        Text(
          _isSignUpMode ? 'CREATE AN ACCOUNT' : 'SIGNUP OR LOGIN',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 24),

        // Full Name Field (in SignUp mode)
        if (_isSignUpMode) ...[
          Builder(
            builder: (context) {
              final isNameFocused = _nameFocusNode.hasFocus;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isNameFocused ? const Color(0xFFEA580C) : const Color(0xFF27272A),
                        width: isNameFocused ? 1.5 : 1.2,
                      ),
                      boxShadow: isNameFocused
                          ? [
                              BoxShadow(
                                color: const Color(0xFFEA580C).withValues(alpha: 0.25),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Center(
                      child: TextField(
                        controller: _nameController,
                        focusNode: _nameFocusNode,
                        cursorColor: const Color(0xFFEA580C),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Enter your full name',
                          hintStyle: TextStyle(
                            color: Color(0xFFA1A1AA),
                            fontSize: 14,
                            fontWeight: FontWeight.normal,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    top: -8,
                    child: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Full Name *',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isNameFocused ? const Color(0xFFEA580C) : const Color(0xFF27272A),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
        ],

        // Mobile Number Box with Notched Label (Matching Exact Screenshot & Focus Effect)
        Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: hasPhoneError
                      ? const Color(0xFFDC2626)
                      : (isPhoneFocused ? const Color(0xFFEA580C) : const Color(0xFF27272A)),
                  width: (isPhoneFocused || hasPhoneError) ? 1.5 : 1.2,
                ),
                boxShadow: isPhoneFocused
                    ? [
                        BoxShadow(
                          color: (hasPhoneError ? const Color(0xFFDC2626) : const Color(0xFFEA580C)).withValues(alpha: 0.25),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  const Text(
                    '+91',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    '|',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFFD4D4D8),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _phoneController,
                      focusNode: _phoneFocusNode,
                      cursorColor: const Color(0xFFEA580C),
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      decoration: const InputDecoration(
                        hintText: 'Enter 10-digit number',
                        hintStyle: TextStyle(
                          color: Color(0xFFA1A1AA),
                          fontSize: 14,
                          fontWeight: FontWeight.normal,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 10,
              top: -8,
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Mobile *',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: hasPhoneError
                        ? const Color(0xFFDC2626)
                        : (isPhoneFocused ? const Color(0xFFEA580C) : const Color(0xFF27272A)),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (hasPhoneError) ...[
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Text(
              'Mobile number must start with 6, 7, 8, or 9',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFFD97706),
              ),
            ),
          ),
        ],

        // Terms of Use & Privacy Policy
        const SizedBox(height: 16),
        RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 12.5,
              color: Color(0xFF374151),
              height: 1.35,
            ),
            children: [
              TextSpan(text: 'By continuing, I agree to the '),
              TextSpan(
                text: 'Terms of Use',
                style: TextStyle(
                  color: Color(0xFFC2410C),
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
              ),
              TextSpan(text: ' and '),
              TextSpan(
                text: 'Privacy Policy',
                style: TextStyle(
                  color: Color(0xFFC2410C),
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
              ),
            ],
          ),
        ),

        if (auth.errorMessage != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFCA5A5)),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.alertCircle, size: 14, color: Color(0xFFDC2626)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    auth.errorMessage!,
                    style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626)),
                  ),
                ),
              ],
            ),
          ),
        ],

        // CONTINUE CTA Button
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: (_isDetailsValid && !auth.isLoading) ? _handleSendOtp : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _isDetailsValid ? Colors.black : const Color(0xFFEAEAEA),
              foregroundColor: _isDetailsValid ? Colors.white : const Color(0xFF9E9E9E),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              disabledBackgroundColor: const Color(0xFFEAEAEA),
              disabledForegroundColor: const Color(0xFF9E9E9E),
            ),
            child: auth.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Text(
                    'CONTINUE',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
          ),
        ),

        // Bottom Switch Link: New to Banna? Create an account / Sign In
        const SizedBox(height: 28),
        Center(
          child: InkWell(
            onTap: () {
              setState(() {
                _isSignUpMode = !_isSignUpMode;
              });
            },
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 12.5, color: Color(0xFF4B5563)),
                children: [
                  TextSpan(
                    text: _isSignUpMode ? 'Already have an account? ' : 'New to Banna? ',
                  ),
                  TextSpan(
                    text: _isSignUpMode ? 'Sign in' : 'Create an account',
                    style: const TextStyle(
                      color: Color(0xFFC2410C),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // 2. OTP Step: 6 Digits Verification
  Widget _buildOtpView(AuthProvider auth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Change number back button
        InkWell(
          onTap: () => setState(() => _step = LoginStep.details),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.arrowLeft, size: 14, color: Color(0xFF4B5563)),
                SizedBox(width: 6),
                Text(
                  'Change mobile number',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B5563),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        const Text(
          'ENTER OTP',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 4),
        RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF4B5563)),
            children: [
              const TextSpan(text: 'Sent to '),
              TextSpan(
                text: '+91 ${_phoneController.text.trim()}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
              ),
            ],
          ),
        ),

        // Demo OTP auto-fill banner
        if (auth.demoOtp != null) ...[
          const SizedBox(height: 14),
          InkWell(
            onTap: () {
              final chars = auth.demoOtp!.split('');
              for (int i = 0; i < chars.length && i < 6; i++) {
                _otpControllers[i].text = chars[i];
              }
              _handleVerifyOtp();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFED7AA)),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.key, size: 14, color: Color(0xFFC2410C)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Demo Mode: Click to use code ${auth.demoOtp}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFC2410C),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],

        const SizedBox(height: 24),

        // 6 OTP Digit Boxes
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(6, (idx) {
            final isDigitFocused = _otpFocusNodes[idx].hasFocus;
            final hasDigit = _otpControllers[idx].text.isNotEmpty;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 45,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                boxShadow: isDigitFocused
                    ? [
                        BoxShadow(
                          color: const Color(0xFFEA580C).withValues(alpha: 0.25),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: TextField(
                controller: _otpControllers[idx],
                focusNode: _otpFocusNodes[idx],
                cursorColor: const Color(0xFFEA580C),
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(1),
                ],
                decoration: InputDecoration(
                  filled: true,
                  fillColor: hasDigit
                      ? const Color(0xFFFFF7ED)
                      : Colors.white,
                  contentPadding: EdgeInsets.zero,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: hasDigit
                          ? const Color(0xFFEA580C)
                          : const Color(0xFFD4D4D8),
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFEA580C), width: 1.8),
                  ),
                ),
                onChanged: (val) {
                  if (val.isNotEmpty && idx < 5) {
                    _otpFocusNodes[idx + 1].requestFocus();
                  } else if (val.isEmpty && idx > 0) {
                    _otpFocusNodes[idx - 1].requestFocus();
                  }
                  setState(() {});
                  if (_isOtpValid) {
                    _handleVerifyOtp();
                  }
                },
              ),
            );
          }),
        ),

        // Resend Timer
        const SizedBox(height: 20),
        Center(
          child: _resendSeconds > 0
              ? RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
                    children: [
                      const TextSpan(text: 'Resend OTP in '),
                      TextSpan(
                        text: '${_resendSeconds}s',
                        style: const TextStyle(
                          color: Color(0xFFEA580C),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              : TextButton(
                  onPressed: auth.isLoading ? null : _handleSendOtp,
                  child: const Text(
                    'Resend OTP',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFC2410C),
                    ),
                  ),
                ),
        ),

        if (auth.errorMessage != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFCA5A5)),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.alertCircle, size: 14, color: Color(0xFFDC2626)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    auth.errorMessage!,
                    style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626)),
                  ),
                ),
              ],
            ),
          ),
        ],

        // VERIFY & CONTINUE Button
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: (_isOtpValid && !auth.isLoading) ? _handleVerifyOtp : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _isOtpValid ? Colors.black : const Color(0xFFEAEAEA),
              foregroundColor: _isOtpValid ? Colors.white : const Color(0xFF9E9E9E),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              disabledBackgroundColor: const Color(0xFFEAEAEA),
              disabledForegroundColor: const Color(0xFF9E9E9E),
            ),
            child: auth.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Text(
                    'VERIFY & CONTINUE',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
          ),
        ),

        const SizedBox(height: 20),
        const Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.shieldCheck, size: 14, color: Color(0xFF6B7280)),
              SizedBox(width: 6),
              Text(
                'Your number is safe with us',
                style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const ShopfrontAppBar(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    // 1. Top Graphic Lifestyle Banner with Gradient & Overlay Logo
                    SizedBox(
                      width: double.infinity,
                      height: 240,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/login.webp',
                            fit: BoxFit.cover,
                            alignment: Alignment.center,
                          ),
                          // Dark gradient overlay at bottom
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.35),
                                  Colors.black.withValues(alpha: 0.85),
                                ],
                              ),
                            ),
                          ),
                          // Overlay Logo and Orange Subtitle
                          Positioned(
                            left: 20,
                            bottom: 16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Image.asset(
                                  'assets/banna_logo_white.png',
                                  height: 26,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Instant handy spray paint',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFEA580C),
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 2. White Bottom Content Sheet (Fills all remaining height)
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        color: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
                        child: _step == LoginStep.details
                            ? _buildDetailsView(auth)
                            : _buildOtpView(auth),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

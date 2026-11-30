import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/constants.dart';
import 'banna_logo.dart';

class ShopfrontFooter extends StatefulWidget {
  const ShopfrontFooter({super.key});

  @override
  State<ShopfrontFooter> createState() => _ShopfrontFooterState();
}

class _ShopfrontFooterState extends State<ShopfrontFooter> {
  final TextEditingController _emailController = TextEditingController();
  bool _subscribed = false;

  static const List<Map<String, dynamic>> _columns = [
    {
      'heading': 'SHOP BY NEED',
      'links': [
        'Fix a Car Scratch',
        'Paint My Bike',
        'Restore Wood',
        'Protect Metal',
      ],
    },
    {
      'heading': 'GRAFFITI',
      'links': [
        'Shop All',
        'Shade Card',
        'Spray Lab',
        'Collections',
        'Accessories',
      ],
    },
    {
      'heading': 'DISCOVER',
      'links': [
        'DIY Spray Paints',
        'AI Color Match',
        'Project Kits',
        'Spray Lab™ (Virtual Trial)',
      ],
    },
    {
      'heading': 'SUPPORT',
      'links': [
        'Track Order',
        'Help & WhatsApp',
        'Shipping',
        'Returns',
        'FAQ',
      ],
    },
  ];

  static const List<String> _paymentBadges = [
    'UPI',
    'VISA',
    'Mastercard',
    'RuPay',
    'NetBanking',
    'COD',
  ];

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleSubscribe() {
    final val = _emailController.text.trim();
    if (val.isEmpty || !val.contains('@')) return;
    setState(() => _subscribed = true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0C),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Newsletter Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0E0E11),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Get 10% off your first order',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.4,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Join the Banna list for new shades, drops, project guides and exclusive offers.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.45,
                          color: Color(0xFFA3A3A3),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_subscribed)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF10B981).withValues(alpha: 0.30),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(LucideIcons.check, size: 16, color: Color(0xFF34D399)),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  "You're in! Check your inbox for your 10% discount code.",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF34D399),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(fontSize: 13, color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Enter your email address',
                            hintStyle: const TextStyle(color: Color(0xFF737373), fontSize: 13),
                            filled: true,
                            fillColor: const Color(0xFF171717),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.primary),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: _handleSubscribe,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            icon: const Icon(LucideIcons.send, size: 15),
                            label: const Text(
                              'SUBSCRIBE',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // 2. Brand + Contact + Socials
                const BannaLogo(height: 26),
                const SizedBox(height: 12),
                const Text(
                  "India's spray brand for people who Create, Restore and Protect. The right can, every time.",
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: Color(0xFFA3A3A3),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'FOR QUERIES AND HELP',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.3,
                    color: Color(0xFF737373),
                  ),
                ),
                const SizedBox(height: 8),
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.mail, size: 15, color: Color(0xFFA3A3A3)),
                    SizedBox(width: 8),
                    Text(
                      'info@bannasprays.com',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFE5E5E5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'STAY CONNECTED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.3,
                    color: Color(0xFF737373),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _SocialButton(icon: LucideIcons.facebook),
                    const SizedBox(width: 10),
                    _SocialButton(icon: LucideIcons.youtube),
                    const SizedBox(width: 10),
                    _SocialButton(icon: LucideIcons.instagram),
                  ],
                ),
                const SizedBox(height: 28),

                // 3. 2-Column Links Grid (matches website mobile grid-cols-2)
                for (int row = 0; row < _columns.length; row += 2) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _FooterLinkColumn(col: _columns[row])),
                      const SizedBox(width: 16),
                      Expanded(child: _FooterLinkColumn(col: _columns[row + 1])),
                    ],
                  ),
                  if (row + 2 < _columns.length) const SizedBox(height: 24),
                ],
                const SizedBox(height: 28),

                // 4. Payments & Security
                Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _paymentBadges
                      .map(
                        (label) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF141416),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                          ),
                          child: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFD4D4D4),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    Icon(LucideIcons.lock, size: 14, color: AppColors.discountGreen),
                    SizedBox(width: 6),
                    Text(
                      '100% secured payments',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFA3A3A3),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 5. Legal
                Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
                const SizedBox(height: 16),
                Text(
                  '© ${DateTime.now().year} Banna Sprays. All rights reserved.',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF737373),
                  ),
                ),
                const SizedBox(height: 10),
                const Wrap(
                  spacing: 18,
                  children: [
                    Text('About', style: TextStyle(fontSize: 11, color: Color(0xFFA3A3A3))),
                    Text('Contact', style: TextStyle(fontSize: 11, color: Color(0xFFA3A3A3))),
                    Text('Privacy', style: TextStyle(fontSize: 11, color: Color(0xFFA3A3A3))),
                    Text('Terms', style: TextStyle(fontSize: 11, color: Color(0xFFA3A3A3))),
                  ],
                ),
                const SizedBox(height: 22),
              ],
            ),
          ),

          // 6. Edge-to-edge Wordmark Footer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 18),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'BANNA SPRAYS',
                style: TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -2,
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final IconData icon;

  const _SocialButton({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF141416),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Center(
        child: Icon(icon, size: 16, color: const Color(0xFFE5E5E5)),
      ),
    );
  }
}

class _FooterLinkColumn extends StatelessWidget {
  final Map<String, dynamic> col;

  const _FooterLinkColumn({required this.col});

  @override
  Widget build(BuildContext context) {
    final List<String> links = List<String>.from(col['links'] as List);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          col['heading'] as String,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.3,
            color: Color(0xFF737373),
          ),
        ),
        const SizedBox(height: 12),
        for (final label in links) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFFA3A3A3),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

import 'dart:ui';
import 'package:flutter/material.dart';
import '../../models/partner_model.dart';
import '../../state/bloom_state.dart';
import 'act_pairing_code.dart';
import 'act_enter_code.dart';
import 'act_partner_dashboard.dart';
import 'act_waiting_for_partner.dart';
import 'package:provider/provider.dart';

class PartnerModeScreen extends StatefulWidget {
  const PartnerModeScreen({Key? key}) : super(key: key);

  @override
  State<PartnerModeScreen> createState() => _PartnerModeScreenState();
}

class _PartnerModeScreenState extends State<PartnerModeScreen> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onStartPartnerMode() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PairingCodeScreen()),
    );
    setState(() {});
  }

  void _onEnterCode() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EnterCodeScreen()),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return ListenableBuilder(
      listenable: context.read<BloomState>(),
      builder: (context, _) {
        final status = context.read<BloomState>().partnerStatus;

        // Redirect if already paired
        if (status == PartnerStatus.connected) {
          return PartnerDashboardScreen();
        }
        if (status == PartnerStatus.waitingForPartner) {
          return WaitingForPartnerScreen();
        }

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          body: Stack(
            children: [
              // Liquid Background Blobs
              Positioned(top: -100, right: -50, child: _LiquidBlob(size: 300, color1: const Color(0xFFFFB7C5), color2: const Color(0xFFD97FB0))),
              Positioned(top: 200, left: -100, child: _LiquidBlob(size: 250, color1: const Color(0xFFE0C3FC), color2: const Color(0xFF8EC5FC))),

              CustomScrollView(
                controller: _scroll,
                slivers: [
                  // AppBar
                  SliverAppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    pinned: false,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF2D1B14)),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 8),

                          // ─── Hero ───────────────────────────────────────────
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFC5C82), Color(0xFFD97FB0)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFC5C82).withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                )
                              ],
                            ),
                            child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 40),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Partner Mode',
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF2D1B14),
                              letterSpacing: -0.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Sync your rhythm and moments with your partner securely and beautifully.',
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF6B5E59),
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFFEAEAEA)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.phone_iphone_rounded, size: 14, color: Color(0xFFA89B94)),
                                SizedBox(width: 4),
                                Icon(Icons.phone_android_rounded, size: 14, color: Color(0xFFA89B94)),
                                SizedBox(width: 6),
                                Text('Cross-platform sync',
                                    style: TextStyle(fontSize: 12, color: Color(0xFFA89B94), fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 40),

                          // ─── Feature pills ──────────────────────────────────
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            clipBehavior: Clip.none,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const _FeaturePill(icon: Icons.calendar_month_rounded, color: Color(0xFFFC5C82), label: 'Cycle phase'),
                                const SizedBox(width: 12),
                                const _FeaturePill(icon: Icons.mood_rounded, color: Color(0xFF6BCB9B), label: 'Daily moment'),
                                if (context.read<BloomState>().isAdult) ...[
                                  const SizedBox(width: 12),
                                  const _FeaturePill(icon: Icons.favorite_border_rounded, color: Color(0xFF7C3AED), label: 'Sex drive'),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 48),

                          // ─── What partner can see ───────────────────────────
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text('Shared View',
                                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF2D1B14))),
                          ),
                          const SizedBox(height: 24),
                          _DualPhoneMockup(isAdult: context.read<BloomState>().isAdult),
                          const SizedBox(height: 48),

                          // ─── 3 Steps ────────────────────────────────────────
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text('How it works',
                                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF2D1B14))),
                          ),
                          const SizedBox(height: 16),
                          const _StepsCard(),
                          const SizedBox(height: 48),

                          // ─── FAQ ────────────────────────────────────────────
                          _FaqSection(),
                          const SizedBox(height: 140), // space for CTA
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Sticky bottom CTA with Glassmorphism
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ClipRRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: _BottomCta(
                      onStart: _onStartPartnerMode,
                      onEnterCode: _onEnterCode,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Liquid Background Helper
// ─────────────────────────────────────────────────────────────────────────────
class _LiquidBlob extends StatelessWidget {
  final double size;
  final Color color1;
  final Color color2;

  const _LiquidBlob({required this.size, required this.color1, required this.color2});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [color1.withValues(alpha: 0.6), color2.withValues(alpha: 0.1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
        child: Container(color: Colors.transparent),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Feature Pill
// ─────────────────────────────────────────────────────────────────────────────
class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _FeaturePill({required this.icon, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF2D1B14)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Dual Phone Mockup (Your view | Partner's view)
// ─────────────────────────────────────────────────────────────────────────────
class _DualPhoneMockup extends StatelessWidget {
  final bool isAdult;
  const _DualPhoneMockup({required this.isAdult});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return SizedBox(
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Your view phone (behind, left)
          Positioned(
            left: 0,
            top: 24,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _PhoneMock(isDark: false, isAdult: isAdult),
                Positioned(
                  top: -16,
                  left: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10)],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.person_rounded, size: 14, color: Color(0xFFFC5C82)),
                        SizedBox(width: 6),
                        Text('Your view', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFFFC5C82))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Partner's view phone (front, right)
          Positioned(
            right: 0,
            top: 0,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _PhoneMock(isDark: true, isAdult: isAdult),
                Positioned(
                  top: -16,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D1B14),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10)],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.people_rounded, size: 14, color: Color(0xFFE0C3FC)),
                        SizedBox(width: 6),
                        Text("Partner's view", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFFE0C3FC))),
                      ],
                    ),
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

class _PhoneMock extends StatelessWidget {
  final bool isDark;
  final bool isAdult;
  const _PhoneMock({required this.isDark, required this.isAdult});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final w = MediaQuery.of(context).size.width * 0.44;
    return Container(
      width: w,
      height: 270,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2E) : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: isDark ? const Color(0xFF33334D) : Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: isDark ? const Color(0xFF7C3AED).withValues(alpha: 0.15) : const Color(0xFFFC5C82).withValues(alpha: 0.1),
            blurRadius: 24,
            offset: const Offset(0, 12),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: isDark ? _PartnerPhoneContent(isAdult: isAdult) : _MyPhoneContent(),
          ),
        ),
      ),
    );
  }
}

class _MyPhoneContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Period', style: TextStyle(fontSize: 12, color: Color(0xFFD97FB0), fontWeight: FontWeight.w600)),
        const Text('1st Day', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF2D1B14))),
        const Text('Jun 29', style: TextStyle(fontSize: 10, color: Color(0xFFA89B94))),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFC5C82), Color(0xFFD97FB0)]),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.water_drop_rounded, size: 10, color: Colors.white),
              SizedBox(width: 4),
              Text('Period Starts', style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const Spacer(),
        const Text('My moment', style: TextStyle(fontSize: 10, color: Color(0xFFA89B94), fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _MomentChip(icon: Icons.mood_rounded, label: 'Good'),
            _MomentChip(icon: Icons.bedtime_rounded, label: 'Miss you'),
            _MomentChip(icon: Icons.sentiment_dissatisfied_rounded, label: 'Low'),
          ],
        ),
      ],
    );
  }
}

class _MomentChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MomentChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: const Color(0xFFFC5C82)),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 9, color: Color(0xFF2D1B14), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _PartnerPhoneContent extends StatelessWidget {
  final bool isAdult;
  const _PartnerPhoneContent({required this.isAdult});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Joy's cycle", style: TextStyle(fontSize: 10, color: Colors.white54, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        const Text('Period', style: TextStyle(fontSize: 12, color: Color(0xFFE0C3FC), fontWeight: FontWeight.w600)),
        const Text('1st Day', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
        const Text('Ovulation: 14 days left', style: TextStyle(fontSize: 9, color: Colors.white54)),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: const LinearProgressIndicator(
            value: 0.1,
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE0C3FC)),
            minHeight: 6,
          ),
        ),
        const Spacer(),
        Row(
          children: [
            if (isAdult) ...[
              const Expanded(child: _DarkInfoTile(icon: Icons.favorite_rounded, label: 'Sex drive', value: 'Med')),
              const SizedBox(width: 8),
            ],
            const Expanded(child: _DarkInfoTile(icon: Icons.mood_rounded, label: 'Moment', value: 'Good')),
          ],
        ),
        const SizedBox(height: 8),
        const _DarkInfoTile(icon: Icons.child_care_rounded, label: 'Pregnancy chance', value: 'Low'),
      ],
    );
  }
}

class _DarkInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DarkInfoTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 10, color: Colors.white70),
              const SizedBox(width: 4),
              Expanded(child: Text(label, style: const TextStyle(fontSize: 8, color: Colors.white54), overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3 Steps card
// ─────────────────────────────────────────────────────────────────────────────
class _StepsCard extends StatelessWidget {
  const _StepsCard();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final steps = [
      (Icons.key_rounded, const Color(0xFFFC5C82), 'Step 1:', 'Generate a pairing code and send it to your partner.'),
      (Icons.download_rounded, const Color(0xFF7C3AED), 'Step 2:', 'Have your partner download the app and enter the code.'),
      (Icons.favorite_rounded, const Color(0xFF6BCB9B), 'Step 3:', "You're connected—enjoy your journey, together."),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Text(
              'Only 3 steps to connect',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF2D1B14)),
            ),
          ),
          const Divider(height: 1, indent: 20, endIndent: 20, color: Color(0xFFF0F0F0)),
          const SizedBox(height: 8),
          ...steps.map((s) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: s.$2.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(s.$1, color: s.$2, size: 20),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.$3, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: s.$2)),
                          const SizedBox(height: 4),
                          Text(s.$4, style: const TextStyle(fontSize: 13, color: Color(0xFF6B5E59), height: 1.4)),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FAQ Section
// ─────────────────────────────────────────────────────────────────────────────
class _FaqSection extends StatelessWidget {
  final _faqs = const [
    ('How to pair with my partner?',
     'Tap "Start partner mode," generate your pairing code, and share it with your partner. They enter it in the app to connect.'),
    ('How to unpair with my partner?',
     'Go to Partner Mode → tap "Disconnect partner." Your partner will also be notified and disconnected.'),
    ('What data will be shared with my partner?',
     'By default: cycle phase, sex drive, moment, symptoms, and pregnancy chance. You can toggle each off anytime.'),
    ('How can I adjust what my partner can see?',
     'On the pairing code screen, use the "Partner\'s view" toggles to control exactly what data is shared.'),
    ('Can I track both my and my partner\'s cycles?',
     'Your cycle is tracked in your own app. The partner view shows your partner\'s cycle in a read-only summary.'),
    ('How many partners can I link to my account?',
     'Currently one partner per account. Premium users may link additional profiles in future updates.'),
  ];

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Frequently Asked Questions',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF2D1B14))),
        const SizedBox(height: 16),
        ..._faqs.map((faq) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEAEAEA)),
            ),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                title: Text(
                  faq.$1,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF2D1B14)),
                ),
                iconColor: const Color(0xFF7C3AED),
                collapsedIconColor: const Color(0xFFA89B94),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Text(faq.$2, style: const TextStyle(fontSize: 13, color: Color(0xFF6B5E59), height: 1.5)),
                ],
              ),
            ),
          ),
        )),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bottom CTA
// ─────────────────────────────────────────────────────────────────────────────
class _BottomCta extends StatelessWidget {
  final VoidCallback onStart;
  final VoidCallback onEnterCode;
  const _BottomCta({required this.onStart, required this.onEnterCode});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.5), width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onStart,
            child: Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFC5C82), Color(0xFFD97FB0)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFC5C82).withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  )
                ],
              ),
              alignment: Alignment.center,
              child: const Text('Start partner mode (2 min)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onEnterCode,
            child: const Text('Enter code from partner',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7C3AED),
                    decoration: TextDecoration.underline)),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/partner_model.dart';
import '../../state/bloom_state.dart';
import 'act_pairing_code.dart';
import 'act_enter_code.dart';
import 'act_partner_dashboard.dart';
import 'act_waiting_for_partner.dart';

class PartnerModeScreen extends StatefulWidget {
  final BloomState state;
  const PartnerModeScreen({Key? key, required this.state}) : super(key: key);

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
      MaterialPageRoute(builder: (_) => PairingCodeScreen(state: widget.state)),
    );
    setState(() {});
  }

  void _onEnterCode() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EnterCodeScreen(state: widget.state)),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.state.partnerStatus;

    // Redirect if already paired
    if (status == PartnerStatus.connected) {
      return PartnerDashboardScreen(state: widget.state);
    }
    if (status == PartnerStatus.waitingForPartner) {
      return WaitingForPartnerScreen(state: widget.state);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF0ECFF),
      body: Stack(
        children: [
          // Background blobs
          Positioned(top: -60, right: -40, child: _PinkBlob(size: 220)),
          Positioned(top: 80, left: -60, child: _PinkBlob(size: 140, opacity: 0.3)),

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
                title: Text('Partner Mode',
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 16),

                      // ─── Hero ───────────────────────────────────────────
                      Text(
                        'Partner Mode 💕',
                        style: GoogleFonts.outfit(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF2D1B14),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sync your rhythm and moments with your partner.',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          color: const Color(0xFFD97FB0),
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.phone_android, size: 14, color: Color(0xFFA89B94)),
                          const SizedBox(width: 4),
                          Text('Compatible with iPhone & Android',
                              style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFFA89B94))),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // ─── Feature pills ──────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _FeaturePill(emoji: '🔴', label: 'Cycle phase'),
                          const SizedBox(width: 12),
                          _FeaturePill(emoji: '🎮', label: 'Moment'),
                          const SizedBox(width: 12),
                          _FeaturePill(emoji: '💜', label: 'Sex drive'),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // ─── What partner can see ───────────────────────────
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text('What partner can see',
                            style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800, color: const Color(0xFF2D1B14))),
                      ),
                      const SizedBox(height: 16),
                      _DualPhoneMockup(),
                      const SizedBox(height: 32),

                      // ─── 3 Steps ────────────────────────────────────────
                      _StepsCard(),
                      const SizedBox(height: 24),

                      // ─── FAQ ────────────────────────────────────────────
                      _FaqSection(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Sticky bottom CTA
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomCta(
              onStart: _onStartPartnerMode,
              onEnterCode: _onEnterCode,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Feature Pill
// ─────────────────────────────────────────────────────────────────────────────
class _FeaturePill extends StatelessWidget {
  final String emoji;
  final String label;
  const _FeaturePill({required this.emoji, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 6),
          Text(label, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF2D1B14))),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Dual Phone Mockup (Your view | Partner's view)
// ─────────────────────────────────────────────────────────────────────────────
class _DualPhoneMockup extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: Stack(
        children: [
          // Your view phone (behind, left)
          Positioned(
            left: 0,
            top: 24,
            child: Stack(
              children: [
                _PhoneMock(isDark: false),
                Positioned(
                  top: -12,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(color: const Color(0xFFFFB7C5), borderRadius: BorderRadius.circular(20)),
                    child: Text('Your view', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFFD94F4F))),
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
              children: [
                _PhoneMock(isDark: true),
                Positioned(
                  top: -12,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(color: const Color(0xFFD8D0FF), borderRadius: BorderRadius.circular(20)),
                    child: Text("Partner's view", style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF7C3AED))),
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
  const _PhoneMock({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width * 0.45;
    return Container(
      width: w,
      height: 260,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? const Color(0xFF444466) : const Color(0xFFEEE0F0), width: 2),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 16, offset: const Offset(0, 8))],
      ),
      padding: const EdgeInsets.all(12),
      child: isDark ? _PartnerPhoneContent() : _MyPhoneContent(),
    );
  }
}

class _MyPhoneContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Period', style: GoogleFonts.outfit(fontSize: 11, color: const Color(0xFFD97FB0))),
        Text('1st Day', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w900, color: const Color(0xFF2D1B14))),
        Text('Jun 29', style: GoogleFonts.outfit(fontSize: 10, color: const Color(0xFFA89B94))),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: const Color(0xFFFC5C82), borderRadius: BorderRadius.circular(8)),
          child: Text('Period Starts', style: GoogleFonts.outfit(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        const Spacer(),
        Text('My moment', style: GoogleFonts.outfit(fontSize: 9, color: const Color(0xFFA89B94))),
        const SizedBox(height: 4),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: ['😊 Good', '🌙 Miss you', '😰 Feeling low']
              .map((t) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(color: const Color(0xFFFFF0F5), borderRadius: BorderRadius.circular(8)),
                    child: Text(t, style: GoogleFonts.outfit(fontSize: 8, color: const Color(0xFF2D1B14))),
                  ))
              .toList(),
        ),
      ],
    );
  }
}

class _PartnerPhoneContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Joy's cycle", style: GoogleFonts.outfit(fontSize: 10, color: Colors.white60)),
        const SizedBox(height: 4),
        Text('Period', style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFFD97FB0))),
        Text('1st Day', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
        Text('Ovulation: 14 days left', style: GoogleFonts.outfit(fontSize: 9, color: Colors.white54)),
        const SizedBox(height: 10),
        Text('Cycle phase', style: GoogleFonts.outfit(fontSize: 9, color: Colors.white54)),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: 0.1,
            backgroundColor: Colors.white12,
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFC5C82)),
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _DarkInfoTile(label: 'Sex drive', value: 'Medium')),
            const SizedBox(width: 8),
            Expanded(child: _DarkInfoTile(label: 'Moment', value: 'Good')),
          ],
        ),
        const SizedBox(height: 6),
        _DarkInfoTile(label: 'Pregnancy chance', value: 'Low'),
      ],
    );
  }
}

class _DarkInfoTile extends StatelessWidget {
  final String label;
  final String value;
  const _DarkInfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.outfit(fontSize: 8, color: Colors.white54)),
          Text(value, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3 Steps card
// ─────────────────────────────────────────────────────────────────────────────
class _StepsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final steps = [
      ('🔑', 'Step 1:', 'Generate a pairing code and send it to your partner.'),
      ('📱', 'Step 2:', 'Have your partner download the app and enter the code.'),
      ('💞', 'Step 3:', "You're connected—enjoy your journey, together."),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Only 3 steps to connect with your partner',
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF2D1B14)),
              textAlign: TextAlign.center,
            ),
          ),
          ...steps.map((s) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(color: const Color(0xFFEDE8FF), shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: Text(s.$1, style: const TextStyle(fontSize: 22)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.$2, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w800, color: const Color(0xFF7C3AED))),
                          Text(s.$3, style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF2D1B14), height: 1.4)),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FAQ Section
// ─────────────────────────────────────────────────────────────────────────────
class _FaqSection extends StatefulWidget {
  @override
  State<_FaqSection> createState() => _FaqSectionState();
}

class _FaqSectionState extends State<_FaqSection> {
  int? _expanded;

  final _faqs = [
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('FAQ', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800, color: const Color(0xFF2D1B14))),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))],
          ),
          child: Column(
            children: _faqs.asMap().entries.map((e) {
              final i = e.key;
              final faq = e.value;
              final isExpanded = _expanded == i;
              return Column(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _expanded = isExpanded ? null : i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Expanded(child: Text(faq.$1, style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFF2D1B14)))),
                          AnimatedRotation(
                            turns: isExpanded ? 0.25 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: const Icon(Icons.chevron_right_rounded, color: Color(0xFFA89B94)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isExpanded)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: Text(faq.$2, style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFFA89B94), height: 1.5)),
                    ),
                  if (i < _faqs.length - 1)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                ],
              );
            }).toList(),
          ),
        ),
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
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      decoration: BoxDecoration(
        color: const Color(0xFFF0ECFF).withOpacity(0.95),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, -4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onStart,
            child: Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFC5C82), Color(0xFFD97FB0)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: const Color(0xFFFC5C82).withOpacity(0.35), blurRadius: 12, offset: const Offset(0, 6))],
              ),
              alignment: Alignment.center,
              child: Text('Start partner mode (2 min)',
                  style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: onEnterCode,
            child: Text('Enter code from partner',
                style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF7C3AED),
                    decoration: TextDecoration.underline)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Background blob helper
// ─────────────────────────────────────────────────────────────────────────────
class _PinkBlob extends StatelessWidget {
  final double size;
  final double opacity;
  const _PinkBlob({required this.size, this.opacity = 0.45});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [const Color(0xFFFF9BAB), const Color(0xFFFF9BAB).withOpacity(0)],
          ),
        ),
      ),
    );
  }
}

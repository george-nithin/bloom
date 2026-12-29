import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/bloom_theme.dart';
import 'act_legal_documents.dart';

/// Pre-onboarding Data Privacy & Legal Consent gate ("Your body. Your data.").
/// Users must tick all required consent boxes before the Next button activates.
class DataPrivacyConsentScreen extends StatefulWidget {
  final VoidCallback onAccepted;

  const DataPrivacyConsentScreen({super.key, required this.onAccepted});

  @override
  State<DataPrivacyConsentScreen> createState() =>
      _DataPrivacyConsentScreenState();
}

class _DataPrivacyConsentScreenState extends State<DataPrivacyConsentScreen>
    with SingleTickerProviderStateMixin {
  bool _agreeTerms = false;
  bool _agreePrivacy = false;
  bool _agreeHealthData = false;

  late final AnimationController _heroCtrl;
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  bool get _allAgreed => _agreeTerms && _agreePrivacy && _agreeHealthData;

  @override
  void initState() {
    super.initState();
    _heroCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TermsOfUseScreen()),
          );
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
          );
  }

  @override
  void dispose() {
    _heroCtrl.dispose();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  void _acceptAll() {
    HapticFeedback.selectionClick();
    setState(() {
      _agreeTerms = true;
      _agreePrivacy = true;
      _agreeHealthData = true;
    });
  }

  Future<void> _onNext() async {
    if (!_allAgreed) return;
    HapticFeedback.mediumImpact();
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = Supabase.instance.client.auth.currentUser?.id ?? 'local';
      await prefs.setBool('privacy_consent_accepted_$uid', true);
      await prefs.setString('privacy_consent_version_$uid', 'v1');
      await prefs.setString(
        'privacy_consent_timestamp_$uid',
        DateTime.now().toIso8601String(),
      );
    } catch (_) {}
    if (mounted) {
      widget.onAccepted();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFEFF5),
              Color(0xFFFFF8FA),
              Color(0xFFFFFFFF),
            ],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.vertical -
                    36,
              ),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    // ── Privacy Shield Pill ─────────────────────────────
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFFFD6E4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_user_rounded,
                            size: 14,
                            color: BloomColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'PRIVATE & ENCRYPTED',
                            style: GoogleFonts.roboto(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: BloomColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // ── Large Animated Privacy Hero Illustration ────────
                    _AnimatedPrivacyHero(animation: _heroCtrl),

                    const SizedBox(height: 14),

                    // ── Headline ────────────────────────────────────────
                    Text(
                      'Your body. Your data.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.roboto(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: BloomColors.textDark,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        'Your cycle, mood, and health logs belong only to you — protected, encrypted, and never sold.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.roboto(
                          fontSize: 13.5,
                          color: const Color(0xFF6B5E59),
                          height: 1.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // ── Consent Card ────────────────────────────────────
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: _allAgreed
                              ? const Color(0xFFFFB8D2)
                              : const Color(0xFFF3E6EC),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: BloomColors.primary.withValues(alpha: 0.06),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _ConsentCheckboxRow(
                            value: _agreeTerms,
                            onChanged: (v) {
                              HapticFeedback.selectionClick();
                              setState(() => _agreeTerms = v);
                            },
                            label: RichText(
                              text: TextSpan(
                                style: GoogleFonts.roboto(
                                  fontSize: 14,
                                  color: BloomColors.textDark,
                                  height: 1.4,
                                ),
                                children: [
                                  const TextSpan(text: 'I agree to the '),
                                  TextSpan(
                                    text: 'Terms of Use',
                                    recognizer: _termsRecognizer,
                                    style: GoogleFonts.roboto(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: BloomColors.primary,
                                      decoration: TextDecoration.underline,
                                      decorationColor: BloomColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Divider(
                            height: 1,
                            indent: 52,
                            endIndent: 16,
                            color: Color(0xFFF6EDF1),
                          ),
                          _ConsentCheckboxRow(
                            value: _agreePrivacy,
                            onChanged: (v) {
                              HapticFeedback.selectionClick();
                              setState(() => _agreePrivacy = v);
                            },
                            label: RichText(
                              text: TextSpan(
                                style: GoogleFonts.roboto(
                                  fontSize: 14,
                                  color: BloomColors.textDark,
                                  height: 1.4,
                                ),
                                children: [
                                  const TextSpan(text: 'I agree to the '),
                                  TextSpan(
                                    text: 'Privacy Policy',
                                    recognizer: _privacyRecognizer,
                                    style: GoogleFonts.roboto(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: BloomColors.primary,
                                      decoration: TextDecoration.underline,
                                      decorationColor: BloomColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Divider(
                            height: 1,
                            indent: 52,
                            endIndent: 16,
                            color: Color(0xFFF6EDF1),
                          ),
                          _ConsentCheckboxRow(
                            value: _agreeHealthData,
                            onChanged: (v) {
                              HapticFeedback.selectionClick();
                              setState(() => _agreeHealthData = v);
                            },
                            label: Text(
                              'I consent to Bloom processing my health & cycle data to personalize my experience',
                              style: GoogleFonts.roboto(
                                fontSize: 13.5,
                                color: const Color(0xFF4A3D45),
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),
                    const SizedBox(height: 18),

                    // ── Accept All ──────────────────────────────────────
                    if (!_allAgreed)
                      TextButton.icon(
                        onPressed: _acceptAll,
                        icon: const Icon(
                          Icons.done_all_rounded,
                          size: 18,
                          color: BloomColors.primary,
                        ),
                        label: Text(
                          'Accept All',
                          style: GoogleFonts.roboto(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: BloomColors.primary,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 8,
                          ),
                          backgroundColor: const Color(0xFFFFF0F5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),

                    // ── Next CTA ────────────────────────────────────────
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: _allAgreed
                            ? const LinearGradient(
                                colors: [
                                  BloomColors.primary,
                                  Color(0xFFFF6BA6),
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              )
                            : null,
                        color: _allAgreed
                            ? null
                            : BloomColors.primary.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: _allAgreed
                            ? [
                                BoxShadow(
                                  color: BloomColors.primary
                                      .withValues(alpha: 0.32),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ]
                            : null,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: _allAgreed ? _onNext : null,
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Continue',
                                  style: GoogleFonts.roboto(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 19,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated Privacy Hero Illustration
// ─────────────────────────────────────────────────────────────────────────────

class _AnimatedPrivacyHero extends StatelessWidget {
  final Animation<double> animation;

  const _AnimatedPrivacyHero({required this.animation});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 268,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final t = animation.value;
          final angle = t * 2 * math.pi;
          final breathe = 1.0 + 0.035 * math.sin(angle * 2);
          final floatY = 5.0 * math.sin(angle * 2);

          return Stack(
            alignment: Alignment.center,
            children: [
              // Rotating orbital rings & twinkling sparkles
              CustomPaint(
                size: const Size(276, 268),
                painter: _PrivacyAuraPainter(t: t),
              ),

              // Breathing outer glow halo
              Transform.scale(
                scale: breathe,
                child: Container(
                  width: 222,
                  height: 222,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        BloomColors.primary.withValues(alpha: 0.16),
                        const Color(0xFFFFD6E4).withValues(alpha: 0.28),
                        const Color(0x00FFFFFF),
                      ],
                      stops: const [0.0, 0.58, 1.0],
                    ),
                  ),
                ),
              ),

              // Inner crisp white pedestal circle
              Container(
                width: 178,
                height: 178,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.92),
                  boxShadow: [
                    BoxShadow(
                      color: BloomColors.primary.withValues(alpha: 0.12),
                      blurRadius: 28,
                      spreadRadius: 2,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
              ),

              // Main floating woman illustration (larger!)
              Transform.translate(
                offset: Offset(0, floatY),
                child: Transform.scale(
                  scale: 1.0 + 0.02 * math.sin(angle * 2),
                  child: Image.asset(
                    'assets/images/woman_flat.webp',
                    height: 214,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              // Floating animated badges (out of phase bobbing)
              Positioned(
                left: 14,
                top: 26 + 7 * math.sin(angle * 2 + 0.4),
                child: _FloatingBadge(
                  icon: Icons.calendar_month_rounded,
                  color: BloomColors.primary,
                  label: 'Cycle',
                  scale: 1.0 + 0.04 * math.sin(angle * 2),
                ),
              ),
              Positioned(
                right: 12,
                top: 34 + 8 * math.sin(angle * 2 + 1.8),
                child: _FloatingBadge(
                  icon: Icons.shield_rounded,
                  color: const Color(0xFF1E9E79),
                  label: 'Safe',
                  scale: 1.0 + 0.04 * math.sin(angle * 2 + 1.2),
                ),
              ),
              Positioned(
                left: 16,
                bottom: 24 + 7 * math.sin(angle * 2 + 3.1),
                child: _FloatingBadge(
                  icon: Icons.favorite_rounded,
                  color: const Color(0xFFFF5C8A),
                  label: 'Yours',
                  scale: 1.0 + 0.04 * math.sin(angle * 2 + 2.4),
                ),
              ),
              Positioned(
                right: 16,
                bottom: 28 + 7 * math.sin(angle * 2 + 4.3),
                child: _FloatingBadge(
                  icon: Icons.lock_rounded,
                  color: const Color(0xFF8B5FD1),
                  label: 'Private',
                  scale: 1.0 + 0.04 * math.sin(angle * 2 + 3.6),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PrivacyAuraPainter extends CustomPainter {
  final double t;

  _PrivacyAuraPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final angle = t * 2 * math.pi;

    // Outer dashed rotating ring
    final dashPaint = Paint()
      ..color = BloomColors.primary.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    const outerRadius = 114.0;
    const dashCount = 36;
    const sweep = (2 * math.pi / dashCount) * 0.45;
    for (int i = 0; i < dashCount; i++) {
      final start = angle + (i * 2 * math.pi / dashCount);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: outerRadius),
        start,
        sweep,
        false,
        dashPaint,
      );
    }

    // Small orbiting dots on outer ring
    final dotPaint = Paint()..color = BloomColors.primary.withValues(alpha: 0.55);
    for (int i = 0; i < 3; i++) {
      final a = -angle + (i * 2 * math.pi / 3);
      final pos = Offset(
        center.dx + outerRadius * math.cos(a),
        center.dy + outerRadius * math.sin(a),
      );
      canvas.drawCircle(pos, 3.5, dotPaint);
    }

    // Soft twinkling sparkles
    final sparkles = [
      (const Offset(52, 82), 6.0, 0.0),
      (const Offset(228, 88), 5.0, 1.5),
      (const Offset(62, 198), 4.5, 2.7),
      (const Offset(216, 190), 5.5, 4.0),
    ];
    for (final s in sparkles) {
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(angle * 3 + s.$3));
      final p = Paint()
        ..color = BloomColors.primary.withValues(alpha: 0.45 * twinkle);
      _drawSparkle(canvas, s.$1, s.$2 * (0.7 + 0.3 * twinkle), p);
    }
  }

  void _drawSparkle(Canvas canvas, Offset o, double r, Paint paint) {
    final path = Path()
      ..moveTo(o.dx, o.dy - r)
      ..quadraticBezierTo(o.dx, o.dy, o.dx + r, o.dy)
      ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + r)
      ..quadraticBezierTo(o.dx, o.dy, o.dx - r, o.dy)
      ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PrivacyAuraPainter oldDelegate) =>
      oldDelegate.t != t;
}

class _ConsentCheckboxRow extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget label;

  const _ConsentCheckboxRow({
    required this.value,
    required this.onChanged,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutBack,
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: value ? BloomColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: value
                      ? BloomColors.primary
                      : const Color(0xFFD2C7CD),
                  width: 1.8,
                ),
                boxShadow: value
                    ? [
                        BoxShadow(
                          color: BloomColors.primary.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: AnimatedScale(
                scale: value ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutBack,
                child: const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(child: label),
          ],
        ),
      ),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final double scale;

  const _FloatingBadge({
    required this.icon,
    required this.color,
    required this.label,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: scale,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.14)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.16),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.roboto(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: BloomColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

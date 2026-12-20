import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

class _DataPrivacyConsentScreenState extends State<DataPrivacyConsentScreen> {
  bool _agreeTerms = false;
  bool _agreePrivacy = false;
  bool _agreeHealthData = false;

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  bool get _allAgreed => _agreeTerms && _agreePrivacy && _agreeHealthData;

  @override
  void initState() {
    super.initState();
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
      await prefs.setBool('privacy_consent_accepted', true);
      await prefs.setString(
        'privacy_consent_timestamp',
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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            children: [
              const Spacer(flex: 1),

              // ── Illustrated Privacy Hero ───────────────────────────────
              SizedBox(
                height: 210,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 196,
                      height: 196,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Color(0xFFFFE4EE),
                            Color(0xFFFFF5F8),
                            Color(0x00FFFFFF),
                          ],
                          stops: [0.0, 0.65, 1.0],
                        ),
                      ),
                    ),
                    Image.asset(
                      'assets/images/woman_flat.webp',
                      height: 170,
                      fit: BoxFit.contain,
                    ),
                    const Positioned(
                      left: 26,
                      top: 18,
                      child: _FloatingBadge(
                        icon: Icons.calendar_month_rounded,
                        color: BloomColors.primary,
                      ),
                    ),
                    const Positioned(
                      right: 26,
                      top: 24,
                      child: _FloatingBadge(
                        icon: Icons.shield_outlined,
                        color: Color(0xFF2B9A78),
                      ),
                    ),
                    const Positioned(
                      left: 34,
                      bottom: 22,
                      child: _FloatingBadge(
                        icon: Icons.favorite_rounded,
                        color: Color(0xFFFF6B9D),
                      ),
                    ),
                    const Positioned(
                      right: 32,
                      bottom: 26,
                      child: _FloatingBadge(
                        icon: Icons.lock_outline_rounded,
                        color: Color(0xFFE86F51),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // ── Headline ───────────────────────────────────────────────
              Text(
                'Your body. Your data',
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: BloomColors.textDark,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'We keep your cycle and wellness logs private, encrypted, and never sold.',
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 13.5,
                  color: const Color(0xFF6B5E59),
                  height: 1.45,
                ),
              ),

              const SizedBox(height: 28),

              // ── Consent Checkboxes ─────────────────────────────────────
              _ConsentCheckboxRow(
                value: _agreeTerms,
                onChanged: (v) {
                  HapticFeedback.selectionClick();
                  setState(() => _agreeTerms = v);
                },
                label: RichText(
                  text: TextSpan(
                    style: GoogleFonts.roboto(
                      fontSize: 14.5,
                      color: BloomColors.textDark,
                      height: 1.4,
                    ),
                    children: [
                      const TextSpan(text: 'I agree to the '),
                      TextSpan(
                        text: 'Terms of Use',
                        recognizer: _termsRecognizer,
                        style: GoogleFonts.roboto(
                          fontSize: 14.5,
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
              const SizedBox(height: 14),
              _ConsentCheckboxRow(
                value: _agreePrivacy,
                onChanged: (v) {
                  HapticFeedback.selectionClick();
                  setState(() => _agreePrivacy = v);
                },
                label: RichText(
                  text: TextSpan(
                    style: GoogleFonts.roboto(
                      fontSize: 14.5,
                      color: BloomColors.textDark,
                      height: 1.4,
                    ),
                    children: [
                      const TextSpan(text: 'I agree to the '),
                      TextSpan(
                        text: 'Privacy Policy',
                        recognizer: _privacyRecognizer,
                        style: GoogleFonts.roboto(
                          fontSize: 14.5,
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
              const SizedBox(height: 14),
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

              const Spacer(flex: 2),

              // ── Accept All + Next CTA ──────────────────────────────────
              TextButton(
                onPressed: _acceptAll,
                child: Text(
                  'Accept All',
                  style: GoogleFonts.roboto(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _allAgreed ? _onNext : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    disabledBackgroundColor:
                        BloomColors.primary.withValues(alpha: 0.32),
                    foregroundColor: Colors.white,
                    disabledForegroundColor:
                        Colors.white.withValues(alpha: 0.75),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    'Next',
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: value ? BloomColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: value ? BloomColors.primary : const Color(0xFFCFC7CC),
                width: 1.8,
              ),
            ),
            child: value
                ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(child: label),
        ],
      ),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _FloatingBadge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}

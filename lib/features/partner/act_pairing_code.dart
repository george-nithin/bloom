import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/partner_model.dart';
import '../../state/bloom_state.dart';
import 'act_code_sent_success.dart';
import 'act_enter_code.dart';
import 'widgets/partner_connection_dialog.dart';
import 'package:provider/provider.dart';
import '../../state/partner_state.dart';
import '../subscription/premium_gate.dart';

class PairingCodeScreen extends StatefulWidget {
  const PairingCodeScreen({Key? key}) : super(key: key);

  @override
  State<PairingCodeScreen> createState() => _PairingCodeScreenState();
}

class _PairingCodeScreenState extends State<PairingCodeScreen>
    with SingleTickerProviderStateMixin {
  bool _generating = false;
  bool _copied = false;
  late AnimationController _shakeCtrl;
  late PartnerPrivacySettings _privacy;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _privacy = context.read<BloomState>().partner.privacy;
    _maybeGenerateCode();
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    super.dispose();
  }

  Future<void> _maybeGenerateCode() async {
    final partner = context.read<BloomState>().partner;
    if (partner.myCode == null || partner.isCodeExpired) {
      setState(() => _generating = true);
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      context.read<BloomState>().generatePartnerCode().then((code) {
        if (!mounted) return;
        setState(() => _generating = false);
      });
    }
  }

  Future<void> _copyCode() async {
    final code = context.read<BloomState>().partner.myCode ?? '';
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  Future<void> _shareCode() async {
    final code = context.read<BloomState>().partner.myCode ?? '';
    await Share.share(
      'Join me on Bloom! Enter this code to connect with me:\n\n$code\n\nDownload Bloom: https://bloom.app',
      subject: 'Connect with me on Bloom',
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => CodeSentSuccessScreen()),
    );
  }

  Future<void> _updatePrivacy(PartnerPrivacySettings p) async {
    setState(() => _privacy = p);
    await context.read<PartnerState>().updatePartnerPrivacy(p);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    if (!state.isPremium) {
      return const PremiumLockedScaffold(
        featureName: 'Partner Mode & Sharing',
        description:
            'Generate a private invite code to link with your partner and control exactly which cycle, mood, and pregnancy updates they see.',
        icon: Icons.favorite_rounded,
        highlights: [
          'Private 6-character partner invitation codes',
          'Granular per-category privacy controls',
          'Real-time shared cycle & care reminders',
        ],
      );
    }
    final partner = context.read<BloomState>().partner;
    final code = partner.myCode ?? '------';
    final expiryDays = partner.codeExpiryDaysLeft;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      body: Stack(
        children: [
          Positioned(top: -60, right: -40, child: _Blob(size: 220)),
          Positioned(
            top: 140,
            left: -50,
            child: _Blob(size: 140, opacity: 0.25),
          ),

          CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                pinned: false,
                leading: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Color(0xFF2D1B14),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),

                      // ─── Code Dialog ───────────────────────────────────────
                      PartnerConnectionDialog(
                        activeTab: PartnerDialogTab.code,
                        title: 'Pairing Code',
                        subtitle: 'Send this code to your partner to connect.',
                        code: _generating ? '...' : code,
                        fillPercentage:
                            0.25, // 25% fill for generating/showing code
                        customContent: Column(
                          children: [
                            GestureDetector(
                              onTap: _copyCode,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: _copied
                                      ? const Color(0xFF6BCB9B)
                                      : const Color(0xFF2D1B14),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _copied ? 'Copied!' : 'Copy',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      _copied
                                          ? Icons.check
                                          : Icons.copy_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            RichText(
                              text: TextSpan(
                                text: 'The code expires in',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: const Color(0xFFA89B94),
                                ),
                                children: [
                                  TextSpan(
                                    text: '$expiryDays days',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: const Color(0xFFFC5C82),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // ─── Privacy toggles ─────────────────────────────────
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Partner's view",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2D1B14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _PrivacyToggle(
                              emoji: '',
                              label: 'Pregnancy chance',
                              value: _privacy.showPregnancyChance,
                              onChanged: (v) => _updatePrivacy(
                                _privacy.copyWith(showPregnancyChance: v),
                              ),
                            ),
                            const Divider(height: 1, indent: 16, endIndent: 16),
                            _PrivacyToggle(
                              emoji: '',
                              label: 'Moment',
                              value: _privacy.showMoment,
                              onChanged: (v) => _updatePrivacy(
                                _privacy.copyWith(showMoment: v),
                              ),
                            ),
                            if (context.read<BloomState>().isAdult) ...[
                              const Divider(
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                              ),
                              _PrivacyToggle(
                                emoji: '',
                                label: 'Sex drive',
                                value: _privacy.showSexDrive,
                                onChanged: (v) => _updatePrivacy(
                                  _privacy.copyWith(showSexDrive: v),
                                ),
                              ),
                            ],
                            const Divider(height: 1, indent: 16, endIndent: 16),
                            _PrivacyToggle(
                              emoji: '',
                              label: 'Symptoms',
                              value: _privacy.showSymptoms,
                              onChanged: (v) => _updatePrivacy(
                                _privacy.copyWith(showSymptoms: v),
                              ),
                            ),
                            const Divider(height: 1, indent: 16, endIndent: 16),
                            _PrivacyToggle(
                              emoji: '',
                              label: 'Cycle phase',
                              value: _privacy.showCyclePhase,
                              onChanged: (v) => _updatePrivacy(
                                _privacy.copyWith(showCyclePhase: v),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Privacy note
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0F5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Text('', style: TextStyle(fontSize: 20)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'You control exactly what your partner sees. Toggle off anything you want to keep private.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: const Color(0xFFD97FB0),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Sticky CTA
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F5).withOpacity(0.96),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: _generating ? null : _shareCode,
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
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFC5C82).withOpacity(0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Send my code',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => EnterCodeScreen()),
                    ),
                    child: Text(
                      'Enter code from partner',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFF9388F),
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Privacy toggle row
// ─────────────────────────────────────────────────────────────────────────────
class _PrivacyToggle extends StatelessWidget {
  final String emoji;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _PrivacyToggle({
    required this.emoji,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0F5),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(emoji, style: const TextStyle(fontSize: 18)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 15, color: const Color(0xFF2D1B14)),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: const Color(0xFFF9388F),
            activeTrackColor: const Color(0xFFD8D0FF),
          ),
        ],
      ),
    );
  }
}

// Background blob
class _Blob extends StatelessWidget {
  final double size;
  final double opacity;
  const _Blob({required this.size, this.opacity = 0.45});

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
            colors: [
              const Color(0xFFFF9BAB),
              const Color(0xFFFF9BAB).withOpacity(0),
            ],
          ),
        ),
      ),
    );
  }
}

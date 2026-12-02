import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../models/partner_model.dart';
import '../../../state/partner_state.dart';
import '../../../theme/bloom_theme.dart';
import 'partner_ui_kit.dart';

/// Listens for real-time incoming partner nudges, hugs, gifts, and quiz answers,
/// and displays an elegant floating banner at the top of the screen.
class PartnerNudgeListener extends StatefulWidget {
  final Widget child;

  const PartnerNudgeListener({Key? key, required this.child}) : super(key: key);

  @override
  State<PartnerNudgeListener> createState() => _PartnerNudgeListenerState();
}

class _PartnerNudgeListenerState extends State<PartnerNudgeListener>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  PartnerNudgeEvent? _currentNudge;
  Timer? _dismissTimer;
  DateTime? _lastNudgeTime;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutBack,
    ));
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _animController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playSoftNudgeTone() async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.setVolume(0.7);
      await _audioPlayer.play(AssetSource('audio/partner_nudge_tone.wav'));
    } catch (e) {
      debugPrint('PartnerNudgeListener sound playback skipped: $e');
    }
  }

  void _showNudge(PartnerNudgeEvent nudge) {
    if (_lastNudgeTime != null &&
        nudge.timestamp.isAtSameMomentAs(_lastNudgeTime!)) {
      return;
    }
    _lastNudgeTime = nudge.timestamp;
    _dismissTimer?.cancel();

    // Play soft 1-second single tone + gentle haptic for Miss You and Hug notifications
    if (nudge.type == 'miss_you' || nudge.type == 'hug') {
      HapticFeedback.mediumImpact();
      _playSoftNudgeTone();
    }

    setState(() {
      _currentNudge = nudge;
    });

    _animController.forward(from: 0.0);

    _dismissTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        _animController.reverse().then((_) {
          if (mounted) {
            setState(() {
              _currentNudge = null;
            });
          }
        });
      }
    });
  }

  Color _bannerColor(String type) {
    switch (type) {
      case'hug':
        return const Color(0xFFFC5C82);
      case'gift':
        return const Color(0xFFF9388F);
      case'quiz':
        return const Color(0xFF10B981);
      case'miss_you':
      default:
        return const Color(0xFFF43F5E);
    }
  }

  IconData _bannerIcon(String type) {
    switch (type) {
      case'hug':
        return Icons.favorite_rounded;
      case'gift':
        return Icons.card_giftcard_rounded;
      case'quiz':
        return Icons.check_circle_outline_rounded;
      case'miss_you':
      default:
        return Icons.volunteer_activism_rounded;
    }
  }

  String _bannerTitle(PartnerNudgeEvent nudge) {
    final name = nudge.senderName.isNotEmpty ? nudge.senderName :'Your Partner';
    switch (nudge.type) {
      case'hug':
        return'$name sent you a warm hug!';
      case'gift':
        final giftName = nudge.extra?['giftName'] ??'a surprise gift';
        return'$name sent you $giftName!';
      case'quiz':
        return'$name answered today\'s quiz!';
      case'miss_you':
      default:
        return'$name is thinking of you!';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch PartnerState for latest incoming nudge
    final partnerState = context.watch<PartnerState>();
    final nudge = partnerState.latestNudge;
    if (nudge != null && nudge != _currentNudge) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showNudge(nudge);
      });
    }

    return Stack(
      children: [
        widget.child,
        if (_currentNudge != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Material(
                      color: Colors.transparent,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: PartnerTheme.borderSoft,
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: BloomColors.primary.withValues(alpha: 0.18),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            PartnerIconBadge(
                              icon: _bannerIcon(_currentNudge!.type),
                              boxSize: 44,
                              iconSize: 22,
                              backgroundColor: PartnerTheme.blushBg,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _bannerTitle(_currentNudge!),
                                    style: GoogleFonts.roboto(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: BloomColors.textDark,
                                    ),
                                  ),
                                  if (_currentNudge!.message.isNotEmpty &&
                                      _currentNudge!.type != 'hug')
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        _currentNudge!.message,
                                        style: GoogleFonts.roboto(
                                          fontSize: 12.5,
                                          color: const Color(0xFF5D4F5A),
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                _dismissTimer?.cancel();
                                _animController.reverse().then((_) {
                                  if (mounted) {
                                    setState(() {
                                      _currentNudge = null;
                                    });
                                  }
                                });
                              },
                              child: const Icon(
                                Icons.close_rounded,
                                color: BloomColors.textMuted,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../models/partner_model.dart';
import '../../../state/partner_state.dart';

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
    super.dispose();
  }

  void _showNudge(PartnerNudgeEvent nudge) {
    if (_lastNudgeTime != null &&
        nudge.timestamp.isAtSameMomentAs(_lastNudgeTime!)) {
      return;
    }
    _lastNudgeTime = nudge.timestamp;
    _dismissTimer?.cancel();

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
      case 'hug':
        return const Color(0xFFFC5C82);
      case 'gift':
        return const Color(0xFF8B5CF6);
      case 'quiz':
        return const Color(0xFF10B981);
      case 'miss_you':
      default:
        return const Color(0xFFF43F5E);
    }
  }

  IconData _bannerIcon(String type) {
    switch (type) {
      case 'hug':
        return Icons.favorite_rounded;
      case 'gift':
        return Icons.card_giftcard_rounded;
      case 'quiz':
        return Icons.check_circle_outline_rounded;
      case 'miss_you':
      default:
        return Icons.volunteer_activism_rounded;
    }
  }

  String _bannerTitle(PartnerNudgeEvent nudge) {
    final name = nudge.senderName.isNotEmpty ? nudge.senderName : 'Your Partner';
    switch (nudge.type) {
      case 'hug':
        return '$name sent you a warm hug! 🤗';
      case 'gift':
        final giftName = nudge.extra?['giftName'] ?? 'a surprise gift';
        return '$name sent you $giftName! 🎁';
      case 'quiz':
        return '$name answered today\'s quiz! ✨';
      case 'miss_you':
      default:
        return '$name is thinking of you! 💕';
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
                          color: const Color(0xFF1E1B2E),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _bannerColor(_currentNudge!.type).withValues(alpha: 0.4),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _bannerColor(_currentNudge!.type).withValues(alpha: 0.25),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: _bannerColor(_currentNudge!.type).withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _bannerIcon(_currentNudge!.type),
                                color: _bannerColor(_currentNudge!.type),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _bannerTitle(_currentNudge!),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  if (_currentNudge!.message.isNotEmpty &&
                                      _currentNudge!.type != 'hug')
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        _currentNudge!.message,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          color: Colors.white70,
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
                                color: Colors.white38,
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

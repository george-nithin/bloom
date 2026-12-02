import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/cycle_colors.dart';

enum _ConfirmationAction { none, confirmed, declined, dismissed }

class PeriodConfirmationCard extends StatefulWidget {
  final VoidCallback onDismiss;
  final VoidCallback onConfirm;

  const PeriodConfirmationCard({
    super.key,
    required this.onDismiss,
    required this.onConfirm,
  });

  @override
  State<PeriodConfirmationCard> createState() => _PeriodConfirmationCardState();
}

class _PeriodConfirmationCardState extends State<PeriodConfirmationCard> {
  _ConfirmationAction _action = _ConfirmationAction.none;
  bool _isCollapsing = false;
  Timer? _feedbackTimer;
  Timer? _collapseTimer;

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    _collapseTimer?.cancel();
    super.dispose();
  }

  void _handleConfirm() {
    if (_action != _ConfirmationAction.none) return;
    HapticFeedback.mediumImpact();
    setState(() => _action = _ConfirmationAction.confirmed);

    _feedbackTimer = Timer(const Duration(milliseconds: 380), () {
      if (!mounted) return;
      setState(() => _isCollapsing = true);
      _collapseTimer = Timer(const Duration(milliseconds: 220), () {
        if (!mounted) return;
        widget.onDismiss();
        widget.onConfirm();
      });
    });
  }

  void _handleDecline() {
    if (_action != _ConfirmationAction.none) return;
    HapticFeedback.lightImpact();
    setState(() => _action = _ConfirmationAction.declined);

    _feedbackTimer = Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      setState(() => _isCollapsing = true);
      _collapseTimer = Timer(const Duration(milliseconds: 220), () {
        if (!mounted) return;
        widget.onDismiss();
      });
    });
  }

  void _handleClose() {
    if (_action != _ConfirmationAction.none) return;
    HapticFeedback.selectionClick();
    setState(() {
      _action = _ConfirmationAction.dismissed;
      _isCollapsing = true;
    });
    _collapseTimer = Timer(const Duration(milliseconds: 160), () {
      if (!mounted) return;
      widget.onDismiss();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOutCubic,
      alignment: Alignment.topCenter,
      child: _isCollapsing
          ? const SizedBox(width: double.infinity, height: 0)
          : AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: _isCollapsing ? 0.0 : 1.0,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF6B9D).withValues(alpha: 0.14),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      // Reference-inspired soft white → warm pink right-side glow
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFFAFAFC),
                                Color(0xFFFFF7FA),
                                Color(0xFFFFC2D6),
                                Color(0xFFFF83AD),
                              ],
                              stops: [0.0, 0.50, 0.78, 1.0],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: const Color(0xFFFFD6E5).withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      ),

                      // Soft decorative pink droplet glow behind illustration
                      Positioned(
                        right: 46,
                        bottom: -14,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFFF5E93).withValues(alpha: 0.22),
                          ),
                        ),
                      ),

                      // Cute period illustration tucked neatly into the bottom-right corner
                      Positioned(
                        right: 6,
                        bottom: -14,
                        child: IgnorePointer(
                          child: Transform.rotate(
                            angle: -0.15,
                            child: SvgPicture.asset(
                              'assets/images/periods/hotwaterbag.svg',
                              height: 82,
                            ),
                          ),
                        ),
                      ),

                      // Foreground content with smooth confirmation transition
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 15, 14, 15),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: _action == _ConfirmationAction.declined
                              ? _buildFeedbackBanner(
                                  key: const ValueKey('declined'),
                                  icon: Icons.check_circle_rounded,
                                  title: 'Got it — not yet',
                                  subtitle: 'We’ll check back in a couple of days.',
                                )
                              : _buildQuestionContent(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildFeedbackBanner({
    required Key key,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      key: key,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: CycleColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 52),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.roboto(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F1A24),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      color: const Color(0xFF5D4F5A),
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

  Widget _buildQuestionContent() {
    final isConfirmed = _action == _ConfirmationAction.confirmed;

    return Column(
      key: const ValueKey('question'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Clean leading period icon (matching the minimalist left icon in reference)
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEF4),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.water_drop_outlined,
                size: 19,
                color: Color(0xFF1F1A24),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Did your period start?',
                      style: GoogleFonts.roboto(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1F1A24),
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Your period was predicted for around now.',
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        color: const Color(0xFF635661),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Material(
              color: Colors.white.withValues(alpha: 0.72),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _handleClose,
                child: const Padding(
                  padding: EdgeInsets.all(5),
                  child: Icon(
                    Icons.close_rounded,
                    size: 15,
                    color: Color(0xFF4A3D47),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.only(right: 54),
          child: Row(
            children: [
              Expanded(
                child: _TactileCtaButton(
                  label: isConfirmed ? 'Opening log...' : 'Yes, it started',
                  icon: isConfirmed ? Icons.check_rounded : null,
                  isPrimary: true,
                  isSelected: isConfirmed,
                  onTap: _handleConfirm,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TactileCtaButton(
                  label: 'No, not yet',
                  isPrimary: false,
                  isSelected: false,
                  onTap: _handleDecline,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TactileCtaButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final bool isPrimary;
  final bool isSelected;
  final VoidCallback onTap;

  const _TactileCtaButton({
    required this.label,
    this.icon,
    required this.isPrimary,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_TactileCtaButton> createState() => _TactileCtaButtonState();
}

class _TactileCtaButtonState extends State<_TactileCtaButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isPrimary
        ? (widget.isSelected ? const Color(0xFFD81B60) : CycleColors.primary)
        : Colors.white.withValues(alpha: 0.92);
    final fgColor = widget.isPrimary ? Colors.white : const Color(0xFF2B1F27);

    return AnimatedScale(
      scale: _pressed ? 0.94 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        elevation: widget.isPrimary ? 2 : 0,
        shadowColor: CycleColors.primary.withValues(alpha: 0.35),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          splashColor: widget.isPrimary
              ? Colors.white.withValues(alpha: 0.28)
              : CycleColors.primary.withValues(alpha: 0.14),
          highlightColor: widget.isPrimary
              ? Colors.white.withValues(alpha: 0.12)
              : CycleColors.primary.withValues(alpha: 0.08),
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (_) => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: widget.isPrimary
                  ? null
                  : Border.all(
                      color: const Color(0xFFFFB8D0),
                      width: 1,
                    ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 14, color: fgColor),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: fgColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

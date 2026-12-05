import 'package:flutter/material.dart';
export 'internal_components.dart';
export 'metric_card.dart';
export 'pill_tag.dart';

import '../../../../theme/bloom_theme.dart';
import '../theme/week_detail_theme.dart';
import '../painters/week_detail_painters.dart';

class HeaderBadge extends StatelessWidget {
  final IconData icon;
  final String? emoji;
  final Color color;
  final PatternType pattern;
  const HeaderBadge({
    super.key,
    required this.icon,
    required this.color,
    required this.pattern,
    this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withValues(alpha: 0.18),
        ),
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: color, size: 21),
    );
  }
}

class PulsingIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  const PulsingIcon({super.key, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: color, size: 21),
    );
  }
}

class SectionCard extends StatefulWidget {
  final String title;
  final Color color;
  final IconData? icon;
  final String? emoji;
  final PatternType pattern;
  final Widget child;
  final Widget? headerOverride;
  final Color? headerGradientStart;
  final Color? headerGradientEnd;
  const SectionCard({
    super.key,
    required this.title,
    required this.color,
    required this.pattern,
    required this.child,
    this.icon,
    this.emoji,
    this.headerOverride,
    this.headerGradientStart,
    this.headerGradientEnd,
  });

  @override
  State<SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<SectionCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFF2E4E9),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D1B14).withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
              child: Row(
                children: [
                  widget.headerOverride ??
                      HeaderBadge(
                        icon: widget.icon ?? Icons.auto_awesome_rounded,
                        emoji: widget.emoji,
                        color: widget.color,
                        pattern: widget.pattern,
                      ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: AppTextStyles.sf(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: BloomColors.textDark,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.0 : -0.25,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F2F4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.expand_more_rounded,
                        color: BloomColors.textMuted,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            sizeCurve: Curves.easeOutCubic,
            crossFadeState: _expanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: widget.child,
            ),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

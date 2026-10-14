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
    required this.icon,
    required this.color,
    required this.pattern,
    this.emoji,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: ClipOval(
              child: CustomPaint(
                painter: patternPainter(
                  pattern,
                  Colors.white.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
          emoji != null
              ? Text(emoji!, style: const TextStyle(fontSize: 20))
              : Icon(icon, color: Colors.white, size: 20),
        ],
      ),
    );
  }
}

class PulsingIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  const PulsingIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 22),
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
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 4,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  widget.headerGradientStart ?? widget.color,
                  widget.headerGradientEnd ??
                      widget.color.withValues(alpha: 0.25),
                ],
              ),
            ),
          ),
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  widget.headerOverride ??
                      HeaderBadge(
                        icon: widget.icon ?? Icons.info_outline,
                        emoji: widget.emoji,
                        color: widget.color,
                        pattern: widget.pattern,
                      ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: AppTextStyles.sf(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: BloomColors.textDark,
                      ),
                    ),
                  ),
                  Transform.rotate(
                    angle: _expanded ? 0 : -0.25 * 2 * 3.141592653589793,
                    child: Icon(Icons.expand_more, color: widget.color),
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: widget.child,
            ),
        ],
      ),
    );
  }
}

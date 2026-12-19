import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/bloom_theme.dart';

/// Notebook-grid backdrop shell with subtle grid lines and two top binder tabs,
/// matching Bloom's clean paper-ticket aesthetic for Reminders & Notes.
class BloomNotebookGridShell extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const BloomNotebookGridShell({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(12, 24, 12, 16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7F9),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: BloomColors.primaryLight.withValues(alpha: 0.35),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _GridPaperPainter()),
            ),
            // Two subtle notebook binder tabs at top (matches reference)
            Positioned(
              top: -2,
              left: 26,
              child: _BinderTab(),
            ),
            Positioned(
              top: -2,
              right: 26,
              child: _BinderTab(),
            ),
            Padding(
              padding: padding,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class _BinderTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 22,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
        border: Border.all(
          color: BloomColors.primaryLight.withValues(alpha: 0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }
}

class _GridPaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = BloomColors.textDark.withValues(alpha: 0.04)
      ..strokeWidth = 1.0;
    const step = 20.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DashedDividerPainter extends CustomPainter {
  final Color color;
  const _DashedDividerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.0;
    const dashW = 5.0;
    const gapW = 4.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashW, 0), p);
      x += dashW + gapW;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedDividerPainter old) => old.color != color;
}

/// Crisp white paper-ticket card with uppercase left header, muted right date/time,
/// dashed divider, and a tinted inner block with a bold left vertical accent bar.
class BloomPaperScheduleCard extends StatelessWidget {
  final String headerLeft;
  final String headerRight;
  final String title;
  final String? subtitle;
  final Color accentColor;
  final Color tintColor;
  final bool strikethrough;
  final Widget? trailingBadge;
  final Widget? headerTrailing;
  final Widget? footer;
  final VoidCallback? onTap;

  const BloomPaperScheduleCard({
    super.key,
    required this.headerLeft,
    required this.headerRight,
    required this.title,
    this.subtitle,
    required this.accentColor,
    required this.tintColor,
    this.strikethrough = false,
    this.trailingBadge,
    this.headerTrailing,
    this.footer,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: BloomColors.primaryLight.withValues(alpha: 0.28),
          ),
          boxShadow: [
            BoxShadow(
              color: BloomColors.textDark.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top ticket header row
            Row(
              children: [
                Text(
                  headerLeft.toUpperCase(),
                  style: GoogleFonts.roboto(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                    letterSpacing: 0.5,
                  ),
                ),
                const Spacer(),
                Text(
                  headerRight.toUpperCase(),
                  style: GoogleFonts.roboto(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: BloomColors.textMuted,
                    letterSpacing: 0.3,
                  ),
                ),
                if (headerTrailing != null) ...[
                  const SizedBox(width: 6),
                  headerTrailing!,
                ],
              ],
            ),
            const SizedBox(height: 8),
            // Dashed separator line (matches reference ticket card)
            SizedBox(
              height: 1,
              width: double.infinity,
              child: CustomPaint(
                painter: _DashedDividerPainter(
                  BloomColors.textDark.withValues(alpha: 0.12),
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Inner tinted pill block with bold left vertical bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: tintColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 3.5,
                    height: (subtitle != null && subtitle!.isNotEmpty) ? 34 : 20,
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.roboto(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: strikethrough
                                ? BloomColors.textMuted
                                : BloomColors.textDark,
                            decoration: strikethrough
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            subtitle!,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.roboto(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: BloomColors.textDark.withValues(alpha: 0.62),
                              height: 1.35,
                              decoration: strikethrough
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailingBadge != null) ...[
                    const SizedBox(width: 10),
                    trailingBadge!,
                  ],
                ],
              ),
            ),
            if (footer != null) ...[
              const SizedBox(height: 8),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Elevated floating notification-style banner card (matches reference empty/next card).
class BloomFloatingReminderBanner extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color accentColor;
  final Widget? trailing;

  const BloomFloatingReminderBanner({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.accentColor = BloomColors.primary,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: BloomColors.primaryLight.withValues(alpha: 0.30),
        ),
        boxShadow: [
          BoxShadow(
            color: BloomColors.textDark.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 19, color: accentColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.roboto(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.textDark,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      color: BloomColors.textMuted,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

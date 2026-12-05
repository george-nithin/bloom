import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../state/bloom_state.dart';
import '../../../theme/bloom_theme.dart';
import '../../cycle/dialogs/log_period_dialog.dart';
import '../../cycle/dialogs/quick_log_sheets.dart';

/// Flo-inspired 4-button quick-log row placed just above Daily Stories on Home:
/// Log period | Symptoms | Sex | Test.
class HomeQuickActionsRow extends StatelessWidget {
  const HomeQuickActionsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    if (state.isPregnant) return const SizedBox.shrink();
    final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final todayLog = state.getDailyLog(todayKey);

    final hasSymptoms =
        todayLog.symptoms.isNotEmpty || (todayLog.mood?.isNotEmpty ?? false);
    final hasSex =
        todayLog.sexActivities.isNotEmpty ||
        (todayLog.libido?.isNotEmpty ?? false);
    final hasTest =
        (todayLog.lhTestResult?.isNotEmpty ?? false) ||
        (todayLog.pregnancyTestResult?.isNotEmpty ?? false);

    return Padding(
      key: const ValueKey('home_quick_actions_row'),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuickActionCircle(
            key: const ValueKey('quick_action_log_period'),
            label: 'Log period',
            isPrimary: true,
            icon: const Icon(
              Icons.water_drop_outlined,
              color: Colors.white,
              size: 27,
            ),
            onTap: () => showLogPeriodDialog(context, state, () {}),
          ),
          _QuickActionCircle(
            key: const ValueKey('quick_action_symptoms'),
            label: 'Symptoms',
            hasLoggedToday: hasSymptoms,
            icon: const Icon(
              Icons.add_rounded,
              color: BloomColors.textDark,
              size: 28,
            ),
            onTap: () => showSymptomsLogBottomSheet(context),
          ),
          _QuickActionCircle(
            key: const ValueKey('quick_action_sex'),
            label: 'Sex',
            hasLoggedToday: hasSex,
            icon: const Icon(
              Icons.favorite_border_rounded,
              color: BloomColors.textDark,
              size: 25,
            ),
            onTap: () => showSexLogBottomSheet(context),
          ),
          _QuickActionCircle(
            key: const ValueKey('quick_action_test'),
            label: 'Test',
            hasLoggedToday: hasTest,
            icon: const SizedBox(
              width: 24,
              height: 24,
              child: CustomPaint(
                painter: _TestStickIconPainter(color: BloomColors.textDark),
              ),
            ),
            onTap: () => showTestLogBottomSheet(context),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCircle extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback onTap;
  final bool isPrimary;
  final bool hasLoggedToday;

  const _QuickActionCircle({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
    this.hasLoggedToday = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isPrimary
                        ? const LinearGradient(
                            colors: [Color(0xFFFF557F), BloomColors.primary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: isPrimary ? null : Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: isPrimary
                            ? BloomColors.primary.withValues(alpha: 0.28)
                            : const Color(0xFF2D1B14).withValues(alpha: 0.07),
                        blurRadius: isPrimary ? 14 : 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(child: icon),
                ),
                if (hasLoggedToday && !isPrimary)
                  Positioned(
                    right: 2,
                    top: 2,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: BloomColors.primary,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.roboto(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: BloomColors.textDark,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Minimal angled ovulation/pregnancy test stick outline matching the reference icon.
class _TestStickIconPainter extends CustomPainter {
  final Color color;
  const _TestStickIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.785398); // -45 deg

    // Main handle body
    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-6.5, -4.5, 11.5, 4.5),
      const Radius.circular(4.5),
    );
    canvas.drawRRect(bodyRect, paint);

    // Narrow absorbent tip on the left
    final tipRect = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-11.5, -2.5, -6.5, 2.5),
      const Radius.circular(2.0),
    );
    canvas.drawRRect(tipRect, paint);

    // Result window pill inside body
    final windowPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-2.2, -1.6, 4.2, 1.6),
        const Radius.circular(1.6),
      ),
      windowPaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TestStickIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// An elegant arc dial/gauge inspired by smart modern control dials.
/// Features:
/// - Curved track with radial tick marks
/// - Active gradient stroke with rounded caps
/// - Indicator thumb at the current progress with floating label
/// - Center icon, large hero typography, and subtitle
/// - Min / Max range labels at the endpoints
class BloomArcGauge extends StatelessWidget {
  /// Progress value between 0.0 and 1.0
  final double progress;

  /// Top badge text or icon inside the dial (e.g., "❄️ Cold" or "🩸 Menstrual")
  final String? statusLabel;
  final IconData? statusIcon;
  final Color? statusColor;

  /// Large hero stat (e.g., "24°" or "Day 14" or "94%")
  final String heroValue;

  /// Subtitle below hero stat (e.g., "Temperature" or "Cycle Day")
  final String subtitle;

  /// Label shown above the indicator thumb (e.g., "24°C" or "Day 14")
  final String? thumbLabel;

  /// Labels at the arc extremities
  final String minLabel;
  final String maxLabel;

  /// Gradient colors for the active stroke
  final List<Color> activeGradient;

  /// Inactive track background color
  final Color trackColor;

  /// Tick color
  final Color tickColor;

  /// Size of the dial container
  final double size;

  const BloomArcGauge({
    Key? key,
    required this.progress,
    required this.heroValue,
    required this.subtitle,
    this.statusLabel,
    this.statusIcon,
    this.statusColor,
    this.thumbLabel,
    this.minLabel = 'Day 1',
    this.maxLabel = 'Day 28',
    this.activeGradient = const [
      Color(0xFF386BF6),
      Color(0xFF5BA4FC),
    ],
    this.trackColor = const Color(0xFFE9EEF5),
    this.tickColor = const Color(0xFFD3DCE8),
    this.size = 280,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final clampedProgress = progress.clamp(0.0, 1.0);

    return SizedBox(
      width: size,
      height: size * 0.95,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Custom Painted Arc & Ticks isolated in RepaintBoundary
          RepaintBoundary(
            child: CustomPaint(
              size: Size(size, size * 0.95),
              painter: _ArcDialPainter(
                progress: clampedProgress,
                activeGradient: activeGradient,
                trackColor: trackColor,
                tickColor: tickColor,
                thumbLabel: thumbLabel,
                minLabel: minLabel,
                maxLabel: maxLabel,
              ),
            ),
          ),

          // Center Content
          Positioned(
            top: size * 0.32,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (statusLabel != null || statusIcon != null) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (statusIcon != null) ...[
                        Icon(
                          statusIcon,
                          size: 15,
                          color: statusColor ?? activeGradient.first,
                        ),
                        const SizedBox(width: 5),
                      ],
                      if (statusLabel != null)
                        Text(
                          statusLabel!,
                          style: GoogleFonts.roboto(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: statusColor ?? activeGradient.first,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                ],
                Text(
                  heroValue,
                  style: GoogleFonts.roboto(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E212B),
                    letterSpacing: -1.0,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    color: const Color(0xFF8A93A0),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcDialPainter extends CustomPainter {
  final double progress;
  final List<Color> activeGradient;
  final Color trackColor;
  final Color tickColor;
  final String? thumbLabel;
  final String minLabel;
  final String maxLabel;

  _ArcDialPainter({
    required this.progress,
    required this.activeGradient,
    required this.trackColor,
    required this.tickColor,
    this.thumbLabel,
    required this.minLabel,
    required this.maxLabel,
  });

  // Arc angles in radians: 140° to 400° (260° sweep)
  static const double startAngle = 140 * math.pi / 180;
  static const double sweepAngle = 260 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.52);
    final radius = size.width * 0.38;
    const strokeWidth = 14.0;

    final arcRect = Rect.fromCircle(center: center, radius: radius);

    // 1. Draw radial ticks along the arc
    final tickCount = 36;
    final tickPaint = Paint()
      ..color = tickColor
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final tickActivePaint = Paint()
      ..color = activeGradient.last.withValues(alpha: 0.7)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i <= tickCount; i++) {
      final t = i / tickCount;
      final angle = startAngle + t * sweepAngle;

      final innerTickR = radius + strokeWidth * 0.9;
      final outerTickR = innerTickR + (i % 6 == 0 ? 9.0 : 5.0);

      final p1 = Offset(
        center.dx + innerTickR * math.cos(angle),
        center.dy + innerTickR * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + outerTickR * math.cos(angle),
        center.dy + outerTickR * math.sin(angle),
      );

      final isTickActive = t <= progress;
      canvas.drawLine(p1, p2, isTickActive ? tickActivePaint : tickPaint);
    }

    // 2. Draw Background Track
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(arcRect, startAngle, sweepAngle, false, trackPaint);

    // 3. Draw Active Gradient Arc
    if (progress > 0.001) {
      final activePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: startAngle,
          endAngle: startAngle + sweepAngle,
          colors: activeGradient,
          transform: GradientRotation(startAngle),
        ).createShader(arcRect);

      canvas.drawArc(
        arcRect,
        startAngle,
        sweepAngle * progress,
        false,
        activePaint,
      );

      // 4. Draw Thumb Knob at current progress
      final currentAngle = startAngle + sweepAngle * progress;
      final thumbCenter = Offset(
        center.dx + radius * math.cos(currentAngle),
        center.dy + radius * math.sin(currentAngle),
      );

      // Thumb shadow
      canvas.drawCircle(
        thumbCenter + const Offset(0, 2),
        strokeWidth * 0.75,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.15)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );

      // Thumb outer border
      canvas.drawCircle(
        thumbCenter,
        strokeWidth * 0.72,
        Paint()..color = Colors.white,
      );

      // Thumb inner dot
      canvas.drawCircle(
        thumbCenter,
        strokeWidth * 0.38,
        Paint()..color = activeGradient.last,
      );

      // Floating thumb label above knob
      if (thumbLabel != null && thumbLabel!.isNotEmpty) {
        final labelAngle = currentAngle;
        final labelRadius = radius + strokeWidth * 2.1;
        final labelCenter = Offset(
          center.dx + labelRadius * math.cos(labelAngle),
          center.dy + labelRadius * math.sin(labelAngle) - 2,
        );

        final textSpan = TextSpan(
          text: thumbLabel!,
          style: GoogleFonts.roboto(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF6B7280),
          ),
        );
        final tp = TextPainter(
          text: textSpan,
          textDirection: TextDirection.ltr,
        )..layout();

        tp.paint(
          canvas,
          Offset(labelCenter.dx - tp.width / 2, labelCenter.dy - tp.height / 2),
        );
      }
    }

    // 5. Draw min & max extremity labels
    _drawExtremityLabel(canvas, center, radius, startAngle, minLabel, isStart: true);
    _drawExtremityLabel(canvas, center, radius, startAngle + sweepAngle, maxLabel, isStart: false);
  }

  void _drawExtremityLabel(
    Canvas canvas,
    Offset center,
    double radius,
    double angle,
    String text, {
    required bool isStart,
  }) {
    final labelRadius = radius + 22.0;
    final pos = Offset(
      center.dx + labelRadius * math.cos(angle),
      center.dy + labelRadius * math.sin(angle),
    );

    final span = TextSpan(
      text: text,
      style: GoogleFonts.roboto(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF9CA3AF),
      ),
    );
    final tp = TextPainter(
      text: span,
      textDirection: TextDirection.ltr,
    )..layout();

    final offset = isStart
      ? Offset(pos.dx - tp.width * 0.7, pos.dy - tp.height / 2)
      : Offset(pos.dx - tp.width * 0.3, pos.dy - tp.height / 2);

    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _ArcDialPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.thumbLabel != thumbLabel ||
        oldDelegate.minLabel != minLabel ||
        oldDelegate.maxLabel != maxLabel ||
        oldDelegate.activeGradient != activeGradient;
  }
}

/// A dark pill badge chip matching the reference design: [ 🌡️ 24°C ]
class BloomMetricPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? iconColor;
  final VoidCallback? onTap;

  const BloomMetricPill({
    Key? key,
    required this.icon,
    required this.label,
    this.iconColor,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E212B),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor ?? Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: pill);
    }
    return pill;
  }
}

/// A horizontal segmented tick-slider bar matching the reference:
/// [ 🪭 |||||||||||||||||||||||| 70% ]
class BloomSegmentedTickBar extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final IconData icon;
  final Color activeColor;
  final Color inactiveColor;
  final String trailingText;
  final int totalTicks;

  const BloomSegmentedTickBar({
    Key? key,
    required this.progress,
    this.icon = Icons.graphic_eq_rounded,
    this.activeColor = const Color(0xFFF9388F),
    this.inactiveColor = const Color(0xFFE5E7EB),
    required this.trailingText,
    this.totalTicks = 24,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final activeCount = (clamped * totalTicks).round();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7F5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0EAE6)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: activeColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: activeColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 24,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(totalTicks, (index) {
                  final isActive = index < activeCount;
                  return Container(
                    width: 3,
                    height: 16,
                    decoration: BoxDecoration(
                      color: isActive ? activeColor : inactiveColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            trailingText,
            style: GoogleFonts.roboto(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E212B),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mode selection item
class BloomModeItem {
  final String label;
  final IconData icon;

  const BloomModeItem({required this.label, required this.icon});
}

/// 4 circular mode buttons matching the bottom control row of the reference:
/// [ (🔥) Hot ]  [ (❄️) Cold ]  [ (💨) Dry Air ]  [ (💧) Humid ]
class BloomModeSelector extends StatelessWidget {
  final List<BloomModeItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Color activeColor;

  const BloomModeSelector({
    Key? key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.activeColor = const Color(0xFFF9388F),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: items.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        final isSelected = index == selectedIndex;

        return GestureDetector(
          onTap: () => onSelected(index),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? activeColor.withValues(alpha: 0.12)
                      : const Color(0xFFF8F9FA),
                  border: Border.all(
                    color: isSelected
                        ? activeColor
                        : const Color(0xFFE5E7EB),
                    width: isSelected ? 1.8 : 1.0,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: activeColor.withValues(alpha: 0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Icon(
                  item.icon,
                  size: 24,
                  color: isSelected ? activeColor : const Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.label,
                style: GoogleFonts.roboto(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? const Color(0xFF1E212B) : const Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

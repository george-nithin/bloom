import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../state/bloom_state.dart';
import '../../../../theme/bloom_theme.dart';
import '../theme/week_detail_theme.dart';

/// Interactive Sleep Timings card with dual-handle ruler slider (8 PM → 8 PM),
/// 12h/24h toggle, weekly pregnancy sleep guidance, and direct DailyLog saving.
class SleepSection extends StatefulWidget {
  final String text;
  const SleepSection({super.key, required this.text});

  @override
  State<SleepSection> createState() => _SleepSectionState();
}

class _SleepSectionState extends State<SleepSection> {
  // Hours offset from 8:00 PM (0.0 = 8 PM, 4.0 = 12 AM, 11.0 = 7 AM, 24.0 = 8 PM)
  double _startOffset = 2.5; // 10:30 PM default
  double _endOffset = 10.5; // 6:30 AM default (8h)
  bool _use24Hour = false;
  bool _saved = false;
  bool _saving = false;
  bool _hydrated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hydrated) {
      _hydrated = true;
      try {
        final state = context.read<BloomState>();
        final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
        final existingSleep = state.getDailyLog(todayKey).sleep;
        if (existingSleep != null && existingSleep >= 1 && existingSleep <= 16) {
          _startOffset = 3.0; // 11 PM
          _endOffset = (3.0 + existingSleep).clamp(4.0, 23.0);
        }
      } catch (_) {}
    }
  }

  double get _sleepHours => (_endOffset - _startOffset).clamp(0.5, 20.0);

  String _formatDuration() {
    final h = _sleepHours;
    if (h == h.roundToDouble()) {
      return '~${h.round()} hours of sleep';
    }
    return '~${h.toStringAsFixed(1)} hours of sleep';
  }

  ({String main, String suffix}) _formatClock(double offsetFrom8Pm) {
    final totalMinutes = ((20 * 60) + (offsetFrom8Pm * 60).round()) % (24 * 60);
    final hour24 = totalMinutes ~/ 60;
    final minute = totalMinutes % 60;

    if (_use24Hour) {
      final hh = hour24.toString().padLeft(2, '0');
      final mm = minute.toString().padLeft(2, '0');
      return (main: '$hh:$mm', suffix: 'HRS');
    }

    final isPm = hour24 >= 12;
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minPart = minute == 0 ? '' : ':${minute.toString().padLeft(2, '0')}';
    return (main: '$hour12$minPart', suffix: isPm ? 'PM' : 'AM');
  }

  Future<void> _saveSleep() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final state = context.read<BloomState>();
      final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final existing = state.getDailyLog(todayKey);
      await state.saveDailyLog(existing.copyWith(sleep: _sleepHours));
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saved = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Sleep updated (${_sleepHours.toStringAsFixed(1)} hrs)',
          style: GoogleFonts.roboto(fontWeight: FontWeight.w500),
        ),
        backgroundColor: BloomColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final startClock = _formatClock(_startOffset);
    final endClock = _formatClock(_endOffset);
    final cleanedGuidance = widget.text
        .replaceFirst(RegExp(r'^[\s•◦▪▫‣⁃\-\*–—●]+'), '')
        .trim();

    return Container(
      key: const ValueKey('sleep_timings_card'),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFFAF6F9)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFF2E4E9)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D1B14).withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top subtle pill handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5D7DD),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // ── Header Row ────────────────────────────────────────────────────
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'sleep',
                    style: GoogleFonts.roboto(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                      height: 1.0,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'timings',
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: BloomColors.textMuted,
                    ),
                  ),
                ],
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                width: 1,
                height: 26,
                color: const Color(0xFFEADCE2),
              ),
              Expanded(
                child: Text(
                  'when did you sleep last night?',
                  style: GoogleFonts.roboto(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: BloomColors.textMuted,
                  ),
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEFF4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.bedtime_rounded,
                  size: 18,
                  color: BloomColors.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // ── Sleep Time | Wake Time Display ────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _TimeDisplayColumn(
                  icon: Icons.bed_rounded,
                  label: 'Sleep time',
                  timeMain: startClock.main,
                  timeSuffix: startClock.suffix,
                ),
              ),
              Container(
                width: 1,
                height: 46,
                color: const Color(0xFFEDE0E6),
              ),
              Expanded(
                child: _TimeDisplayColumn(
                  icon: Icons.alarm_rounded,
                  label: 'Wake time',
                  timeMain: endClock.main,
                  timeSuffix: endClock.suffix,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Duration summary
          Text(
            _formatDuration(),
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: BloomColors.textMuted,
            ),
          ),

          const SizedBox(height: 16),

          // ── Interactive Dual-Handle Ruler Range Slider ────────────────────
          _InteractiveSleepRuler(
            startOffset: _startOffset,
            endOffset: _endOffset,
            use24Hour: _use24Hour,
            onChanged: (newStart, newEnd) {
              setState(() {
                _startOffset = newStart;
                _endOffset = newEnd;
                _saved = false;
              });
            },
          ),

          const SizedBox(height: 16),

          // ── Format Toggle + Status Row ────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                key: const ValueKey('sleep_toggle_24h'),
                onTap: () => setState(() => _use24Hour = !_use24Hour),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E8EC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _use24Hour ? 'Switch to 12h' : 'Switch to 24h',
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: BloomColors.textDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _saved ? 'Saved for today' : 'Goal: 8–9h nightly',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: GoogleFonts.roboto(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color:
                        _saved ? const Color(0xFF429659) : BloomColors.textMuted,
                  ),
                ),
              ),
            ],
          ),

          if (cleanedGuidance.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              cleanedGuidance,
              style: AppTextStyles.sf(
                fontSize: 12.5,
                height: 1.5,
                color: BloomColors.textMuted,
              ),
            ),
          ],

          const SizedBox(height: 16),

          // ── Bottom-Right "Update sleep" Button ────────────────────────────
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              key: const ValueKey('sleep_update_btn'),
              onTap: _saving ? null : _saveSleep,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: BloomColors.textDark,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: BloomColors.textDark.withValues(alpha: 0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_saving)
                      const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    else
                      const Icon(
                        Icons.arrow_circle_up_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    const SizedBox(width: 8),
                    Text(
                      'Update sleep',
                      style: GoogleFonts.roboto(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeDisplayColumn extends StatelessWidget {
  final IconData icon;
  final String label;
  final String timeMain;
  final String timeSuffix;

  const _TimeDisplayColumn({
    required this.icon,
    required this.label,
    required this.timeMain,
    required this.timeSuffix,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: BloomColors.textMuted),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.roboto(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: BloomColors.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                timeMain,
                style: GoogleFonts.roboto(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: BloomColors.textDark,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                timeSuffix,
                style: GoogleFonts.roboto(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: BloomColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InteractiveSleepRuler extends StatefulWidget {
  final double startOffset;
  final double endOffset;
  final bool use24Hour;
  final void Function(double start, double end) onChanged;

  const _InteractiveSleepRuler({
    required this.startOffset,
    required this.endOffset,
    required this.use24Hour,
    required this.onChanged,
  });

  @override
  State<_InteractiveSleepRuler> createState() => _InteractiveSleepRulerState();
}

class _InteractiveSleepRulerState extends State<_InteractiveSleepRuler> {
  // 'start', 'end', or null
  String? _draggingHandle;

  static const _labels12h = [
    '8 PM',
    '12 AM',
    '4 AM',
    '8 AM',
    '12 PM',
    '4 PM',
    '8 PM',
  ];
  static const _labels24h = [
    '20:00',
    '00:00',
    '04:00',
    '08:00',
    '12:00',
    '16:00',
    '20:00',
  ];

  double _snapHalfHour(double v) => (v * 2).round() / 2.0;

  @override
  Widget build(BuildContext context) {
    final labels = widget.use24Hour ? _labels24h : _labels12h;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        const padH = 8.0;
        final trackW = (w - padH * 2).clamp(1.0, double.infinity);

        final startX = padH + (widget.startOffset / 24.0) * trackW;
        final endX = padH + (widget.endOffset / 24.0) * trackW;

        return Column(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (details) {
                final x = details.localPosition.dx;
                final distStart = (x - startX).abs();
                final distEnd = (x - endX).abs();
                _draggingHandle = distStart <= distEnd ? 'start' : 'end';
              },
              onHorizontalDragUpdate: (details) {
                final x = details.localPosition.dx;
                final rawHours = ((x - padH) / trackW * 24.0).clamp(0.0, 24.0);
                final snapped = _snapHalfHour(rawHours);
                if (_draggingHandle == 'start') {
                  final clamped = snapped.clamp(0.0, widget.endOffset - 1.0);
                  if (clamped != widget.startOffset) {
                    widget.onChanged(clamped, widget.endOffset);
                  }
                } else if (_draggingHandle == 'end') {
                  final clamped = snapped.clamp(widget.startOffset + 1.0, 24.0);
                  if (clamped != widget.endOffset) {
                    widget.onChanged(widget.startOffset, clamped);
                  }
                }
              },
              onHorizontalDragEnd: (_) => _draggingHandle = null,
              child: SizedBox(
                height: 68,
                width: w,
                child: CustomPaint(
                  painter: _SleepRulerPainter(
                    startFrac: widget.startOffset / 24.0,
                    endFrac: widget.endOffset / 24.0,
                    padH: padH,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: labels
                  .map(
                    (l) => Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          l,
                          maxLines: 1,
                          style: GoogleFonts.roboto(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w500,
                            color: BloomColors.textMuted.withValues(alpha: 0.78),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        );
      },
    );
  }
}

class _SleepRulerPainter extends CustomPainter {
  final double startFrac;
  final double endFrac;
  final double padH;

  const _SleepRulerPainter({
    required this.startFrac,
    required this.endFrac,
    required this.padH,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final trackW = size.width - padH * 2;
    const totalTicks = 24;

    // Draw ruler ticks
    for (int i = 0; i <= totalTicks; i++) {
      final x = padH + (i / totalTicks) * trackW;
      final isMajor = i % 4 == 0;
      final tickTop = isMajor ? 10.0 : 18.0;
      final tickBottom = isMajor ? 46.0 : 38.0;
      canvas.drawLine(
        Offset(x, tickTop),
        Offset(x, tickBottom),
        Paint()
          ..color = isMajor
              ? const Color(0xFFD8C6CE)
              : const Color(0xFFE8DCE1)
          ..strokeWidth = isMajor ? 1.5 : 1.1
          ..strokeCap = StrokeCap.round,
      );
    }

    final leftX = padH + startFrac * trackW;
    final rightX = padH + endFrac * trackW;

    // Shaded Bloom rose-to-lavender band between handles
    final bandRect = Rect.fromLTRB(leftX, 20, rightX, 52);
    final bandPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          BloomColors.primary.withValues(alpha: 0.38),
          const Color(0xFF9B6BC9).withValues(alpha: 0.55),
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(bandRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bandRect, const Radius.circular(6)),
      bandPaint,
    );

    // Bold dark vertical handles at start & end (matching reference)
    final handlePaint = Paint()
      ..color = BloomColors.textDark
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(leftX, 6), Offset(leftX, 62), handlePaint);
    canvas.drawLine(Offset(rightX, 6), Offset(rightX, 62), handlePaint);
  }

  @override
  bool shouldRepaint(covariant _SleepRulerPainter oldDelegate) =>
      oldDelegate.startFrac != startFrac || oldDelegate.endFrac != endFrac;
}

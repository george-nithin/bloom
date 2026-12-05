import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../../theme/bloom_theme.dart';
import '../../../../state/bloom_state.dart';
import '../../../../models/mood_log.dart';
import '../widgets/bloom_guidance_chat_screen.dart';
import '../widgets/week_detail_sheets.dart';

class MentalHealthSection extends StatefulWidget {
  final String text;
  final int week;
  final bool showTipsCard;

  const MentalHealthSection({
    super.key,
    required this.text,
    required this.week,
    this.showTipsCard = true,
  });

  @override
  State<MentalHealthSection> createState() => _MentalHealthSectionState();
}

class _MentalHealthSectionState extends State<MentalHealthSection> {
  int _weekOffset = 0; // 0 = this week, -1 = last week, etc.

  static const _dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<BloomState>();
    final allMoods = appState.moods;

    final now = DateTime.now();
    final endDate = now.add(Duration(days: _weekOffset * 7));
    final last7Days = List.generate(7, (index) {
      final d = endDate.subtract(Duration(days: 6 - index));
      final dateStr =
          '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final log = allMoods.firstWhere(
        (m) => m.date.split('T').first == dateStr,
        orElse: () => MoodLog(
          id: '',
          date: dateStr,
          mood: '',
          energy: 0,
          stress: 0,
          sleep: 0,
        ),
      );
      return _DayMoodPoint(
        date: d,
        label: _dayLabels[(d.weekday - 1).clamp(0, 6)],
        score: log.mood.isNotEmpty ? _moodToScore(log.mood) : null,
      );
    });

    final loggedPoints = last7Days.where((d) => d.score != null).toList();
    final avgScore = loggedPoints.isEmpty
        ? null
        : loggedPoints.map((d) => d.score!).reduce((a, b) => a + b) /
            loggedPoints.length;
    final tips = parseGuidanceMessages(widget.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── 1. Modern Bloom Mood Analysis Card ─────────────────────────────
        Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF2E4E9)),
            boxShadow: [
              BoxShadow(
                color: BloomColors.primary.withValues(alpha: 0.05),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Soft Bloom gradient header
              Container(
                padding: const EdgeInsets.fromLTRB(18, 16, 16, 14),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFFF0F5), Color(0xFFFFF7F3)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: BloomColors.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.auto_graph_rounded,
                        color: BloomColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mood Analysis',
                            style: GoogleFonts.roboto(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: BloomColors.textDark,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            avgScore != null
                                ? '${_scoreLabel(avgScore)} · ${loggedPoints.length}/7 days logged'
                                : 'Log your daily mood to see weekly trends',
                            style: GoogleFonts.roboto(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: BloomColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Week switcher
                    Row(
                      children: [
                        _MiniStepBtn(
                          icon: Icons.chevron_left_rounded,
                          enabled: true,
                          onTap: () => setState(() => _weekOffset -= 1),
                        ),
                        const SizedBox(width: 6),
                        _MiniStepBtn(
                          icon: Icons.chevron_right_rounded,
                          enabled: _weekOffset < 0,
                          onTap: () => setState(() => _weekOffset += 1),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF0F5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _weekOffset == 0
                                  ? 'This week'
                                  : _weekOffset == -1
                                      ? 'Last week'
                                      : '${-_weekOffset} weeks ago',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.roboto(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: BloomColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                _LegendDot(
                                  color: BloomColors.primary,
                                  label: 'Calm / High',
                                ),
                                SizedBox(width: 10),
                                _LegendDot(
                                  color: Color(0xFFE0A899),
                                  label: 'Low',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 150,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _BloomMoodChartPainter(days: last7Days),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Crisp day labels
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: last7Days.map((d) {
                        final hasScore = d.score != null;
                        return Expanded(
                          child: Column(
                            children: [
                              Text(
                                d.label,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.roboto(
                                  fontSize: 11.5,
                                  fontWeight: hasScore
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: hasScore
                                      ? BloomColors.textDark
                                      : BloomColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${d.date.day}',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.roboto(
                                  fontSize: 10.5,
                                  color: BloomColors.textMuted
                                      .withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── 2. Clickable Mental Health Tips Card (opens chat-reveal page) ─
        if (widget.showTipsCard)
          BloomGuidanceChatCard(
            key: const ValueKey('mental_health_chat_card'),
            title: 'Mental Health Tips',
            subtitle: tips.isNotEmpty
                ? tips.first
                : 'Gentle emotional care and mindfulness for this week',
            icon: Icons.psychology_rounded,
            messageCount: tips.length,
            theme: BloomGuidanceTheme.mentalHealth,
            onTap: () => openBloomGuidanceChat(
              context,
              title: 'Mental Health',
              headerTag: 'Week ${widget.week}\nMind & Mood',
              subtitle:
                  'Gentle emotional support and grounding tips tailored for Week ${widget.week}.',
              icon: Icons.psychology_rounded,
              messages: tips,
              theme: BloomGuidanceTheme.mentalHealth,
              bottomActionLabel: 'Book specialist',
              onBottomAction: () {
                Navigator.of(context).pop();
                _showTherapyBooking(context);
              },
            ),
          ),
      ],
    );
  }

  String _scoreLabel(double avg) {
    if (avg >= 3.5) return 'Feeling uplifted';
    if (avg >= 2.5) return 'Steady & balanced';
    return 'Taking it gentle';
  }

  int _moodToScore(String mood) {
    final m = mood.toLowerCase();
    if (m.contains('happy') ||
        m.contains('great') ||
        m.contains('energetic') ||
        m.contains('joy')) {
      return 4;
    }
    if (m.contains('calm') || m.contains('good') || m.contains('okay')) {
      return 3;
    }
    if (m.contains('tired') ||
        m.contains('anxious') ||
        m.contains('swing') ||
        m.contains('stress')) {
      return 2;
    }
    return 1;
  }

  void _showTherapyBooking(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => TherapyBookingSheet(week: widget.week),
    );
  }
}

class _DayMoodPoint {
  final DateTime date;
  final String label;
  final int? score; // 1..4

  const _DayMoodPoint({
    required this.date,
    required this.label,
    required this.score,
  });
}

class _MiniStepBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _MiniStepBtn({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFF0DDE4)),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? BloomColors.primary : const Color(0xFFD5C6CB),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.roboto(
            fontSize: 11,
            color: BloomColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _BloomMoodChartPainter extends CustomPainter {
  final List<_DayMoodPoint> days;

  const _BloomMoodChartPainter({required this.days});

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;

    // Subtle horizontal grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFFF3E6EB)
      ..strokeWidth = 1;
    for (int i = 0; i < 4; i++) {
      final y = size.height * (0.12 + i * 0.26);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final slotWidth = size.width / days.length;
    final List<Offset> points = [];

    for (int i = 0; i < days.length; i++) {
      final s = days[i].score;
      if (s == null) continue;
      final x = slotWidth * i + slotWidth / 2;
      final norm = (s - 1) / 3.0; // 0..1
      final y = size.height * (0.86 - norm * 0.72);
      points.add(Offset(x, y));
    }

    if (points.isEmpty) {
      // Soft baseline wave placeholder when no logs exist for this week
      final placeholderPaint = Paint()
        ..color = BloomColors.primary.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      final path = Path()
        ..moveTo(slotWidth / 2, size.height * 0.55)
        ..quadraticBezierTo(
          size.width * 0.35,
          size.height * 0.42,
          size.width * 0.55,
          size.height * 0.52,
        )
        ..quadraticBezierTo(
          size.width * 0.75,
          size.height * 0.62,
          size.width - slotWidth / 2,
          size.height * 0.48,
        );
      canvas.drawPath(path, placeholderPaint);
      return;
    }

    // Build smooth cubic curve through logged points
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final cx = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
    }

    // Soft rose area fill underneath
    if (points.length >= 2) {
      final areaPath = Path.from(linePath)
        ..lineTo(points.last.dx, size.height)
        ..lineTo(points.first.dx, size.height)
        ..close();
      final fillPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            BloomColors.primary.withValues(alpha: 0.22),
            BloomColors.primary.withValues(alpha: 0.0),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      canvas.drawPath(areaPath, fillPaint);

      final strokePaint = Paint()
        ..shader = const LinearGradient(
          colors: [BloomColors.primary, Color(0xFFFF7A90)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(linePath, strokePaint);
    }

    // Glowing data dots
    for (final pt in points) {
      canvas.drawCircle(
        pt,
        7,
        Paint()..color = BloomColors.primary.withValues(alpha: 0.18),
      );
      canvas.drawCircle(pt, 4.5, Paint()..color = Colors.white);
      canvas.drawCircle(pt, 3.2, Paint()..color = BloomColors.primary);
    }
  }

  @override
  bool shouldRepaint(covariant _BloomMoodChartPainter oldDelegate) =>
      oldDelegate.days != days;
}

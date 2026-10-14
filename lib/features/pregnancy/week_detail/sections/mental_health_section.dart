import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';

import '../../../../theme/bloom_theme.dart';
import '../../../../state/bloom_state.dart';
import '../../../../models/mood_log.dart';
import '../theme/week_detail_theme.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';
import '../components/internal_components.dart';
import '../widgets/week_detail_sheets.dart';

class MentalHealthSection extends StatelessWidget {
  final String text;
  final int week;

  const MentalHealthSection({Key? key, required this.text, required this.week})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 1. Get real data from BloomState
    final appState = context.watch<BloomState>();
    final allMoods = appState.moods;

    // 2. Extract last 7 days of logs ending today
    final now = DateTime.now();
    final last7Days = List.generate(7, (index) {
      final d = now.subtract(Duration(days: 6 - index));
      // Format YYYY-MM-DD
      final dateStr =
          "${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
      return _DayData(date: d, dateStr: dateStr);
    });

    // Populate scores
    for (var day in last7Days) {
      // Find log for this date
      final log = allMoods.firstWhere(
        (m) => m.date == day.dateStr,
        orElse: () => MoodLog(
            id: '', date: day.dateStr, mood: '', energy: 0, stress: 0, sleep: 0),
      );
      if (log.mood.isNotEmpty) {
        day.score = _moodToScore(log.mood);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The new Mood Analysis Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mood Analysis',
                style: AppTextStyles.sf(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2D3748),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'This week',
                    style: AppTextStyles.sf(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF4A5568),
                    ),
                  ),
                  Row(
                    children: [
                      _NavButton(icon: Icons.chevron_left_rounded),
                      const SizedBox(width: 8),
                      _NavButton(icon: Icons.chevron_right_rounded),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 30),
              
              // Custom Chart
              SizedBox(
                height: 200,
                width: double.infinity,
                child: CustomPaint(
                  painter: _MoodGraphPainter(days: last7Days),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Original text and therapy CTA
        SectionCard(
          title: 'Mental Health Tips',
          color: const Color(0xFFE85D75),
          emoji: '🧠',
          pattern: PatternType.wave,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: AppTextStyles.sf(
                  fontSize: 15,
                  color: BloomColors.textDark,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 16),
              TherapyBookingCard(onBook: () => _showTherapyBooking(context)),
            ],
          ),
        ),
      ],
    );
  }

  void _showTherapyBooking(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => TherapyBookingSheet(week: week),
    );
  }
}

class _DayData {
  final DateTime date;
  final String dateStr;
  int? score; // 1-5, null if not logged

  _DayData({required this.date, required this.dateStr, this.score});
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  const _NavButton({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: const BoxDecoration(
        color: Color(0xFFF0F4F8),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 18, color: const Color(0xFF718096)),
    );
  }
}

// Data Mapping
int _moodToScore(String mood) {
  final m = mood.toLowerCase();
  if (['happy', 'loving', 'loved', 'energetic', 'excited', 'frisky'].contains(m)) return 5;
  if (['calm', 'warm', 'focused', 'good'].contains(m)) return 4;
  if (['neutral', 'sleepy', 'tired', 'apathetic', 'confused', 'low energy', 'okay'].contains(m)) return 3;
  if (['sad', 'sick', 'irritated', 'depressed', 'anxious', 'bad'].contains(m)) return 2;
  if (['angry', 'stressed', 'mood swings', 'feeling guilty', 'obsessive thoughts', 'awful'].contains(m)) return 1;
  return 3;
}

Color _scoreToColor(int score) {
  switch (score) {
    case 5: return const Color(0xFF48BB78); // Great green
    case 4: return const Color(0xFF9AE6B4); // Good light green
    case 3: return const Color(0xFFECC94B); // Okay yellow
    case 2: return const Color(0xFF90CDF4); // Bad light blue
    case 1: return const Color(0xFF667EEA); // Awful blue
    default: return const Color(0xFFECC94B);
  }
}

// Custom Painter
class _MoodGraphPainter extends CustomPainter {
  final List<_DayData> days;

  _MoodGraphPainter({required this.days});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw horizontal grid lines (5 levels)
    final gridPaint = Paint()
      ..color = const Color(0xFFEDF2F7)
      ..strokeWidth = 1.5;
      
    final availableHeight = size.height - 30; // Leave 30px at bottom for labels
    final stepY = availableHeight / 4;

    for (int i = 0; i <= 4; i++) {
      final y = i * stepY;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // 2. Draw X-axis labels (MON, TUE...)
    final textPainter = TextPainter(textDirection: TextDirection.ltr, textAlign: TextAlign.center);
    final weekdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    
    final stepX = size.width / 6;

    for (int i = 0; i < 7; i++) {
      final dayName = weekdays[days[i].date.weekday - 1];
      final isToday = i == 6; // last day is today
      
      textPainter.text = TextSpan(
        text: dayName,
        style: AppTextStyles.sf(
          fontSize: 10,
          fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
          color: isToday ? const Color(0xFF2D3748) : const Color(0xFFA0AEC0),
          letterSpacing: 0.5,
        ),
      );
      textPainter.layout();
      final x = (i * stepX) - (textPainter.width / 2);
      textPainter.paint(canvas, Offset(x, size.height - 15));
    }

    // 3. Prepare data points
    final points = <Offset>[];
    final scores = <int>[];
    
    for (int i = 0; i < 7; i++) {
      if (days[i].score != null) {
        final score = days[i].score!;
        // Score 1 is bottom (y = availableHeight), Score 5 is top (y = 0)
        final y = availableHeight - ((score - 1) * stepY);
        final x = i * stepX;
        points.add(Offset(x, y));
        scores.add(score);
      }
    }

    // 4. Draw curved line if we have at least 2 points
    if (points.length >= 2) {
      final linePaint = Paint()
        ..color = const Color(0xFFCBD5E0) // Fallback color
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      // We'll use a simple cubic bezier interpolation
      final path = Path();
      path.moveTo(points[0].dx, points[0].dy);

      for (int i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        
        // Control points for smooth curve
        final cp1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
        final cp2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
        
        path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p1.dx, p1.dy);
      }
      
      // Draw a gradient line matching colors of nodes
      if (points.length > 1) {
         final colors = scores.map((s) => _scoreToColor(s)).toList();
         final stops = List.generate(points.length, (i) => points[i].dx / size.width);
         linePaint.shader = LinearGradient(
           colors: colors,
           stops: stops,
         ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      }

      canvas.drawPath(path, linePaint);
    }

    // 5. Draw flat custom faces at each node
    for (int i = 0; i < points.length; i++) {
      _drawFlatFace(canvas, points[i], scores[i]);
    }
  }

  void _drawFlatFace(Canvas canvas, Offset center, int score) {
    const radius = 14.0;
    
    // Background circle
    final bgPaint = Paint()
      ..color = _scoreToColor(score)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);
    
    // Face features color
    final faceColor = const Color(0xFF1A202C).withOpacity(0.7);
    final facePaint = Paint()
      ..color = faceColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final eyePaint = Paint()
      ..color = faceColor
      ..style = PaintingStyle.fill;

    // Eyes
    final leftEye = center + const Offset(-4.5, -3);
    final rightEye = center + const Offset(4.5, -3);
    
    // Specific tweaks based on score (1: Awful, 5: Great)
    if (score == 1) {
      // Angry/Awful eyes (drawn as slants)
      canvas.drawLine(leftEye + const Offset(-2, -1), leftEye + const Offset(2, 1), facePaint);
      canvas.drawLine(rightEye + const Offset(2, -1), rightEye + const Offset(-2, 1), facePaint);
    } else {
      // Normal circular eyes
      canvas.drawCircle(leftEye, 1.8, eyePaint);
      canvas.drawCircle(rightEye, 1.8, eyePaint);
    }

    // Mouth
    final mouthPath = Path();
    
    if (score == 5) {
      // Big smile
      mouthPath.moveTo(center.dx - 6, center.dy + 3);
      mouthPath.quadraticBezierTo(center.dx, center.dy + 9, center.dx + 6, center.dy + 3);
    } else if (score == 4) {
      // Small smile
      mouthPath.moveTo(center.dx - 4, center.dy + 4);
      mouthPath.quadraticBezierTo(center.dx, center.dy + 7, center.dx + 4, center.dy + 4);
    } else if (score == 3) {
      // Straight line
      mouthPath.moveTo(center.dx - 4, center.dy + 5);
      mouthPath.lineTo(center.dx + 4, center.dy + 5);
    } else if (score == 2) {
      // Small frown
      mouthPath.moveTo(center.dx - 4, center.dy + 6);
      mouthPath.quadraticBezierTo(center.dx, center.dy + 3, center.dx + 4, center.dy + 6);
    } else if (score == 1) {
      // Big frown
      mouthPath.moveTo(center.dx - 5, center.dy + 7);
      mouthPath.quadraticBezierTo(center.dx, center.dy + 1, center.dx + 5, center.dy + 7);
    }
    
    canvas.drawPath(mouthPath, facePaint);
  }

  @override
  bool shouldRepaint(covariant _MoodGraphPainter oldDelegate) {
    return true; 
  }
}

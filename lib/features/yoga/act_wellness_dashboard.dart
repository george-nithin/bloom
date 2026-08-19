import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import '../../state/yoga_state.dart';
import 'package:provider/provider.dart';

class WellnessDashboardScreen extends StatelessWidget {
  const WellnessDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final String phaseText = state.isPregnant
        ? 'Pregnancy Mode'
        : state.isPostpartum
            ? 'Postpartum Recovery'
            : 'Follicular Phase';
    final Color phaseColor = state.isPregnant
        ? const Color(0xFFE2F0CB)
        : state.isPostpartum
            ? const Color(0xFFFFDAC1)
            : const Color(0xFFDCEFD3);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Wellness Score',
            style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 20)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _buildScoreHero(phaseText, phaseColor),
            const SizedBox(height: 32),
            _buildSectionCards(),
            const SizedBox(height: 32),
            _buildAchievementsStrip(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreHero(String phaseText, Color phaseColor) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: phaseColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(phaseText,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 160,
            height: 160,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(160, 160),
                  painter: _ScorePainter(score: 85),
                ),
                const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('85',
                        style: TextStyle(
                            fontSize: 48, fontWeight: FontWeight.bold)),
                    Text('Excellent',
                        style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF4CAF50),
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Your holistic wellness is peaking today. Keep up the hydration and evening meditation!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.black87, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCards() {
    final sections = [
      ('Workout', '4/5 days', 0.8, const Color(0xFFB07FD4), '🏋️‍♀️'),
      ('Yoga', '60 min', 0.6, const Color(0xFFFCAE68), '🧘‍♀️'),
      ('Meditation', '15 min', 1.0, const Color(0xFF6BCB9B), '😌'),
      ('Water', '1.5L', 0.75, const Color(0xFF6B9FD4), '💧'),
      ('Sleep', '7.5h', 0.9, const Color(0xFF9059C3), '😴'),
      ('Nutrition', 'Good', 0.85, const Color(0xFFFF7E98), '🥗'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Metrics',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.4,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: sections.length,
          itemBuilder: (_, i) {
            final s = sections[i];
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(s.$5, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(s.$1,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14)),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Text(s.$2,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: s.$3,
                      backgroundColor: Colors.grey.withOpacity(0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(s.$4),
                      minHeight: 5,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAchievementsStrip() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Recent Badges',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('View all',
                style: TextStyle(
                    color: const Color(0xFFB07FD4),
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _badge('🏆', '7 Day Streak'),
              const SizedBox(width: 12),
              _badge('🧘‍♀️', 'Zen Master'),
              const SizedBox(width: 12),
              _badge('💧', 'Hydrated'),
              const SizedBox(width: 12),
              _badge('🔒', 'Locked', locked: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _badge(String emoji, String label, {bool locked = false}) {
    return Opacity(
      opacity: locked ? 0.5 : 1.0,
      child: Container(
        width: 100,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: locked
                  ? Colors.transparent
                  : const Color(0xFFB07FD4).withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _ScorePainter extends CustomPainter {
  final int score;
  _ScorePainter({required this.score});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;

    // Track
    final bgPaint = Paint()
      ..color = Colors.grey.withOpacity(0.1)
      ..strokeWidth = 16
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    // Gap at bottom for aesthetic
    const startAngle = math.pi * 0.75;
    const sweepAngle = math.pi * 1.5;
    
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    // Progress
    final progressPaint = Paint()
      ..strokeWidth = 16
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        colors: [Color(0xFFB07FD4), Color(0xFF6BCB9B)],
        startAngle: 0,
        endAngle: math.pi * 2,
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle * (score / 100),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_ScorePainter old) => old.score != score;
}

import 'dart:math' as math;
import 'package:flutter/material.dart';

class DailyProgressScreen extends StatelessWidget {
  const DailyProgressScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            const Text('Today',
                style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 20)),
            Text(
              '${_weekday(today.weekday)}, ${today.day} ${_month(today.month)}',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFFB07FD4), Color(0xFF9059C3)]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('🔥', style: TextStyle(fontSize: 14)),
                  SizedBox(width: 4),
                  Text('7 day streak',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _buildGoalRing(),
            const SizedBox(height: 24),
            _buildStatsGrid(),
            const SizedBox(height: 24),
            _buildCycleCard(),
            const SizedBox(height: 24),
            _buildWeeklyComparison(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalRing() {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Row(
        children: [
          SizedBox(
            width: 100,
            height: 100,
            child: CustomPaint(
              painter: _GoalRingPainter(progress: 0.72),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('72%',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 20)),
                    Text('goal', style: TextStyle(fontSize: 10, color: Colors.black54)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Daily Goal',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 12),
                _goalRow('🔥', '1,348 / 1,800 kcal', 0.75),
                const SizedBox(height: 8),
                _goalRow('😴', '7.5 hrs sleep', 0.93),
                const SizedBox(height: 8),
                _goalRow('💧', '1.2 / 2L water', 0.6),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _goalRow(String emoji, String label, double progress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(label,
                  style:
                      const TextStyle(fontSize: 12, color: Colors.black54)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey.withOpacity(0.15),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFB07FD4)),
            minHeight: 5,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    final stats = [
      ('🧘', 'Workout', '1 done', '30 min', const Color(0xFFD9C7F0)),
      ('🌅', 'Yoga', '1 done', '20 min', const Color(0xFFDCEFD3)),
      ('🔥', 'Calories', '348', 'burned', const Color(0xFFFFD1D9)),
      ('⏱', 'Active', '52', 'minutes', const Color(0xFFFBE4D6)),
      ('🧘‍♀️', 'Meditation', '10', 'minutes', const Color(0xFFD9C7F0)),
      ('👣', 'Steps', '6,240', 'today', const Color(0xFFDCEFD3)),
      ('😊', 'Mood', 'Good', 'today', const Color(0xFFFFDAC1)),
      ('💪', 'Streak', '7', 'days', const Color(0xFFFFF0E6)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Today's Activity",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            childAspectRatio: 0.85,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: stats.length,
          itemBuilder: (_, i) {
            final s = stats[i];
            return Container(
              decoration: BoxDecoration(
                color: s.$5,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.$1, style: const TextStyle(fontSize: 20)),
                    const Spacer(),
                    Text(s.$3,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(s.$4,
                        style: const TextStyle(
                            fontSize: 10, color: Colors.black54)),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCycleCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD1D9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Text('🩸', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Menstrual Phase',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                const Text(
                    'Day 2 • Low energy workouts recommended',
                    style: TextStyle(fontSize: 13, color: Colors.black54)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios,
              size: 14, color: Colors.black38),
        ],
      ),
    );
  }

  Widget _buildWeeklyComparison() {
    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final values = [0.6, 0.9, 0.4, 0.8, 0.7, 0.3, 0.72];
    final today = DateTime.now().weekday - 1; // 0-indexed

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('This Week',
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('View all',
                style: TextStyle(
                    color: const Color(0xFFB07FD4),
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(7, (i) {
              final isToday = i == today;
              final pct = i <= today ? values[i] : 0.0;
              return Column(
                children: [
                  Container(
                    width: 28,
                    height: 80,
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOut,
                      width: 16,
                      height: (pct * 80).clamp(4, 80),
                      decoration: BoxDecoration(
                        color: isToday
                            ? const Color(0xFFB07FD4)
                            : const Color(0xFFB07FD4).withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(days[i],
                      style: TextStyle(
                        fontSize: 11,
                        color: isToday
                            ? const Color(0xFFB07FD4)
                            : Colors.black38,
                        fontWeight: isToday
                            ? FontWeight.bold
                            : FontWeight.normal,
                      )),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  String _weekday(int w) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[w - 1];
  }

  String _month(int m) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[m - 1];
  }
}

class _GoalRingPainter extends CustomPainter {
  final double progress;
  _GoalRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    final bgPaint = Paint()
      ..color = const Color(0xFFB07FD4).withOpacity(0.12)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    final progressPaint = Paint()
      ..color = const Color(0xFFB07FD4)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_GoalRingPainter old) => old.progress != progress;
}

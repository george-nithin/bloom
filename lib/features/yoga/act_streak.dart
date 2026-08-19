import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../state/bloom_state.dart';
import '../../state/yoga_state.dart';
import 'package:provider/provider.dart';

class StreakScreen extends StatelessWidget {
  const StreakScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<YogaState>();
    // Extract unique dates from history
    final Set<String> uniqueDatesStr = state.yogaHistory
        .map((h) => h.completedAt.toIso8601String().split('T')[0])
        .toSet();
    final List<DateTime> historyDates = uniqueDatesStr
        .map((s) => DateTime.parse(s))
        .toList()
      ..sort((a, b) => b.compareTo(a));

    int currentStreak = _calculateCurrentStreak(historyDates);
    int longestStreak = _calculateLongestStreak(historyDates);
    DateTime? startDate = historyDates.isNotEmpty ? historyDates.last : null;

    final challenge = state.yogaWeeklyChallenges;
    int challengeDays = 7;
    int currentChallengeDay = 0;
    
    // Calculate current weekly challenge completion
    if (challenge.isNotEmpty) {
      final currentWeek = challenge.first.weekNumber;
      final weekDays = challenge.where((c) => c.weekNumber == currentWeek).toList();
      challengeDays = weekDays.length;
      for (var day in weekDays) {
        if (state.yogaHistory.any((h) => h.sessionId == day.sessionId)) {
          currentChallengeDay++;
        }
      }
    }

    final int streakDays = currentStreak;
    final int recordDays = longestStreak;
    final DateTime displayStartDate = startDate ?? DateTime.now();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero section with warm orange gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFF9A44), // Warm Orange
                    Color(0xFFFC6076), // Peach/Pinkish Orange
                    Colors.white,
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
              padding: const EdgeInsets.only(
                top: 60,
                left: 24,
                right: 24,
                bottom: 20,
              ),
              child: Column(
                children: [
                  // Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Streak",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 20,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // Flame Icon
                  SvgPicture.asset(
                    'assets/images/streak_flame.svg',
                    width: 120,
                    height: 120,
                  ),

                  const SizedBox(height: 16),

                  // Big Number
                  Text(
                    "$streakDays",
                    style: const TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.w900,
                      color: Color.fromARGB(255, 255, 244, 241),
                      height: 1.0,
                    ),
                  ),
                  const Text(
                    "days streak!",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color.fromARGB(255, 225, 7, 116),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Week row card
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.withOpacity(0.15),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildWeekDay('Su', true, 1),
                        _buildWeekDay('Mo', true, 2),
                        _buildWeekDay('Tu', true, 3),
                        _buildWeekDay('We', false, null),
                        _buildWeekDay('Th', false, null),
                        _buildWeekDay('Fr', false, null),
                        _buildWeekDay('Sa', false, null),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 20.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Streak challenge",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Challenge Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.withOpacity(0.2)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "$challengeDays days challenge",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              "Day $currentChallengeDay of $challengeDays",
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Progress Bar
                        Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.centerLeft,
                          children: [
                            Container(
                              height: 14,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF0E6),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            FractionallySizedBox(
                              widthFactor: currentChallengeDay / challengeDays,
                              child: Container(
                                height: 14,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFFAD4D),
                                      Color(0xFFF96A27),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),

                            // Markers
                            _buildProgressMarker(0.5, "7"), // Day 7
                            _buildProgressMarker(
                              currentChallengeDay / challengeDays,
                              "8",
                              isActive: true,
                            ),
                            _buildProgressMarker(1.0, "14"), // Day 14
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Stats Row
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.grey.withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                DateFormat('MMM d, yyyy').format(displayStartDate),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                "Streak started",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.grey.withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                "$recordDays days",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                "Streak record",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  const Text(
                    "Streak milestones",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Milestone Item
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF0E6),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              'assets/images/streak_flame.svg',
                              width: 24,
                              height: 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          "7 days streak",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: 80,
                          height: 6,
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekDay(String day, bool isFilled, int? num) {
    return Column(
      children: [
        Text(
          day,
          style: TextStyle(
            color: isFilled ? const Color(0xFFF96A27) : Colors.grey,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 34,
          height: 44,
          decoration: BoxDecoration(
            color: isFilled ? const Color(0xFFFFF0E6) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isFilled
                  ? const Color(0xFFFFAD4D)
                  : Colors.grey.withOpacity(0.2),
              width: isFilled ? 0 : 1.5,
            ),
          ),
          child: isFilled
              ? Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/images/streak_flame.svg',
                        width: 24,
                        height: 24,
                      ),
                      Text(
                        "$num",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              : null,
        ),
      ],
    );
  }

  Widget _buildProgressMarker(
    double factor,
    String text, {
    bool isActive = false}) {
    return Positioned(
      left: factor == 1.0 ? null : 0,
      right: factor == 1.0 ? 0 : null,
      child: factor != 1.0 && factor != 0.0
          ? FractionalTranslation(
              translation: Offset(factor * 10, 0), // rough positioning
              child: _markerBubble(text, isActive),
            )
          : _markerBubble(text, isActive),
    );
  }

  Widget _markerBubble(String text, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFF96A27) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive ? const Color(0xFFF96A27) : const Color(0xFFFFAD4D),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.calendar_today,
            size: 10,
            color: isActive ? Colors.white : const Color(0xFFFFAD4D),
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: isActive ? Colors.white : const Color(0xFFFFAD4D),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  int _calculateCurrentStreak(List<DateTime> sortedDatesDesc) {
    if (sortedDatesDesc.isEmpty) return 0;
    
    final today = DateTime.now();
    final todayStr = today.toIso8601String().split('T')[0];
    final yesterdayStr = today.subtract(const Duration(days: 1)).toIso8601String().split('T')[0];
    
    final datesStr = sortedDatesDesc.map((d) => d.toIso8601String().split('T')[0]).toList();
    
    if (!datesStr.contains(todayStr) && !datesStr.contains(yesterdayStr)) {
      return 0;
    }
    
    int streak = 0;
    DateTime currentCheck = datesStr.contains(todayStr) ? today : today.subtract(const Duration(days: 1));
    
    while (true) {
      final checkStr = currentCheck.toIso8601String().split('T')[0];
      if (datesStr.contains(checkStr)) {
        streak++;
        currentCheck = currentCheck.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  int _calculateLongestStreak(List<DateTime> sortedDatesDesc) {
    if (sortedDatesDesc.isEmpty) return 0;
    
    int maxStreak = 1;
    int currentRun = 1;
    
    for (int i = 0; i < sortedDatesDesc.length - 1; i++) {
      final d1 = sortedDatesDesc[i];
      final d2 = sortedDatesDesc[i + 1]; // earlier date since it's sorted descending
      
      final diff = d1.difference(d2).inDays;
      if (diff == 1) {
        currentRun++;
        if (currentRun > maxStreak) maxStreak = currentRun;
      } else {
        currentRun = 1;
      }
    }
    
    return maxStreak;
  }
}


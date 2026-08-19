import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../yoga/act_streak.dart';
import '../../data/mock_yoga_data.dart';

import '../../state/bloom_state.dart';
import 'package:provider/provider.dart';

class StreakOverviewCard extends StatelessWidget {
  const StreakOverviewCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    // Colors matching the dark red mockup
    const Color cardBgColor = Color(0xFF400A0A);
    const Color activeFlameBgColor = Color(0xFFF96A27);
    const Color inactiveFlameBgColor = Color(0xFF7A1515);
    const Color bottomPanelColor = Color(0xFFE63E32);
    
    final challengeList = state.yogaWeeklyChallenges;
    int daysCompleted = 0;
    int totalDays = 7;
    
    if (challengeList.isNotEmpty) {
      final currentWeek = challengeList.first.weekNumber;
      final weekDays = challengeList.where((c) => c.weekNumber == currentWeek).toList();
      totalDays = weekDays.length;
      for (var day in weekDays) {
        if (state.yogaHistory.any((h) => h.sessionId == day.sessionId)) {
          daysCompleted++;
        }
      }
    }
    final percentage = totalDays > 0 ? (daysCompleted / totalDays * 100).toInt() : 0;
    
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

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => StreakScreen()),
        );
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.only(top: 24, left: 24, right: 24, bottom: 20),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.local_fire_department_outlined,
                  color: Colors.white60,
                  size: 20,
                ),
                Column(
                  children: [
                    const Text(
                      "Yoga Streak",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "$daysCompleted of $totalDays goals this week • $percentage% completed",
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const Icon(
                  Icons.more_vert,
                  color: Colors.white60,
                  size: 20,
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            Divider(
              color: Colors.white.withValues(alpha: 0.1),
              thickness: 1,
            ),
            
            const SizedBox(height: 16),
            
            // Days Row (dynamic based on history)
            Builder(
              builder: (context) {
                final today = DateTime.now();
                // Sunday-based week start
                final weekStart = today.subtract(Duration(days: today.weekday == 7 ? 0 : today.weekday)); 
                
                final List<String> dayLabels = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
                List<Widget> dayCols = [];
                
                for (int i = 0; i < 7; i++) {
                  final dayDate = weekStart.add(Duration(days: i));
                  final dateStr = dayDate.toIso8601String().split('T')[0];
                  final isCompleted = uniqueDatesStr.contains(dateStr);
                  
                  dayCols.add(_buildDayCol(
                    dayLabels[i], 
                    isCompleted, 
                    isCompleted ? activeFlameBgColor : inactiveFlameBgColor,
                  ));
                }
                
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: dayCols,
                );
              },
            ),
            
            const SizedBox(height: 24),
            
            // Bottom Summary Box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: bottomPanelColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "$longestStreak days",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Longest streak",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                  
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "$currentStreak days",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Current streak",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  
                  // A small flame icon in a white circle for decoration
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/images/streak_flame.svg',
                        width: 20,
                        height: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCol(String label, bool isActive, Color bgColor) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: isActive ? 0.9 : 0.5),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: SvgPicture.asset(
              'assets/images/streak_flame.svg',
              width: 22,
              height: 22,
              colorFilter: isActive ? null : const ColorFilter.mode(Colors.white54, BlendMode.srcIn),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isActive ? "✓" : "-",
          style: TextStyle(
            color: Colors.white.withValues(alpha: isActive ? 0.9 : 0.4),
            fontSize: 12,
          ),
        ),
      ],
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


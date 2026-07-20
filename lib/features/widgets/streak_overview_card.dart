import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../yoga/act_streak.dart';
import '../../data/mock_yoga_data.dart';

class StreakOverviewCard extends StatelessWidget {
  const StreakOverviewCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Colors matching the dark red mockup
    const Color cardBgColor = Color(0xFF400A0A);
    const Color activeFlameBgColor = Color(0xFFF96A27);
    const Color inactiveFlameBgColor = Color(0xFF7A1515);
    const Color bottomPanelColor = Color(0xFFE63E32);
    
    final challenge = MockYogaData.mockWeeklyChallenge;
    final daysCompleted = challenge.daysCompleted;
    final totalDays = challenge.days.length;
    final percentage = (daysCompleted / totalDays * 100).toInt();

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const StreakScreen()),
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
            
            // Days Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: challenge.days.map((day) {
                return _buildDayCol(
                  day.dayName.substring(0, 3), 
                  day.isCompleted, 
                  day.isCompleted ? activeFlameBgColor : inactiveFlameBgColor
                );
              }).toList(),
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
                      const Text(
                        "11 days",
                        style: TextStyle(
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
                      const Text(
                        "3 days",
                        style: TextStyle(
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
}

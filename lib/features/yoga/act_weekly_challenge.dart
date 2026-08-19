import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import '../../state/yoga_state.dart';
import '../../models/yoga_models.dart';
import '../../models/exercise_model.dart';
import '../widgets/streak_overview_card.dart';
import 'act_daily_workout_overview.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class WeeklyChallengeScreen extends StatelessWidget {
  const WeeklyChallengeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<YogaState>();
    final challenges = state.yogaWeeklyChallenges;
    final currentWeek = challenges.isNotEmpty ? challenges.first.weekNumber : 1;
    final weekDays = challenges.whereType<YogaWeeklyChallenge>().where((c) => c.weekNumber == currentWeek).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: Text(
          'Weekly Challenge',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top: Yoga Streak
            StreakOverviewCard(),
            const SizedBox(height: 32),
            
            // Weekly Challenge Grid
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Week $currentWeek Challenges",
                  style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  "${weekDays.length} Days",
                  style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.85,
              ),
              itemCount: weekDays.length,
              itemBuilder: (context, index) {
                final day = weekDays[index];
                return _buildWeeklyChallengeDayCard(context, day);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyChallengeDayCard(BuildContext context, YogaWeeklyChallenge day) {
    // Check if completed today in history
    final isCompleted = context.read<BloomState>().yogaHistory.whereType<YogaHistoryRecord>().any((h) => 
        h.sessionId == day.sessionId && 
        h.completedAt.isAfter(DateTime.now().subtract(const Duration(hours: 24))));
        
    return GestureDetector(
      onTap: () {
        if (day.sessionId == null) return;
        final session = context.read<BloomState>().exercises.cast<Exercise?>().firstWhere((s) => s?.id == day.sessionId, orElse: () => null);
        if (session != null) {
          final hasImage = session.imageUrl.isNotEmpty || session.thumbnailUrl.isNotEmpty;
          final displayImage = session.imageUrl.isNotEmpty ? session.imageUrl : session.thumbnailUrl;
          final int durationMinutes = session.durationOptionsSeconds.isNotEmpty ? session.durationOptionsSeconds.first ~/ 60 : 0;
          // Temporarily mock it as a YogaWorkout for the player screen
          final workout = YogaWorkout(
            id: session.id,
            title: session.name,
            durationMinutes: durationMinutes,
            difficulty: session.difficulty.isNotEmpty ? session.difficulty : "Intermediate",
            calories: day.calories,
            equipment: session.equipmentRequired ? session.equipment.join(", ") : "Yoga Mat",
            illustration: hasImage ? displayImage : "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600&auto=format&fit=crop",
            exercises: [],
            isDailyChallenge: true,
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DailyWorkoutOverviewScreen(
                suggestedWorkout: workout,
              ),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isCompleted 
                ? [const Color(0xFF4CAF50), const Color(0xFF2E7D32)]
                : [const Color(0xFF2C2C2C), const Color(0xFF1A1A1A)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isCompleted ? Colors.green.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "Day ${day.dayNumber}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (isCompleted)
                  const Icon(Icons.check_circle, color: Colors.white, size: 20)
                else
                  const Icon(Icons.play_circle_fill, color: Colors.white, size: 20),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  day.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, color: Colors.white70, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      "${day.durationMinutes} min",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import '../../state/yoga_state.dart';
import '../../models/yoga_models.dart';
import '../../models/exercise_model.dart';
import '../widgets/streak_overview_card.dart';
import 'act_exercise_detail.dart';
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
          style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: Colors.black),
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
                  style: GoogleFonts.roboto(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  "${weekDays.length} Days",
                  style: GoogleFonts.roboto(fontSize: 14, color: Colors.grey[600]),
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
    final isCompleted = context.read<YogaState>().yogaHistory.whereType<YogaHistoryRecord>().any((h) => 
        h.sessionId == day.sessionId && 
        h.completedAt.isAfter(DateTime.now().subtract(const Duration(hours: 24))));
        
    return GestureDetector(
      onTap: () {
        final exercises = context.read<YogaState>().exercises;
        final targetId = day.exerciseId ?? day.sessionId;
        Exercise? session;
        if (targetId != null) {
          session = exercises.cast<Exercise?>().firstWhere(
              (s) => s?.id == targetId,
              orElse: () => null);
        }
        session ??= exercises.isNotEmpty
            ? exercises[(day.dayNumber - 1) % exercises.length]
            : null;

        if (session != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ExerciseDetailScreen(exercise: session!),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isCompleted ? Colors.green.withOpacity(0.25) : Colors.black.withOpacity(0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              if (day.imageUrl.startsWith('http'))
                Image.network(
                  day.imageUrl,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: isCompleted ? const Color(0xFF4CAF50) : const Color(0xFF2C2C2C),
                  ),
                )
              else
                Container(
                  color: isCompleted ? const Color(0xFF4CAF50) : const Color(0xFF2C2C2C),
                ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.2),
                      Colors.black.withOpacity(0.85),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            "Day ${day.dayNumber}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Icon(
                          isCompleted ? Icons.check_circle : Icons.bolt,
                          color: isCompleted ? const Color(0xFF26DE81) : const Color(0xFFFFCA57),
                          size: 18,
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          day.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              "${day.durationMinutes} mins",
                              style: const TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                            const Spacer(),
                            Text(
                              "+${day.xp} XP",
                              style: const TextStyle(
                                  color: Color(0xFFFFCA57),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


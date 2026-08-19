import 'package:flutter/material.dart';
import '../../models/yoga_models.dart';
import '../../data/mock_yoga_data.dart';
import 'act_workout_player.dart';
import '../../state/bloom_state.dart';
import '../../state/yoga_state.dart';
import 'act_daily_workout_overview.dart';
import '../../models/exercise_model.dart';
import 'package:provider/provider.dart';

class PregnancyYogaWeekScreen extends StatelessWidget {
  final PregnancyYogaWeek weekData;

  const PregnancyYogaWeekScreen({Key? key, required this.weekData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<YogaState>();
    final session = state.exercises.cast<Exercise?>().firstWhere((s) => s?.id == weekData.sessionId, orElse: () => null);
    final workouts = <YogaWorkout>[];
    if (session != null) {
      final hasImage = session.imageUrl.isNotEmpty || session.thumbnailUrl.isNotEmpty;
      final displayImage = session.imageUrl.isNotEmpty ? session.imageUrl : session.thumbnailUrl;
      final int durationMinutes = session.durationOptionsSeconds.isNotEmpty ? session.durationOptionsSeconds.first ~/ 60 : 0;
      workouts.add(YogaWorkout(
        id: session.id,
        title: session.name,
        durationMinutes: durationMinutes,
        difficulty: session.difficulty.isNotEmpty ? session.difficulty : "Intermediate",
        calories: 50,
        equipment: session.equipmentRequired ? session.equipment.join(", ") : "Yoga Mat",
        illustration: hasImage ? displayImage : "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600&auto=format&fit=crop",
        exercises: [],
      ));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(weekData.title, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Text(weekData.illustration, style: const TextStyle(fontSize: 80))),
            const SizedBox(height: 24),
            _buildInfoCard("Baby Development", weekData.babyDevelopment, Icons.child_care, const Color(0xFFDCEFD3)),
            const SizedBox(height: 16),
            _buildInfoCard("Mother's Tips", weekData.motherTips, Icons.favorite, const Color(0xFFFFD1D9)),
            const SizedBox(height: 16),
            _buildInfoCard("Safety Notice", weekData.safetyNotice, Icons.warning_amber, const Color(0xFFFFE0B2)),
            const SizedBox(height: 32),
            Text("Week ${weekData.week} Workouts", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...workouts.map((w) => _buildWorkoutCard(context, w)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String content, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 1.5)
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.black87, size: 20),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 8),
          Text(content, style: TextStyle(color: Colors.black87, height: 1.4)),
        ],
      ),
    );
  }

  Widget _buildWorkoutCard(BuildContext context, YogaWorkout workout) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => WorkoutPlayerScreen(workout: workout))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]
        ),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(color: const Color(0xFFE2F0CB), borderRadius: BorderRadius.circular(16)),
              child: Center(child: Text(workout.illustration, style: const TextStyle(fontSize: 40))),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(workout.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text("${workout.durationMinutes} min • Safe", style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFFB07FD4), borderRadius: BorderRadius.circular(12)),
                    child: Text("Start", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

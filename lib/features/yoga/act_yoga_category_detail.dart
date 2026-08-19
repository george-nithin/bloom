import 'package:flutter/material.dart';
import '../../models/yoga_models.dart';
import '../../data/mock_yoga_data.dart';
import '../../models/exercise_model.dart';
import 'act_workout_player.dart';

class YogaCategoryDetailScreen extends StatelessWidget {
  final YogaCategory category;
  final List<Exercise>? customSessions;

  const YogaCategoryDetailScreen({Key? key, required this.category, this.customSessions}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    List<dynamic> items = [];
    if (customSessions != null && customSessions!.isNotEmpty) {
      items = customSessions!;
    } else {
      items = MockYogaData.workouts.where((w) => w.categoryId == category.id).toList();
      if (items.isEmpty) items.addAll(MockYogaData.workouts); // fallback
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: const Color(0xFFFFF0E6),
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(category.title, style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              background: Center(child: Text(category.illustration, style: const TextStyle(fontSize: 80))),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("About this category", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(category.description, style: TextStyle(color: Colors.black87, height: 1.5)),
                  const SizedBox(height: 16),
                  Text("Benefits", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFFB07FD4))),
                  const SizedBox(height: 4),
                  Text(category.benefits, style: TextStyle(color: Colors.black87)),
                  const SizedBox(height: 24),
                  Text("Workouts (${category.workoutCount})", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ...items.map((item) {
                    if (item is Exercise) {
                      return _buildSessionCard(context, item);
                    } else {
                      return _buildWorkoutCard(context, item as YogaWorkout);
                    }
                  }).toList(),
                ],
              ),
            ),
          )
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
              decoration: BoxDecoration(color: const Color(0xFFFFF0E6), borderRadius: BorderRadius.circular(16)),
              child: Center(child: Text(workout.illustration, style: const TextStyle(fontSize: 40))),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(workout.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text("${workout.durationMinutes} min • ${workout.difficulty}", style: TextStyle(color: Colors.grey, fontSize: 12)),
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

  Widget _buildSessionCard(BuildContext context, Exercise session) {
    final hasImage = session.imageUrl.isNotEmpty || session.thumbnailUrl.isNotEmpty;
    final displayImage = session.imageUrl.isNotEmpty ? session.imageUrl : session.thumbnailUrl;
    final int durationMinutes = session.durationOptionsSeconds.isNotEmpty ? session.durationOptionsSeconds.first ~/ 60 : 0;
    // We map a Exercise to a Workout to reuse the player for now
    final tempWorkout = YogaWorkout(
      id: session.id,
      title: session.name,
      durationMinutes: durationMinutes,
      difficulty: session.difficulty.isNotEmpty ? session.difficulty : 'All Levels',
      calories: 100,
      equipment: session.equipmentRequired ? session.equipment.join(", ") : 'Mat',
      illustration: hasImage ? displayImage : '🧘',
      exercises: [],
    );
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => WorkoutPlayerScreen(workout: tempWorkout))),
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
              decoration: BoxDecoration(color: const Color(0xFFFFF0E6), borderRadius: BorderRadius.circular(16)),
              child: Center(
                child: hasImage
                  ? Image.network(displayImage, width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Text("🧘", style: TextStyle(fontSize: 40)))
                  : const Text("🧘", style: TextStyle(fontSize: 40))
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text("$durationMinutes min", style: TextStyle(color: Colors.grey, fontSize: 12)),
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
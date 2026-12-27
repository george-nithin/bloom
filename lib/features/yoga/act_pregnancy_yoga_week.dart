import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/exercise_model.dart';
import '../../models/yoga_models.dart';
import '../../state/yoga_state.dart';
import 'act_exercise_detail.dart';
import 'act_workout_session_player.dart';
import 'exercise_to_workout.dart';

class PregnancyYogaWeekScreen extends StatelessWidget {
  final PregnancyYogaWeek weekData;

  const PregnancyYogaWeekScreen({Key? key, required this.weekData})
      : super(key: key);

  List<Exercise> _resolveWeekWorkouts(YogaState state) {
    final pool = state.exercises;
    if (pool.isEmpty) return [];

    // Filter safe exercises
    final safe = pool.where((s) {
      final name = s.name.toLowerCase();
      final tags = s.womenWellnessTags.map((t) => t.toLowerCase()).toList();
      return name.contains('prenatal') ||
          name.contains('gentle') ||
          name.contains('relax') ||
          name.contains('stretch') ||
          name.contains('yin') ||
          tags.contains('prenatal') ||
          tags.contains('pregnancy_safe') ||
          s.intensity.toLowerCase() == 'low';
    }).toList();

    final source = safe.isNotEmpty ? safe : pool;
    // Rotate exercises based on weekNumber
    final index = (weekData.weekNumber - 1) % source.length;
    final list = <Exercise>[];

    for (int i = 0; i < 3; i++) {
      list.add(source[(index + i) % source.length]);
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<YogaState>();
    final workouts = _resolveWeekWorkouts(state);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Week ${weekData.weekNumber} Care & Workouts',
          style: const TextStyle(
              color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 17),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE2F0CB), Color(0xFFC5E1A5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Week ${weekData.weekNumber} Overview',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Color(0xFF2E7D32)),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Safe movement & wellness guidance for you and baby',
                          style: TextStyle(
                              color: Color(0xFF33691E), fontSize: 12, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text('🤰', style: TextStyle(fontSize: 48)),
                ],
              ),
            ),

            const SizedBox(height: 20),
            _buildInfoCard('Baby Development', weekData.babyDevelopment,
                Icons.child_care, const Color(0xFF81C784)),
            const SizedBox(height: 12),
            _buildInfoCard('Mother\'s Wellness Tips', weekData.motherTips,
                Icons.favorite_outline, const Color(0xFFFF8A80)),
            const SizedBox(height: 12),
            _buildInfoCard('Safety Notice', weekData.safetyNotice,
                Icons.warning_amber_rounded, const Color(0xFFFFB74D)),

            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Week ${weekData.weekNumber} Workouts',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    '🤰 Prenatal Safe',
                    style: TextStyle(
                        color: Color(0xFF2E7D32),
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Workouts List
            ...workouts.map((ex) => _buildWorkoutCard(context, ex)).toList(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(
      String title, String content, IconData icon, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.4), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF1E293B)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            content.isNotEmpty ? content : 'Take gentle care of your body today.',
            style: const TextStyle(
                color: Color(0xFF475569), fontSize: 12, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutCard(BuildContext context, Exercise session) {
    final img = session.imageUrl.isNotEmpty
        ? session.imageUrl
        : session.thumbnailUrl;
    final durationMin = session.durationOptionsSeconds.isNotEmpty
        ? session.durationOptionsSeconds.first ~/ 60
        : 15;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ExerciseDetailScreen(exercise: session),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: img.isEmpty
                  ? Container(
                      width: 80,
                      height: 80,
                      color: const Color(0xFFE2F0CB),
                      child: const Center(
                        child: Text('🤰', style: TextStyle(fontSize: 36)),
                      ),
                    )
                  : Image.network(
                      img,
                      key: ValueKey(img),
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 80,
                        height: 80,
                        color: const Color(0xFFE2F0CB),
                        child: const Center(
                          child: Text('🤰', style: TextStyle(fontSize: 36)),
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF1E293B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.timer_outlined,
                          size: 12, color: Colors.grey[400]),
                      const SizedBox(width: 4),
                      Text(
                        '$durationMin min',
                        style:
                            TextStyle(fontSize: 11, color: Colors.grey[600]),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF50).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Safe',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      final workout = exerciseToYogaWorkout(session);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              WorkoutSessionPlayerScreen(workout: workout),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFB07FD4), Color(0xFF9059C3)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.play_arrow_rounded,
                              color: Colors.white, size: 14),
                          SizedBox(width: 2),
                          Text(
                            'Start Workout',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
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
}

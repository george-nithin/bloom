import 'package:flutter/material.dart';
import '../../models/exercise_model.dart';
import '../../models/yoga_models.dart';
import 'act_daily_workout_overview.dart';
import '../../state/bloom_state.dart';
import '../../state/yoga_state.dart';
import 'package:provider/provider.dart';

class YogaPhaseDetailScreen extends StatelessWidget {
  final String phaseTitle;
  final Color color;
  final List<Exercise> allSessions;

  const YogaPhaseDetailScreen({Key? key, required this.phaseTitle, required this.color, required this.allSessions}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<YogaState>();
    String searchPhase = phaseTitle;
    if (phaseTitle.contains('Menstrual')) searchPhase = 'menstruation';
    else if (phaseTitle.contains('Follicular')) searchPhase = 'follicular';
    else if (phaseTitle.contains('Ovulation')) searchPhase = 'ovulation';
    else if (phaseTitle.contains('Luteal')) searchPhase = 'luteal';

    final sessions = allSessions.where((s) => 
      s.menstrualCycle.containsKey(searchPhase) && 
      s.menstrualCycle[searchPhase]!.status != 'avoid'
    ).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: color,
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(phaseTitle, style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              background: Container(
                color: color,
                child: Center(
                  child: Text("🌸", style: TextStyle(fontSize: 80)),
                ),
              ),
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
                  Text("Phase Focus", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("Listen to your body during this phase. Engage in gentle movements that promote circulation without draining energy.", style: TextStyle(color: Colors.black87, height: 1.5)),
                  const SizedBox(height: 24),
                  Text("Recommended Sessions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  if (sessions.isEmpty)
                    Text("No sessions found for this phase.", style: TextStyle(color: Colors.grey)),
                  ...sessions.map((s) => _buildSessionCard(context, s, searchPhase)).toList(),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSessionCard(BuildContext context, Exercise session, String phaseKey) {
    final hasImage = session.imageUrl.isNotEmpty || session.thumbnailUrl.isNotEmpty;
    final displayImage = session.imageUrl.isNotEmpty ? session.imageUrl : session.thumbnailUrl;
    final int durationMinutes = session.durationOptionsSeconds.isNotEmpty ? session.durationOptionsSeconds.first ~/ 60 : 0;
    final modification = session.menstrualCycle[phaseKey]?.modification ?? "";
    
    return GestureDetector(
      onTap: () {
        final workout = YogaWorkout(
          id: session.id,
          title: session.name,
          durationMinutes: durationMinutes,
          difficulty: session.difficulty.isNotEmpty ? session.difficulty : "Intermediate",
          calories: 100,
          equipment: session.equipmentRequired ? session.equipment.join(", ") : "Yoga Mat",
          illustration: hasImage ? displayImage : "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600&auto=format&fit=crop",
          exercises: [],
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DailyWorkoutOverviewScreen(
              suggestedWorkout: workout,
            ),
          ),
        );
      },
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
              decoration: BoxDecoration(
                color: color.withOpacity(0.5), 
                borderRadius: BorderRadius.circular(16),
                image: hasImage
                    ? DecorationImage(image: NetworkImage(displayImage), fit: BoxFit.cover)
                    : null
              ),
              child: !hasImage 
                ? const Center(child: Text('🧘‍♀️', style: TextStyle(fontSize: 40)))
                : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 12, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text("$durationMinutes min", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      const SizedBox(width: 12),
                      const Icon(Icons.local_fire_department_outlined, size: 12, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(session.difficulty, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                  if (modification.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      "Modification: $modification",
                      style: TextStyle(color: color, fontSize: 11, fontStyle: FontStyle.italic),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ]
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey.withOpacity(0.5), size: 16)
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/yoga_models.dart';
import '../../data/mock_yoga_data.dart';
import 'act_workout_player.dart';

class PregnancyYogaWeekScreen extends StatelessWidget {
  final PregnancyWeekData weekData;

  const PregnancyYogaWeekScreen({Key? key, required this.weekData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final workouts = MockYogaData.workouts.where((w) => w.pregnancyWeek == weekData.week).toList();
    if (workouts.isEmpty) workouts.addAll(MockYogaData.workouts.take(1));

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(weekData.title, style: GoogleFonts.outfit(color: Colors.black, fontWeight: FontWeight.bold)),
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
            Text("Week ${weekData.week} Workouts", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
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
              Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 8),
          Text(content, style: GoogleFonts.outfit(color: Colors.black87, height: 1.4)),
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
                  Text(workout.title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text("${workout.durationMinutes} min • Safe", style: GoogleFonts.outfit(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFFB07FD4), borderRadius: BorderRadius.circular(12)),
                    child: Text("Start", style: GoogleFonts.outfit(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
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

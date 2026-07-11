import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/yoga_models.dart';

class WorkoutSummaryScreen extends StatelessWidget {
  final YogaWorkout workout;

  const WorkoutSummaryScreen({Key? key, required this.workout}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text("🎉", style: TextStyle(fontSize: 80)),
              const SizedBox(height: 24),
              Text("Great Job!", style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text("You successfully completed ${workout.title}", style: GoogleFonts.outfit(fontSize: 16, color: Colors.black54), textAlign: TextAlign.center),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatCard("Time", "${workout.durationMinutes}m", Icons.timer),
                  _buildStatCard("Calories", "${workout.calories}", Icons.local_fire_department),
                  _buildStatCard("Exercises", "${workout.exercises.length}", Icons.fitness_center),
                ],
              ),
              const SizedBox(height: 60),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB07FD4),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))
                  ),
                  onPressed: () {
                    // Pop back to Yoga Home (need to pop multiple times ideally, but for now pop until home)
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  child: Text("CONTINUE", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))]
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFB07FD4), size: 32),
          const SizedBox(height: 12),
          Text(value, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title, style: GoogleFonts.outfit(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }
}

import os

program_code = """import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/yoga_models.dart';
import '../../data/mock_yoga_data.dart';
import 'pregnancy_yoga_week_screen.dart';

class PregnancyYogaProgramScreen extends StatelessWidget {
  final String trimester;

  const PregnancyYogaProgramScreen({Key? key, required this.trimester}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Generate a list of weeks based on trimester just for UI demo purposes
    int startWeek = trimester == 'First Trimester' ? 1 : trimester == 'Second Trimester' ? 14 : 28;
    int endWeek = trimester == 'First Trimester' ? 13 : trimester == 'Second Trimester' ? 27 : 40;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(trimester, style: GoogleFonts.outfit(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFE2F0CB), Color(0xFFD4E8B0)]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Your Journey", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
                          const SizedBox(height: 8),
                          Text("Stay active safely during your $trimester. Choose your current week below.", style: GoogleFonts.outfit(color: Colors.black54)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text("🤰", style: TextStyle(fontSize: 50)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text("Select Week", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: (endWeek - startWeek) + 1,
              itemBuilder: (context, index) {
                int weekNum = startWeek + index;
                // Find matching mock data if any
                PregnancyWeekData? weekData;
                try {
                  weekData = MockYogaData.pregnancyWeeks.firstWhere((w) => w.week == weekNum);
                } catch (e) {
                  // create dummy if missing
                  weekData = PregnancyWeekData(
                    week: weekNum,
                    title: 'Week $weekNum',
                    babyDevelopment: 'Your baby is growing beautifully.',
                    motherTips: 'Remember to stay hydrated and listen to your body.',
                    safetyNotice: 'Stop if you feel any pain or dizziness.',
                    illustration: '👶',
                  );
                }

                return GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PregnancyYogaWeekScreen(weekData: weekData!))),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2))]
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F0F0),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(child: Text("$weekNum", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 20))),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text("Week $weekNum of Pregnancy", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w500)),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.grey)
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
"""

week_code = """import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/yoga_models.dart';
import '../../data/mock_yoga_data.dart';
import 'workout_player_screen.dart';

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
        padding: const EdgeInsets.all(20),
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
      padding: const EdgeInsets.all(16),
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
        padding: const EdgeInsets.all(16),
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
"""

with open("lib/screens/yoga/pregnancy_yoga_program_screen.dart", "w") as f:
    f.write(program_code)

with open("lib/screens/yoga/pregnancy_yoga_week_screen.dart", "w") as f:
    f.write(week_code)

print("Pregnancy screens created.")

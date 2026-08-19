import 'package:flutter/material.dart';
import '../../models/yoga_models.dart';
import '../../data/mock_yoga_data.dart';
import 'act_pregnancy_yoga_week.dart';
import '../../state/bloom_state.dart';
import '../../state/yoga_state.dart';
import 'package:provider/provider.dart';

class PregnancyYogaProgramScreen extends StatelessWidget {
  final String trimester;

  const PregnancyYogaProgramScreen({Key? key, required this.trimester}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<YogaState>();
    // Generate a list of weeks based on trimester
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
        title: Text(trimester, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                padding: const EdgeInsets.all(12),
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
                          const Text("Your Journey", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
                          const SizedBox(height: 8),
                          Text("Stay active safely during your $trimester. Choose your current week below.", style: const TextStyle(color: Colors.black54)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text("🤰", style: TextStyle(fontSize: 50)),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text("Select Week", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: (endWeek - startWeek) + 1,
              itemBuilder: (context, index) {
                int weekNum = startWeek + index;
                // Find matching Supabase data
                PregnancyYogaWeek? weekData;
                try {
                  weekData = state.pregnancyYogaWeeks.whereType<PregnancyYogaWeek>().firstWhere((w) => w.weekNumber == weekNum);
                } catch (e) {
                  // create dummy if missing
                  weekData = PregnancyYogaWeek(
                    weekNumber: weekNum,
                    title: 'Week $weekNum',
                    babyDevelopment: 'Your baby is growing beautifully.',
                    motherTips: 'Remember to stay hydrated and listen to your body.',
                    safetyNotice: 'Stop if you feel any pain or dizziness.',
                    illustration: '👶',
                  );
                }

                return GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PregnancyYogaWeekScreen(weekData: weekData!, ))),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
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
                          child: Center(child: Text("$weekNum", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20))),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text("Week $weekNum of Pregnancy", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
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

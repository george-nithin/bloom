import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import '../../models/yoga_models.dart';
import '../../data/mock_yoga_data.dart';
import 'act_yoga_phase_detail.dart';
import 'act_yoga_category_detail.dart';
import 'act_pregnancy_yoga_program.dart';
import 'act_workout_player.dart';

class YogaHomeScreen extends StatefulWidget {
  final BloomState state;
  const YogaHomeScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<YogaHomeScreen> createState() => _YogaHomeScreenState();
}

class _YogaHomeScreenState extends State<YogaHomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Yoga",
          style: GoogleFonts.outfit(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 24),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildDailyChallenge(),
            _buildSearchBar(),
            _buildPhaseCarousel(),
            _buildPregnancyCarousel(),
            _buildGeneralWorkouts(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Find your center today ✨",
            style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          // Continue last session could go here
        ],
      ),
    );
  }

  Widget _buildDailyChallenge() {
    final challenge = MockYogaData.workouts.firstWhere((w) => w.isDailyChallenge, orElse: () => MockYogaData.workouts.first);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Daily Challenge", style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => WorkoutPlayerScreen(workout: challenge)));
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFB07FD4), Color(0xFF9059C3)]),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: const Color(0xFFB07FD4).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))
                ]
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Don't let today's challenge slip away!", style: GoogleFonts.outfit(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 8),
                        Text(challenge.title, style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.timer_outlined, color: Colors.white, size: 16),
                            const SizedBox(width: 4),
                            Text("${challenge.durationMinutes} min", style: GoogleFonts.outfit(color: Colors.white)),
                            const SizedBox(width: 12),
                            const Icon(Icons.local_fire_department_outlined, color: Colors.white, size: 16),
                            const SizedBox(width: 4),
                            Text("${challenge.calories} kcal", style: GoogleFonts.outfit(color: Colors.white)),
                          ],
                        )
                      ],
                    ),
                  ),
                  Container(
                    height: 50,
                    width: 50,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Icon(Icons.play_arrow, color: Color(0xFF9059C3)),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: "Search yoga poses, workouts, breathing...",
          hintStyle: GoogleFonts.outfit(color: Colors.grey),
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(vertical: 0)
        ),
      ),
    );
  }

  Widget _buildPhaseCarousel() {
    final phases = [
      {'title': 'Menstrual Phase', 'desc': 'Gentle stretching & rest', 'color': const Color(0xFFFFD1D9), 'icon': '🩸'},
      {'title': 'Follicular Phase', 'desc': 'Energy building flow', 'color': const Color(0xFFDCEFD3), 'icon': '🌱'},
      {'title': 'Ovulation Phase', 'desc': 'High energy power yoga', 'color': const Color(0xFFD9C7F0), 'icon': '✨'},
      {'title': 'Luteal Phase', 'desc': 'Calming & restorative', 'color': const Color(0xFFFBE4D6), 'icon': '🍂'},
    ];

    return _buildSection(
      title: "Yoga by Menstrual Cycle Phase",
      child: SizedBox(
        height: 160,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: phases.length,
          itemBuilder: (context, index) {
            final phase = phases[index];
            return GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => YogaPhaseDetailScreen(
                  phaseTitle: phase['title'] as String, 
                  color: phase['color'] as Color,
                  allSessions: widget.state.yogaSessions,
                )));
              },
              child: Container(
                width: 140,
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: phase['color'] as Color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(phase['icon'] as String, style: const TextStyle(fontSize: 32)),
                    const Spacer(),
                    Text(phase['title'] as String, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(phase['desc'] as String, style: GoogleFonts.outfit(fontSize: 12, color: Colors.black54), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPregnancyCarousel() {
    return _buildSection(
      title: "Pregnancy Yoga",
      child: SizedBox(
        height: 140,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: 3,
          itemBuilder: (context, index) {
            final trimesters = ['First Trimester', 'Second Trimester', 'Third Trimester'];
            final colors = [const Color(0xFFE2F0CB), const Color(0xFFFFDAC1), const Color(0xFFFFB7B2)];
            return GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => PregnancyYogaProgramScreen(trimester: trimesters[index])));
              },
              child: Container(
                width: 200,
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors[index],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Text("🤰", style: TextStyle(fontSize: 40)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(trimesters[index], style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text("Safe Workouts", style: GoogleFonts.outfit(fontSize: 12, color: Colors.black54)),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildGeneralWorkouts() {
    final Map<String, List<dynamic>> categoryMap = {};
    for (var session in widget.state.yogaSessions) {
      final catName = session.category?.isNotEmpty == true ? session.category! : 'General';
      categoryMap.putIfAbsent(catName, () => []).add(session);
    }
    
    final categories = categoryMap.keys.toList();

    return _buildSection(
      title: "General & Categorized Yoga",
      child: SizedBox(
        height: 120,
        child: categories.isEmpty ? const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text("No sessions available yet."),
        ) : ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final catTitle = categories[index];
            final sessions = categoryMap[catTitle]!;
            
            return GestureDetector(
              onTap: () {
                // We map this to a mock category just to use the existing screen, 
                // but ideally YogaCategoryDetailScreen takes the string and the state
                final tempCat = YogaCategory(
                  id: catTitle,
                  title: catTitle,
                  description: 'Workouts in $catTitle category.',
                  illustration: '🧘',
                  benefits: 'Various physical and mental benefits.',
                  workoutCount: sessions.length,
                  durationRange: '10-30 min'
                );
                Navigator.push(context, MaterialPageRoute(builder: (context) => YogaCategoryDetailScreen(category: tempCat, customSessions: sessions.cast())));
              },
              child: Container(
                width: 240,
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.withOpacity(0.2))
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0E6),
                        borderRadius: BorderRadius.circular(16)
                      ),
                      child: const Center(child: Text("🧘", style: TextStyle(fontSize: 30))),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(catTitle, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text("${sessions.length} Workouts", style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                Text("See All", style: GoogleFonts.outfit(color: const Color(0xFFB07FD4), fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

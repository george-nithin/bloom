import 'package:flutter/material.dart';
import '../../models/yoga_models.dart';
import '../../data/mock_yoga_data.dart';
import 'act_daily_workout_overview.dart';
import '../../state/bloom_state.dart';
import '../../state/yoga_state.dart';
import '../../models/exercise_model.dart';
import 'package:provider/provider.dart';

class SavedWorkoutsScreen extends StatefulWidget {
  const SavedWorkoutsScreen({Key? key}) : super(key: key);

  @override
  State<SavedWorkoutsScreen> createState() => _SavedWorkoutsScreenState();
}

class _SavedWorkoutsScreenState extends State<SavedWorkoutsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<YogaState>();
    final savedWorkouts = context.read<BloomState>().yogaSavedSessions.whereType<YogaSavedSession>().map((saved) {
      final sessions = context.read<BloomState>().exercises.whereType<Exercise>();
      final s = sessions.any((s) => s.id == saved.sessionId) ? sessions.firstWhere((s) => s.id == saved.sessionId) : null;
      if (s == null) return null;
      
      final hasImage = s.imageUrl.isNotEmpty || s.thumbnailUrl.isNotEmpty;
      final displayImage = s.imageUrl.isNotEmpty ? s.imageUrl : s.thumbnailUrl;
      final int durationMinutes = s.durationOptionsSeconds.isNotEmpty ? s.durationOptionsSeconds.first ~/ 60 : 0;
      
      return YogaWorkout(
        id: s.id,
        title: s.name,
        durationMinutes: durationMinutes,
        difficulty: s.difficulty.isNotEmpty ? s.difficulty : "Intermediate",
        calories: 50,
        equipment: s.equipmentRequired ? s.equipment.join(", ") : "Yoga Mat",
        illustration: hasImage ? displayImage : "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600&auto=format&fit=crop",
        exercises: [],
      );
    }).whereType<YogaWorkout>().toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Saved',
            style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 20)),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          labelColor: const Color(0xFFB07FD4),
          unselectedLabelColor: Colors.black54,
          indicatorColor: const Color(0xFFB07FD4),
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Favorites'),
            Tab(text: 'Downloads'),
            Tab(text: 'Recent'),
            Tab(text: 'Collections'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildWorkoutGrid(savedWorkouts),
          _buildWorkoutGrid([]), // Empty state
          _buildWorkoutGrid(savedWorkouts.reversed.toList()),
          _buildCollectionsTab(),
        ],
      ),
    );
  }

  Widget _buildWorkoutGrid(List<YogaWorkout> workouts) {
    if (workouts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📂', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            const Text('Nothing saved yet',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
            const SizedBox(height: 8),
            const Text('Save workouts to find them here quickly',
                style: TextStyle(fontSize: 14, color: Colors.black54)),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Explore Workouts'),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: workouts.length,
      itemBuilder: (context, i) {
        final w = workouts[i];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DailyWorkoutOverviewScreen(
                  suggestedWorkout: w,
                ),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFFF5F0FF),
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    child: Stack(
                      children: [
                        Center(
                            child: Text(w.illustration,
                                style: const TextStyle(fontSize: 48))),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.8),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.favorite,
                                size: 16, color: Color(0xFFB07FD4)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          w.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const Spacer(),
                        Text(
                          '${w.durationMinutes} min • ${w.difficulty}',
                          style: const TextStyle(
                              fontSize: 11, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCollectionsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _collectionCard('Morning Flows', '4 workouts', '🌅', const Color(0xFFDCEFD3)),
        const SizedBox(height: 12),
        _collectionCard('Deep Sleep', '2 workouts', '😴', const Color(0xFFD9C7F0)),
        const SizedBox(height: 12),
        _collectionCard('Desk Relief', '3 workouts', '🪑', const Color(0xFFFFD1D9)),
        const SizedBox(height: 24),
        Center(
          child: TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add, color: Color(0xFFB07FD4)),
            label: const Text('Create Collection',
                style: TextStyle(color: Color(0xFFB07FD4))),
          ),
        ),
      ],
    );
  }

  Widget _collectionCard(
      String title, String subtitle, String emoji, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 24))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style:
                        const TextStyle(fontSize: 13, color: Colors.black54)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.black38),
        ],
      ),
    );
  }
}

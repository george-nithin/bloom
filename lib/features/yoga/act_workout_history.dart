import 'package:flutter/material.dart';
import '../../models/yoga_models.dart';
import '../../models/exercise_model.dart';
import 'act_workout_session_player.dart';
import '../../state/bloom_state.dart';
import '../../state/yoga_state.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class WorkoutHistoryScreen extends StatefulWidget {
  const WorkoutHistoryScreen({Key? key}) : super(key: key);

  @override
  State<WorkoutHistoryScreen> createState() => _WorkoutHistoryScreenState();
}

class _WorkoutHistoryScreenState extends State<WorkoutHistoryScreen> {
  bool _isCalendarView = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<YogaState>();
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'History',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isCalendarView ? Icons.list : Icons.calendar_month,
              color: Colors.black54,
            ),
            onPressed: () => setState(() => _isCalendarView = !_isCalendarView),
          ),
        ],
      ),
      body: _isCalendarView ? _buildCalendarView() : _buildListView(),
    );
  }

  Widget _buildListView() {
    final history = context.read<YogaState>().yogaHistory;

    if (history.isEmpty) {
      return const Center(child: Text("No history available."));
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: history.length,
      itemBuilder: (context, i) {
        final record = history[i];
        final session = context
            .read<YogaState>()
            .exercises
            .cast<Exercise?>()
            .firstWhere((s) => s?.id == record.sessionId, orElse: () => null);
        if (session == null) return const SizedBox.shrink();

        final date = DateFormat('MMM d, h:mm a').format(record.completedAt);
        final int durationMinutes = session.durationOptionsSeconds.isNotEmpty
            ? session.durationOptionsSeconds.first ~/ 60
            : 0;
        final mood = '😊'; // Default mood for now

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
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
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F0FF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child:
                            (session.imageUrl.isNotEmpty ||
                                session.thumbnailUrl.isNotEmpty)
                            ? Image.network(
                                session.imageUrl.isNotEmpty
                                    ? session.imageUrl
                                    : session.thumbnailUrl,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Text(
                                  "🧘",
                                  style: TextStyle(fontSize: 32),
                                ),
                              )
                            : const Text("🧘", style: TextStyle(fontSize: 32)),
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
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.timer_outlined,
                                size: 14,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${record.durationMinutes} min',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Icon(
                                Icons.local_fire_department_outlined,
                                size: 14,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${record.caloriesBurned} kcal',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCEFD3),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  session.category,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(mood, style: const TextStyle(fontSize: 18)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) {
                              final int durationMinutes =
                                  session.durationOptionsSeconds.isNotEmpty
                                  ? session.durationOptionsSeconds.first ~/ 60
                                  : 0;
                              final hasImage =
                                  session.imageUrl.isNotEmpty ||
                                  session.thumbnailUrl.isNotEmpty;
                              final displayImage = session.imageUrl.isNotEmpty
                                  ? session.imageUrl
                                  : session.thumbnailUrl;
                              return WorkoutSessionPlayerScreen(
                                workout: YogaWorkout(
                                  id: session.id,
                                  title: session.name,
                                  durationMinutes: durationMinutes,
                                  difficulty: session.difficulty.isNotEmpty
                                      ? session.difficulty
                                      : "Intermediate",
                                  calories: record.caloriesBurned,
                                  equipment: session.equipmentRequired
                                      ? session.equipment.join(", ")
                                      : "Yoga Mat",
                                  illustration: hasImage
                                      ? displayImage
                                      : "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600&auto=format&fit=crop",
                                  exercises: [],
                                ),
                              );
                            },
                          ),
                        );
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F0FF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.refresh,
                          color: Color(0xFFB07FD4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCalendarView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📅', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text(
            'Calendar View coming soon!',
            style: TextStyle(fontSize: 18, color: Colors.black54),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () => setState(() => _isCalendarView = false),
            child: const Text('Back to List View'),
          ),
        ],
      ),
    );
  }
}

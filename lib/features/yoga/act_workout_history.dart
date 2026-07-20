import 'package:flutter/material.dart';
import '../../models/yoga_models.dart';
import '../../data/mock_yoga_data.dart';
import 'act_workout_session_player.dart';

class WorkoutHistoryScreen extends StatefulWidget {
  const WorkoutHistoryScreen({Key? key}) : super(key: key);

  @override
  State<WorkoutHistoryScreen> createState() => _WorkoutHistoryScreenState();
}

class _WorkoutHistoryScreenState extends State<WorkoutHistoryScreen> {
  bool _isCalendarView = false;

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
        title: const Text('History',
            style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 20)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isCalendarView ? Icons.list : Icons.calendar_month,
              color: Colors.black54,
            ),
            onPressed: () =>
                setState(() => _isCalendarView = !_isCalendarView),
          ),
        ],
      ),
      body: _isCalendarView ? _buildCalendarView() : _buildListView(),
    );
  }

  Widget _buildListView() {
    // Group history by month (mock data)
    final history = [
      {'date': 'Today, 8:30 AM', 'workout': MockYogaData.workouts[0], 'mood': '😊'},
      {'date': 'Yesterday, 6:00 PM', 'workout': MockYogaData.workouts[1], 'mood': '😴'},
      {'date': 'Mon, Jul 12', 'workout': MockYogaData.workouts[2], 'mood': '🙂'},
      {'date': 'Sat, Jul 10', 'workout': MockYogaData.workouts[0], 'mood': '🤩'},
      {'date': 'Thu, Jul 8', 'workout': MockYogaData.workouts[1], 'mood': '😊'},
    ];

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: history.length,
      itemBuilder: (context, i) {
        final item = history[i];
        final w = item['workout'] as YogaWorkout;
        final date = item['date'] as String;
        final mood = item['mood'] as String;

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(date,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600])),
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
                        offset: const Offset(0, 4)),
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
                          child: Text(w.illustration,
                              style: const TextStyle(fontSize: 32))),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(w.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.timer_outlined,
                                  size: 14, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text('${w.durationMinutes} min',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600])),
                              const SizedBox(width: 12),
                              Icon(Icons.local_fire_department_outlined,
                                  size: 14, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text('${w.calories} kcal',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600])),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCEFD3),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text('Follicular',
                                    style: TextStyle(
                                        fontSize: 10, color: Colors.black87)),
                              ),
                              const Spacer(),
                              Text(mood,
                                  style: const TextStyle(fontSize: 18)),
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
                              builder: (_) =>
                                  WorkoutSessionPlayerScreen(workout: w)),
                        );
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F0FF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.refresh,
                            color: Color(0xFFB07FD4)),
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
          const Text('Calendar View coming soon!',
              style: TextStyle(fontSize: 18, color: Colors.black54)),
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

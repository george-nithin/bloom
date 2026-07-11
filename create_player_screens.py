import os

player_code = """import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import '../../models/yoga_models.dart';
import 'workout_summary_screen.dart';

class WorkoutPlayerScreen extends StatefulWidget {
  final YogaWorkout workout;

  const WorkoutPlayerScreen({Key? key, required this.workout}) : super(key: key);

  @override
  State<WorkoutPlayerScreen> createState() => _WorkoutPlayerScreenState();
}

class _WorkoutPlayerScreenState extends State<WorkoutPlayerScreen> {
  int _currentIndex = 0;
  bool _isPlaying = false;
  int _timeRemaining = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.workout.exercises.isNotEmpty) {
      _timeRemaining = widget.workout.exercises[_currentIndex].durationSeconds;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    if (_isPlaying) return;
    setState(() => _isPlaying = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_timeRemaining > 0) {
          _timeRemaining--;
        } else {
          _nextExercise();
        }
      });
    });
  }

  void _pauseTimer() {
    setState(() => _isPlaying = false);
    _timer?.cancel();
  }

  void _nextExercise() {
    _timer?.cancel();
    if (_currentIndex < widget.workout.exercises.length - 1) {
      setState(() {
        _currentIndex++;
        _timeRemaining = widget.workout.exercises[_currentIndex].durationSeconds;
        _isPlaying = false; // Auto-pause between exercises
      });
    } else {
      _finishWorkout();
    }
  }

  void _prevExercise() {
    _timer?.cancel();
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _timeRemaining = widget.workout.exercises[_currentIndex].durationSeconds;
        _isPlaying = false;
      });
    }
  }

  void _finishWorkout() {
    _timer?.cancel();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => WorkoutSummaryScreen(workout: widget.workout)),
    );
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.workout.exercises.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.workout.title)),
        body: const Center(child: Text("No exercises found in this workout.")),
      );
    }

    final currentEx = widget.workout.exercises[_currentIndex];
    final progress = 1 - (_timeRemaining / currentEx.durationSeconds);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Exercise ${_currentIndex + 1}/${widget.workout.exercises.length}", style: GoogleFonts.outfit(color: Colors.black, fontSize: 16)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 250,
                    height: 250,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      backgroundColor: Colors.grey[300],
                      color: const Color(0xFFB07FD4),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(currentEx.illustration, style: const TextStyle(fontSize: 80)),
                      const SizedBox(height: 16),
                      Text(_formatTime(_timeRemaining), style: GoogleFonts.outfit(fontSize: 40, fontWeight: FontWeight.bold, color: const Color(0xFFB07FD4))),
                    ],
                  )
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))]
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(currentEx.title, style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text(
                  currentEx.instructions,
                  style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[700], height: 1.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.skip_previous, size: 36, color: Colors.grey),
                      onPressed: _prevExercise,
                    ),
                    GestureDetector(
                      onTap: _isPlaying ? _pauseTimer : _startTimer,
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: const Color(0xFFB07FD4),
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: const Color(0xFFB07FD4).withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))]
                        ),
                        child: Icon(
                          _isPlaying ? Icons.pause : Icons.play_arrow,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.skip_next, size: 36, color: Colors.grey),
                      onPressed: _nextExercise,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _finishWorkout,
                  child: Text("FINISH WORKOUT", style: GoogleFonts.outfit(color: const Color(0xFFB07FD4), fontWeight: FontWeight.bold)),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
"""

summary_code = """import 'package:flutter/material.dart';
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
          padding: const EdgeInsets.all(24),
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
      padding: const EdgeInsets.all(16),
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
"""

with open("lib/screens/yoga/workout_player_screen.dart", "w") as f:
    f.write(player_code)

with open("lib/screens/yoga/workout_summary_screen.dart", "w") as f:
    f.write(summary_code)

print("Player screens created.")

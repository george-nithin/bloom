import 'package:flutter/material.dart';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import '../../models/yoga_models.dart';
import 'act_workout_summary.dart';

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
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    if (widget.workout.exercises.isNotEmpty) {
      _timeRemaining = widget.workout.exercises[_currentIndex].durationSeconds;
    }
    _initAudio();
  }

  Future<void> _initAudio() async {
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    final isYoga = widget.workout.title.toLowerCase().contains('yoga') || widget.workout.categoryId == 'c1';
    final assetPath = isYoga ? 'audio/calm_yoga.wav' : 'audio/workout_music.wav';
    await _audioPlayer.setSourceAsset(assetPath);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _startTimer() {
    if (_isPlaying) return;
    setState(() => _isPlaying = true);
    _audioPlayer.resume();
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
    _audioPlayer.pause();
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
    _audioPlayer.stop();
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
        title: Text("Exercise ${_currentIndex + 1}/${widget.workout.exercises.length}", style: TextStyle(color: Colors.black, fontSize: 16)),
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
                      Text(_formatTime(_timeRemaining), style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: const Color(0xFFB07FD4))),
                    ],
                  )
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))]
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(currentEx.title, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text(
                  currentEx.instructions,
                  style: TextStyle(fontSize: 16, color: Colors.grey[700], height: 1.5),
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
                  child: Text("FINISH WORKOUT", style: TextStyle(color: const Color(0xFFB07FD4), fontWeight: FontWeight.bold)),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

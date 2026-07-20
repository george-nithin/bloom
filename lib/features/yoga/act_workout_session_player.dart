import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/yoga_models.dart';
import 'act_workout_completion.dart';

class WorkoutSessionPlayerScreen extends StatefulWidget {
  final YogaWorkout workout;

  const WorkoutSessionPlayerScreen({Key? key, required this.workout})
      : super(key: key);

  @override
  State<WorkoutSessionPlayerScreen> createState() =>
      _WorkoutSessionPlayerScreenState();
}

class _WorkoutSessionPlayerScreenState
    extends State<WorkoutSessionPlayerScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isPlaying = false;
  int _timeRemaining = 0;
  int _totalElapsed = 0;
  int _totalCalories = 0;
  Timer? _exerciseTimer;
  Timer? _sessionTimer;
  bool _showNotes = false;
  bool _voiceEnabled = true;
  bool _musicEnabled = true;

  late AnimationController _ringCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _notesCtrl;
  late Animation<double> _pulseAnim;
  late Animation<double> _notesAnim;

  @override
  void initState() {
    super.initState();
    if (widget.workout.exercises.isNotEmpty) {
      _timeRemaining = widget.workout.exercises[0].durationSeconds;
    }

    _ringCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 1));

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim =
        Tween<double>(begin: 0.92, end: 1.08).animate(CurvedAnimation(
      parent: _pulseCtrl,
      curve: Curves.easeInOut,
    ));

    _notesCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _notesAnim = CurvedAnimation(parent: _notesCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _exerciseTimer?.cancel();
    _sessionTimer?.cancel();
    _ringCtrl.dispose();
    _pulseCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _startSession() {
    if (_isPlaying) return;
    setState(() => _isPlaying = true);
    HapticFeedback.lightImpact();

    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _totalElapsed++);
    });

    _exerciseTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        if (_timeRemaining > 0) {
          _timeRemaining--;
          final ex = widget.workout.exercises[_currentIndex];
          _ringCtrl.value = 1.0 - (_timeRemaining / ex.durationSeconds);
        } else {
          _nextExercise();
        }
      });
    });
  }

  void _pauseSession() {
    setState(() => _isPlaying = false);
    HapticFeedback.lightImpact();
    _exerciseTimer?.cancel();
    _sessionTimer?.cancel();
  }

  void _nextExercise() {
    _exerciseTimer?.cancel();
    HapticFeedback.mediumImpact();
    if (_currentIndex < widget.workout.exercises.length - 1) {
      setState(() {
        _currentIndex++;
        _timeRemaining = widget.workout.exercises[_currentIndex].durationSeconds;
        _isPlaying = false;
        _ringCtrl.value = 0;
        _totalCalories += (widget.workout.calories ~/
            widget.workout.exercises.length);
      });
    } else {
      _finishWorkout();
    }
  }

  void _prevExercise() {
    _exerciseTimer?.cancel();
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _timeRemaining = widget.workout.exercises[_currentIndex].durationSeconds;
        _isPlaying = false;
        _ringCtrl.value = 0;
      });
    }
  }

  void _finishWorkout() {
    _exerciseTimer?.cancel();
    _sessionTimer?.cancel();
    HapticFeedback.heavyImpact();
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (c, a, b) => WorkoutCompletionScreen(
          workout: widget.workout,
          totalSeconds: _totalElapsed,
          caloriesBurned: widget.workout.calories,
        ),
        transitionsBuilder: (c, anim, _, child) => FadeTransition(
          opacity: anim,
          child: child,
        ),
      ),
    );
  }

  String _fmt(int s) {
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  double get _sessionProgress {
    final total = widget.workout.exercises
        .fold<int>(0, (sum, e) => sum + e.durationSeconds);
    if (total == 0) return 0;
    final done = widget.workout.exercises
        .sublist(0, _currentIndex)
        .fold<int>(0, (sum, e) => sum + e.durationSeconds);
    return done / total;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.workout.exercises.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFFAF8F5),
        appBar: AppBar(
          title: Text(widget.workout.title),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: const Center(child: Text('No exercises in this workout.')),
      );
    }

    final ex = widget.workout.exercises[_currentIndex];
    final exProgress = ex.durationSeconds > 0
        ? 1.0 - (_timeRemaining / ex.durationSeconds)
        : 0.0;
    final nextEx = _currentIndex < widget.workout.exercises.length - 1
        ? widget.workout.exercises[_currentIndex + 1]
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFF1A0A2E),
      body: Stack(
        children: [
          // Purple gradient background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF2D1250), Color(0xFF1A0A2E)],
                ),
              ),
            ),
          ),
          // Decorative circles
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFB07FD4).withOpacity(0.12),
              ),
            ),
          ),
          Positioned(
            bottom: 200,
            left: -40,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFB07FD4).withOpacity(0.08),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Top bar
                _buildTopBar(ex),
                // Session progress strip
                _buildSessionProgress(),
                const SizedBox(height: 16),
                // Main content
                Expanded(child: _buildMainContent(ex, exProgress)),
                // Bottom controls
                _buildBottomSheet(ex, nextEx),
              ],
            ),
          ),
          // Notes overlay
          if (_showNotes) _buildNotesOverlay(ex),
        ],
      ),
    );
  }

  Widget _buildTopBar(YogaExercise ex) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              _pauseSession();
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  title: const Text('Leave workout?'),
                  content:
                      const Text('Your progress will not be saved.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Stay')),
                    TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pop(context);
                        },
                        child: const Text('Leave',
                            style: TextStyle(color: Colors.red))),
                  ],
                ),
              );
            },
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 18),
            ),
          ),
          const Spacer(),
          Column(
            children: [
              Text(
                '${_currentIndex + 1} / ${widget.workout.exercises.length}',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16),
              ),
              Text(
                'exercises',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.6), fontSize: 11),
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              _iconBtn(
                _voiceEnabled ? Icons.volume_up : Icons.volume_off,
                () => setState(() => _voiceEnabled = !_voiceEnabled),
              ),
              const SizedBox(width: 8),
              _iconBtn(
                Icons.music_note,
                () => setState(() => _musicEnabled = !_musicEnabled),
                active: _musicEnabled,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap, {bool active = true}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: active
              ? Colors.white.withOpacity(0.15)
              : Colors.white.withOpacity(0.05),
          shape: BoxShape.circle,
        ),
        child: Icon(icon,
            color: active ? Colors.white : Colors.white38, size: 18),
      ),
    );
  }

  Widget _buildSessionProgress() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Session progress',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.6), fontSize: 11)),
              Text('${(_sessionProgress * 100).toInt()}%',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _sessionProgress,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFFB07FD4)),
              minHeight: 4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(YogaExercise ex, double exProgress) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Dual ring timer
        SizedBox(
          width: 260,
          height: 260,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer ring — session progress
              CustomPaint(
                size: const Size(260, 260),
                painter: _RingPainter(
                  progress: _sessionProgress,
                  color: Colors.white.withOpacity(0.15),
                  strokeWidth: 6,
                ),
              ),
              // Inner ring — exercise timer
              CustomPaint(
                size: const Size(220, 220),
                painter: _RingPainter(
                  progress: exProgress,
                  color: const Color(0xFFB07FD4),
                  strokeWidth: 10,
                  glow: true,
                ),
              ),
              // Center content
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: _isPlaying ? _pulseAnim : const AlwaysStoppedAnimation(1.0),
                    child: Text(ex.illustration,
                        style: const TextStyle(fontSize: 64)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _fmt(_timeRemaining),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    'remaining',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.5), fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Stats row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _statPill(Icons.timer_outlined, _fmt(_totalElapsed), 'elapsed'),
              _statPill(Icons.local_fire_department_outlined,
                  '${widget.workout.calories ~/ 2}', 'kcal'),
              _statPill(Icons.favorite_outline, '~72', 'bpm'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statPill(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white60, size: 18),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
        Text(label,
            style: TextStyle(
                color: Colors.white.withOpacity(0.5), fontSize: 10)),
      ],
    );
  }

  Widget _buildBottomSheet(YogaExercise ex, YogaExercise? nextEx) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFAF8F5),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ex.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 22),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ex.reps > 0
                          ? '${ex.reps} reps'
                          : _fmt(ex.durationSeconds),
                      style: TextStyle(
                          color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() => _showNotes = true);
                  _notesCtrl.forward();
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0E6FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.info_outline,
                      color: Color(0xFFB07FD4), size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _controlBtn(
                icon: Icons.skip_previous_rounded,
                onTap: _prevExercise,
                enabled: _currentIndex > 0,
                size: 28,
              ),
              GestureDetector(
                onTap: _isPlaying ? _pauseSession : _startSession,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFB07FD4), Color(0xFF9059C3)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB07FD4).withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(
                    _isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),
              _controlBtn(
                icon: Icons.skip_next_rounded,
                onTap: _nextExercise,
                size: 28,
              ),
            ],
          ),
          if (nextEx != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F0FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Text(nextEx.illustration,
                      style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Up next',
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey[600])),
                      Text(nextEx.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    _fmt(nextEx.durationSeconds),
                    style: const TextStyle(
                        color: Color(0xFFB07FD4),
                        fontWeight: FontWeight.bold,
                        fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: _finishWorkout,
              child: const Text(
                'Finish Workout',
                style: TextStyle(
                    color: Color(0xFFB07FD4), fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _controlBtn({
    required IconData icon,
    required VoidCallback onTap,
    bool enabled = true,
    double size = 24,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: enabled
              ? Colors.white
              : Colors.white.withOpacity(0.4),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(icon,
            color: enabled ? Colors.black87 : Colors.grey, size: size),
      ),
    );
  }

  Widget _buildNotesOverlay(YogaExercise ex) {
    return GestureDetector(
      onTap: () {
        _notesCtrl.reverse().then((_) => setState(() => _showNotes = false));
      },
      child: Container(
        color: Colors.black54,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: FadeTransition(
            opacity: _notesAnim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(_notesAnim),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ex.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 20)),
                    const SizedBox(height: 12),
                    Text(ex.instructions,
                        style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                            height: 1.6)),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD1D9),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              color: Color(0xFFE85D75), size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Stop immediately if you feel pain or dizziness.',
                              style: TextStyle(
                                  fontSize: 13, color: Color(0xFFE85D75)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;
  final bool glow;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
    this.glow = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - strokeWidth / 2;
    final paint = Paint()
      ..color = color.withOpacity(0.2)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, paint);

    if (glow) {
      final glowPaint = Paint()
        ..color = color.withOpacity(0.3)
        ..strokeWidth = strokeWidth + 6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        glowPaint,
      );
    }

    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../models/yoga_models.dart';
import '../../widgets/bloom_dialog.dart';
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
  final AudioPlayer _audioPlayer = AudioPlayer();

  late List<YogaExercise> _effectiveExercises;
  List<YogaExercise> get _exercises => _effectiveExercises;

  late AnimationController _ringCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _notesCtrl;
  late Animation<double> _pulseAnim;
  late Animation<double> _notesAnim;

  @override
  void initState() {
    super.initState();
    if (widget.workout.exercises.isNotEmpty) {
      _effectiveExercises = List<YogaExercise>.from(widget.workout.exercises);
    } else {
      final dur = widget.workout.durationMinutes > 0 ? widget.workout.durationMinutes * 60 : 600;
      _effectiveExercises = [
        YogaExercise(
          id: '${widget.workout.id}_main',
          title: widget.workout.title,
          durationSeconds: dur,
          instructions: 'Perform ${widget.workout.title} with steady, mindful breathing and good posture.',
          illustration: widget.workout.illustration,
        ),
      ];
    }
    _timeRemaining = _exercises[0].durationSeconds;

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

    _initAudio();
  }

  @override
  void dispose() {
    _exerciseTimer?.cancel();
    _sessionTimer?.cancel();
    _ringCtrl.dispose();
    _pulseCtrl.dispose();
    _notesCtrl.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _startSession() {
    if (_isPlaying) return;
    setState(() => _isPlaying = true);
    if (_musicEnabled) _audioPlayer.resume();
    _pulseCtrl.forward();
    HapticFeedback.lightImpact();

    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _totalElapsed++);
    });

    _exerciseTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        if (_timeRemaining > 0) {
          _timeRemaining--;
          final ex = _exercises[_currentIndex];
          _ringCtrl.value = 1.0 - (_timeRemaining / ex.durationSeconds);
        } else {
          _nextExercise();
        }
      });
    });
  }

  void _pauseSession() {
    setState(() => _isPlaying = false);
    _audioPlayer.pause();
    HapticFeedback.lightImpact();
    _exerciseTimer?.cancel();
    _sessionTimer?.cancel();
  }

  void _nextExercise() {
    _exerciseTimer?.cancel();
    HapticFeedback.mediumImpact();
    if (_currentIndex < _exercises.length - 1) {
      setState(() {
        _currentIndex++;
        _timeRemaining = _exercises[_currentIndex].durationSeconds;
        _isPlaying = false;
        _ringCtrl.value = 0;
        _totalCalories += (widget.workout.calories ~/
            _exercises.length);
      });
      _ringCtrl.forward(from: 0);
    } else {
      _finishWorkout();
    }
  }

  void _prevExercise() {
    _exerciseTimer?.cancel();
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _timeRemaining = _exercises[_currentIndex].durationSeconds;
        _isPlaying = false;
        _ringCtrl.value = 0;
      });
      _ringCtrl.forward(from: 0);
    }
  }

  Future<void> _initAudio() async {
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    final isYoga = widget.workout.title.toLowerCase().contains('yoga') || widget.workout.categoryId == 'c1';
    final assetPath = isYoga ? 'audio/calm_yoga.wav' : 'audio/workout_music.wav';
    await _audioPlayer.setSourceAsset(assetPath);
  }

  void _finishWorkout() {
    _exerciseTimer?.cancel();
    _sessionTimer?.cancel();
    _audioPlayer.stop();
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
    final total = _exercises
        .fold<int>(0, (sum, e) => sum + e.durationSeconds);
    if (total == 0) return 0;
    final done = _exercises
        .sublist(0, _currentIndex)
        .fold<int>(0, (sum, e) => sum + e.durationSeconds);
    return done / total;
  }

  @override
  Widget build(BuildContext context) {
    final ex = _exercises[_currentIndex];
    final exProgress = ex.durationSeconds > 0
        ? 1.0 - (_timeRemaining / ex.durationSeconds)
        : 0.0;
    final nextEx = _currentIndex < _exercises.length - 1
        ? _exercises[_currentIndex + 1]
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
              showBloomDialog(
                context: context,
                icon: Icons.fitness_center_rounded,
                iconColor: const Color(0xFFFF7E98),
                title: 'Leave workout?',
                description: 'Your workout progress will not be saved.',
                secondaryButtonLabel: 'Stay',
                onSecondaryPressed: () => Navigator.pop(context),
                primaryButtonLabel: 'Leave',
                onPrimaryPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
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
                '${_currentIndex + 1} / ${_exercises.length}',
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
                () {
                  setState(() {
                    _musicEnabled = !_musicEnabled;
                    if (_isPlaying) {
                      if (_musicEnabled) _audioPlayer.resume();
                      else _audioPlayer.pause();
                    }
                  });
                },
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
    final isUrl = ex.illustration.startsWith('http');

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Dual ring timer
        SizedBox(
          width: 240,
          height: 240,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer ring — session progress
              CustomPaint(
                size: const Size(240, 240),
                painter: _RingPainter(
                  progress: _sessionProgress,
                  color: Colors.white.withOpacity(0.15),
                  strokeWidth: 6,
                ),
              ),
              // Inner ring — exercise timer
              CustomPaint(
                size: const Size(200, 200),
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
                    child: isUrl
                        ? Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFB07FD4).withOpacity(0.35),
                                  blurRadius: 14,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.network(
                                ex.illustration,
                                width: 76,
                                height: 76,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Center(
                                  child: Text('🧘', style: TextStyle(fontSize: 40)),
                                ),
                              ),
                            ),
                          )
                        : Text(ex.illustration,
                            style: const TextStyle(fontSize: 54)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _fmt(_timeRemaining),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    'remaining',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.5), fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
                          fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Step ${_currentIndex + 1} of ${_exercises.length} • ${ex.reps > 0 ? '${ex.reps} reps' : _fmt(ex.durationSeconds)}',
                      style: const TextStyle(
                          color: Color(0xFF9D88E3), fontSize: 12, fontWeight: FontWeight.w600),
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
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0E6FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.info_outline,
                      color: Color(0xFFB07FD4), size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // ── HOW TO DO IT SECTION ─────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.directions_run_rounded, size: 14, color: Color(0xFFB07FD4)),
                    SizedBox(width: 5),
                    Text(
                      'HOW TO DO IT',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFB07FD4),
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 70),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Text(
                      ex.instructions.isNotEmpty
                          ? ex.instructions
                          : 'Breathe steadily. Keep your shoulders relaxed and focus on alignment.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF475569),
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Controls & Timer Play on the bottom
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _controlBtn(
                icon: Icons.skip_previous_rounded,
                onTap: _prevExercise,
                enabled: _currentIndex > 0,
                size: 26,
              ),
              GestureDetector(
                onTap: _isPlaying ? _pauseSession : _startSession,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFB07FD4), Color(0xFF9059C3)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB07FD4).withOpacity(0.4),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Icon(
                    _isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
              ),
              _controlBtn(
                icon: Icons.skip_next_rounded,
                onTap: _nextExercise,
                size: 26,
              ),
            ],
          ),
          if (nextEx != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F0FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(nextEx.illustration.startsWith('http') ? '🧘' : nextEx.illustration,
                      style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('UP NEXT',
                            style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFB07FD4),
                                letterSpacing: 0.5)),
                        Text(nextEx.title,
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  Text(_fmt(nextEx.durationSeconds),
                      style: const TextStyle(
                          fontSize: 11, color: Colors.black54)),
                ],
              ),
            ),
          ],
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

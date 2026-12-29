import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/bloom_theme.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../models/yoga_models.dart';
import '../../widgets/bloom_dialog.dart';
import 'act_workout_completion.dart';

// ─────────────────────────────────────────────────────────────
// Design tokens
// ─────────────────────────────────────────────────────────────
class _C {
  static const bgTop = Color(0xFF2E1259);
  static const bgMid = Color(0xFF1D0C3A);
  static const bgBottom = Color(0xFF12071F);

  static const orchid = Color(0xFFB07FD4);
  static const violet = Color(0xFF8B5CF6);
  static const rose = Color(0xFFFF8FB1);
  static const peach = Color(0xFFFFB48A);

  static const sheet = Color(0xFFFAF8FF);
  static const ink = Color(0xFF1E1633);
  static const inkSoft = Color(0xFF5B5575);
  static const lilacTint = Color(0xFFF1EAFF);

  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [violet, orchid, rose],
  );
}

class WorkoutSessionPlayerScreen extends StatefulWidget {
  final YogaWorkout workout;

  const WorkoutSessionPlayerScreen({Key? key, required this.workout})
    : super(key: key);

  @override
  State<WorkoutSessionPlayerScreen> createState() =>
      _WorkoutSessionPlayerScreenState();
}

class _WorkoutSessionPlayerScreenState extends State<WorkoutSessionPlayerScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isPlaying = false;
  int _timeRemaining = 0;
  int _totalElapsed = 0;
  Timer? _exerciseTimer;
  Timer? _sessionTimer;
  bool _showNotes = false;
  bool _voiceEnabled = true;
  bool _musicEnabled = true;
  final AudioPlayer _audioPlayer = AudioPlayer();

  late List<YogaExercise> _effectiveExercises;
  List<YogaExercise> get _exercises => _effectiveExercises;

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
      final dur = widget.workout.durationMinutes > 0
          ? widget.workout.durationMinutes * 60
          : 600;
      _effectiveExercises = [
        YogaExercise(
          id: '${widget.workout.id}_main',
          title: widget.workout.title,
          durationSeconds: dur,
          instructions:
              'Perform ${widget.workout.title} with steady, mindful breathing and good posture.',
          illustration: widget.workout.illustration,
        ),
      ];
    }
    _timeRemaining = _exercises[0].durationSeconds;

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _pulseAnim = CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut);

    _notesCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _notesAnim = CurvedAnimation(
      parent: _notesCtrl,
      curve: Curves.easeOutCubic,
    );

    _initAudio();
  }

  @override
  void dispose() {
    _exerciseTimer?.cancel();
    _sessionTimer?.cancel();
    _pulseCtrl.dispose();
    _notesCtrl.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  // ───────────────────────── Session logic ─────────────────────────

  void _startExerciseTimer() {
    _exerciseTimer?.cancel();
    _exerciseTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_timeRemaining > 0) {
        setState(() => _timeRemaining--);
      } else {
        _nextExercise(keepPlaying: true);
      }
    });
  }

  void _startSession() {
    if (_isPlaying) return;
    setState(() => _isPlaying = true);
    if (_musicEnabled) _audioPlayer.resume();
    _pulseCtrl.repeat(reverse: true);
    HapticFeedback.lightImpact();

    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _totalElapsed++);
    });
    _startExerciseTimer();
  }

  void _pauseSession() {
    setState(() => _isPlaying = false);
    _audioPlayer.pause();
    _pulseCtrl.stop();
    HapticFeedback.lightImpact();
    _exerciseTimer?.cancel();
    _sessionTimer?.cancel();
  }

  void _goTo(int index, {required bool keepPlaying}) {
    _exerciseTimer?.cancel();
    setState(() {
      _currentIndex = index;
      _timeRemaining = _exercises[index].durationSeconds;
    });
    if (keepPlaying && _isPlaying) _startExerciseTimer();
    if (!keepPlaying && _isPlaying) _pauseSession();
  }

  void _nextExercise({bool keepPlaying = false}) {
    HapticFeedback.mediumImpact();
    if (_currentIndex < _exercises.length - 1) {
      _goTo(_currentIndex + 1, keepPlaying: keepPlaying);
    } else {
      _finishWorkout();
    }
  }

  void _prevExercise() {
    if (_currentIndex > 0) {
      HapticFeedback.selectionClick();
      _goTo(_currentIndex - 1, keepPlaying: _isPlaying);
    }
  }

  Future<void> _initAudio() async {
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    final isYoga =
        widget.workout.title.toLowerCase().contains('yoga') ||
        widget.workout.categoryId == 'c1';
    final assetPath = isYoga
        ? 'audio/calm_yoga.m4a'
        : 'audio/workout_music.m4a';
    await _audioPlayer.setSourceAsset(assetPath);
  }

  int _estimatedActiveCalories() {
    final plannedMinutes =
        widget.workout.durationMinutes > 0 ? widget.workout.durationMinutes : 10;
    final plannedCalories = widget.workout.calories;
    if (plannedCalories <= 0 || _totalElapsed <= 0) return 0;
    final ratio = (_totalElapsed / (plannedMinutes * 60)).clamp(0.0, 1.5);
    return (plannedCalories * ratio).round();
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
          caloriesBurned: _estimatedActiveCalories(),
        ),
        transitionsBuilder: (c, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  void _confirmLeave() {
    if (_isPlaying) _pauseSession();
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
  }

  void _openNotes() {
    setState(() => _showNotes = true);
    _notesCtrl.forward();
  }

  void _closeNotes() {
    _notesCtrl.reverse().then((_) {
      if (mounted) setState(() => _showNotes = false);
    });
  }

  // ───────────────────────── Derived values ─────────────────────────

  String _fmt(int s) {
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  int get _totalDuration =>
      _exercises.fold<int>(0, (sum, e) => sum + e.durationSeconds);

  /// Seconds finished across the whole session, including the current step.
  int get _doneSeconds {
    final before = _exercises
        .sublist(0, _currentIndex)
        .fold<int>(0, (sum, e) => sum + e.durationSeconds);
    final current = _exercises[_currentIndex].durationSeconds - _timeRemaining;
    return before + current;
  }

  double get _sessionProgress =>
      _totalDuration == 0 ? 0 : (_doneSeconds / _totalDuration).clamp(0.0, 1.0);

  int get _kcalBurned => (widget.workout.calories * _sessionProgress).round();

  int get _remainingTotal => math.max(0, _totalDuration - _doneSeconds);

  // ───────────────────────── Build ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final ex = _exercises[_currentIndex];
    final exProgress = ex.durationSeconds > 0
        ? 1.0 - (_timeRemaining / ex.durationSeconds)
        : 0.0;
    final nextEx = _currentIndex < _exercises.length - 1
        ? _exercises[_currentIndex + 1]
        : null;
    final isUrl = ex.illustration.startsWith('http');
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final cueText = ex.instructions.trim().isNotEmpty
        ? ex.instructions.trim()
        : 'Pay attention to your breath';

    return Scaffold(
      backgroundColor: const Color(0xFFF6F1EE),
      body: Stack(
        children: [
          Column(
            children: [
              // ── Upper Full-Bleed Editorial Photo Stage ─────────────────
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (isUrl)
                      Image.network(
                        ex.illustration,
                        key: ValueKey(ex.illustration),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _editorialFallbackStage(ex),
                      )
                    else
                      _editorialFallbackStage(ex),

                    // Subtle top & bottom gradient scrims for crisp legibility
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.16),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.22),
                            ],
                            stops: const [0.0, 0.45, 1.0],
                          ),
                        ),
                      ),
                    ),

                    // Top Floating Controls (Back + Next Pose Pill)
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: _confirmLeave,
                                  child: Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.88),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.08),
                                          blurRadius: 10,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.arrow_back_rounded,
                                      size: 20,
                                      color: BloomColors.textDark,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                if (nextEx != null)
                                  GestureDetector(
                                    onTap: () => _nextExercise(),
                                    child: Container(
                                      padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.94),
                                        borderRadius: BorderRadius.circular(28),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.08),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ClipOval(
                                            child: Container(
                                              width: 34,
                                              height: 34,
                                              color: const Color(0xFFF6ECF2),
                                              child: nextEx.illustration.startsWith('http')
                                                  ? Image.network(
                                                      nextEx.illustration,
                                                      key: ValueKey(nextEx.illustration),
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (_, __, ___) =>
                                                          const Icon(
                                                        Icons.self_improvement_rounded,
                                                        size: 18,
                                                        color: BloomColors.primary,
                                                      ),
                                                    )
                                                  : Center(
                                                      child: Text(
                                                        nextEx.illustration,
                                                        style: const TextStyle(fontSize: 16),
                                                      ),
                                                    ),
                                            ),
                                          ),
                                          const SizedBox(width: 9),
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(maxWidth: 115),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Text(
                                                  'Next',
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w500,
                                                    color: BloomColors.textMuted,
                                                  ),
                                                ),
                                                Text(
                                                  nextEx.title,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w700,
                                                    color: BloomColors.textDark,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.92),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Final Pose',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: BloomColors.primary,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _buildStepSegments(),
                          ],
                        ),
                      ),
                    ),

                    // Floating Frosted-Glass Breathing Cue Pill (matches reference)
                    Positioned(
                      left: 16,
                      right: 70,
                      bottom: 20,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.30),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.air_rounded,
                                  size: 16,
                                  color: BloomColors.textDark,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  cueText,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Compact Info / Notes button on bottom-right of hero
                    Positioned(
                      right: 16,
                      bottom: 22,
                      child: GestureDetector(
                        onTap: _openNotes,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.90),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.10),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.info_outline_rounded,
                            size: 20,
                            color: BloomColors.textDark,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Crisp White Editorial Bottom Control Sheet ─────────────
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(32),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                padding: EdgeInsets.fromLTRB(24, 16, 24, 18 + bottomInset),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Subtle progress bar for current exercise
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: exProgress.clamp(0.0, 1.0),
                        minHeight: 4,
                        backgroundColor: const Color(0xFFF3ECEF),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          BloomColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      ex.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: BloomColors.textDark,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Large minimal tabular timer (matches reference "00:34")
                    Text(
                      _fmt(_timeRemaining),
                      style: const TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w400,
                        color: BloomColors.textDark,
                        letterSpacing: 1.0,
                        height: 1.05,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_currentIndex + 1} of ${_exercises.length}  •  ${_fmt(_remainingTotal)} left  •  $_kcalBurned kcal',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: BloomColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Centered dark circular Play/Pause + subtle flanking controls
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _minimalCircleBtn(
                          icon: Icons.skip_previous_rounded,
                          onTap: _currentIndex > 0 ? _prevExercise : null,
                        ),
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _timeRemaining += 10);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F1F3),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              '+10s',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: BloomColors.textDark,
                              ),
                            ),
                          ),
                        ),
                        // Signature Dark Circular Play/Pause with inner ring
                        GestureDetector(
                          onTap: _isPlaying ? _pauseSession : _startSession,
                          child: Container(
                            width: 72,
                            height: 72,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: BloomColors.buttonDark,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: BloomColors.buttonDark
                                      .withValues(alpha: 0.26),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.35),
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                _isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                          ),
                        ),
                        _minimalCircleBtn(
                          icon: _musicEnabled
                              ? Icons.music_note_rounded
                              : Icons.music_off_rounded,
                          onTap: () {
                            setState(() {
                              _musicEnabled = !_musicEnabled;
                              if (_isPlaying) {
                                if (_musicEnabled) {
                                  _audioPlayer.resume();
                                } else {
                                  _audioPlayer.pause();
                                }
                              }
                            });
                          },
                        ),
                        _minimalCircleBtn(
                          icon: Icons.skip_next_rounded,
                          onTap: () => _nextExercise(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_showNotes) _buildNotesOverlay(ex),
        ],
      ),
    );
  }

  Widget _editorialFallbackStage(YogaExercise ex) {
    return Container(
      decoration: const BoxDecoration(
        gradient: BloomColors.softScreenGradient,
      ),
      child: Center(
        child: Text(
          ex.illustration.isNotEmpty && !ex.illustration.startsWith('http')
              ? ex.illustration
              : '🧘‍♀️',
          style: const TextStyle(fontSize: 96),
        ),
      ),
    );
  }

  Widget _minimalCircleBtn({
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F1F3),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 20,
          color: enabled
              ? BloomColors.textDark
              : BloomColors.textMuted.withValues(alpha: 0.45),
        ),
      ),
    );
  }

  Widget _glowBlob({
    double? top,
    double? left,
    double? right,
    required double size,
    required Color color,
    required double o,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [color.withOpacity(o), color.withOpacity(0)],
            ),
          ),
        ),
      ),
    );
  }

  // ───────────────────────── Top bar ─────────────────────────

  Widget _buildTopBar(YogaExercise ex) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          _glassBtn(Icons.close_rounded, _confirmLeave),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              children: [
                Text(
                  widget.workout.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Exercise ${_currentIndex + 1} of ${_exercises.length}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Row(
            children: [
              _glassBtn(
                _voiceEnabled
                    ? Icons.record_voice_over_rounded
                    : Icons.voice_over_off_rounded,
                () => setState(() => _voiceEnabled = !_voiceEnabled),
                active: _voiceEnabled,
              ),
              const SizedBox(width: 8),
              _glassBtn(
                _musicEnabled
                    ? Icons.music_note_rounded
                    : Icons.music_off_rounded,
                () {
                  setState(() {
                    _musicEnabled = !_musicEnabled;
                    if (_isPlaying) {
                      if (_musicEnabled) {
                        _audioPlayer.resume();
                      } else {
                        _audioPlayer.pause();
                      }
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

  Widget _glassBtn(IconData icon, VoidCallback onTap, {bool active = true}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(active ? 0.14 : 0.06),
          border: Border.all(
            color: Colors.white.withOpacity(active ? 0.22 : 0.1),
          ),
        ),
        child: Icon(
          icon,
          size: 19,
          color: active ? Colors.white : Colors.white38,
        ),
      ),
    );
  }

  // ───────────────────────── Step segments ─────────────────────────
  // One segment per exercise: the content really is a sequence.

  Widget _buildStepSegments() {
    final count = _exercises.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: List.generate(count, (i) {
          double fill;
          if (i < _currentIndex) {
            fill = 1;
          } else if (i == _currentIndex) {
            final d = _exercises[i].durationSeconds;
            fill = d > 0 ? 1 - (_timeRemaining / d) : 0;
          } else {
            fill = 0;
          }
          return Expanded(
            child: Container(
              height: 5,
              margin: EdgeInsets.only(right: i == count - 1 ? 0 : 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(3),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: fill.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_C.orchid, _C.rose],
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ───────────────────────── Main content ─────────────────────────

  Widget _buildMainContent(YogaExercise ex, double exProgress) {
    final isUrl = ex.illustration.startsWith('http');

    return LayoutBuilder(
      builder: (context, box) {
        // Leave room for the stat row so nothing overflows on short screens.
        final ringSize = math
            .min(box.maxWidth - 72, box.maxHeight - 96)
            .clamp(150.0, 280.0)
            .toDouble();
        final innerSize = ringSize - 40;
        final art = innerSize * 0.36;

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: ringSize,
              height: ringSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Breathing halo while playing
                  AnimatedBuilder(
                    animation: _pulseAnim,
                    builder: (_, __) {
                      final t = _isPlaying ? _pulseAnim.value : 0.0;
                      return Container(
                        width: innerSize * (0.9 + 0.12 * t),
                        height: innerSize * (0.9 + 0.12 * t),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              _C.violet.withOpacity(0.30 + 0.12 * t),
                              _C.violet.withOpacity(0.0),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  // Outer ring: whole-session progress
                  CustomPaint(
                    size: Size(ringSize, ringSize),
                    painter: _RingPainter(
                      progress: _sessionProgress,
                      colors: [
                        Colors.white.withOpacity(0.35),
                        Colors.white.withOpacity(0.7),
                      ],
                      trackColor: Colors.white.withOpacity(0.07),
                      strokeWidth: 4,
                    ),
                  ),
                  // Inner ring: current exercise
                  CustomPaint(
                    size: Size(innerSize, innerSize),
                    painter: _RingPainter(
                      progress: exProgress,
                      colors: const [_C.violet, _C.orchid, _C.rose],
                      trackColor: Colors.white.withOpacity(0.10),
                      strokeWidth: 12,
                      glow: true,
                      knob: true,
                    ),
                  ),
                  // Center
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: art + 14,
                        height: art + 14,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.08),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.15),
                          ),
                        ),
                        child: isUrl
                            ? ClipOval(
                                child: Image.network(
                                  ex.illustration,
                                  key: ValueKey(ex.illustration),
                                  width: art,
                                  height: art,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Text(
                                    '🧘',
                                    style: TextStyle(fontSize: art * 0.55),
                                  ),
                                ),
                              )
                            : Text(
                                ex.illustration,
                                style: TextStyle(fontSize: art * 0.6),
                              ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _fmt(_timeRemaining),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: innerSize * 0.2,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        _isPlaying ? 'Keep breathing' : 'Paused',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.55),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: _statChip(
                      Icons.timer_outlined,
                      _fmt(_totalElapsed),
                      'Elapsed',
                      _C.orchid,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statChip(
                      Icons.local_fire_department_rounded,
                      '$_kcalBurned',
                      'kcal burned',
                      _C.peach,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statChip(
                      Icons.hourglass_bottom_rounded,
                      _fmt(_remainingTotal),
                      'Left',
                      _C.rose,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _statChip(IconData icon, String value, String label, Color tint) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withOpacity(0.07),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: Column(
        children: [
          Icon(icon, color: tint, size: 18),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 15,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── Bottom sheet ─────────────────────────

  Widget _buildBottomSheet(YogaExercise ex, YogaExercise? nextEx) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: BoxDecoration(
        color: _C.sheet,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: _C.violet.withOpacity(0.35),
            blurRadius: 30,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(20, 10, 20, 16 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDDD3F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ex.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                        color: _C.ink,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _pill(
                          ex.reps > 0
                              ? Icons.repeat_rounded
                              : Icons.schedule_rounded,
                          ex.reps > 0
                              ? '${ex.reps} reps'
                              : _fmt(ex.durationSeconds),
                        ),
                        const SizedBox(width: 6),
                        _pill(
                          Icons.local_fire_department_outlined,
                          '${widget.workout.calories ~/ _exercises.length} kcal',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _openNotes,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _C.lilacTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.info_outline_rounded,
                    color: _C.violet,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInstructionCard(ex),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _controlBtn(
                icon: Icons.skip_previous_rounded,
                onTap: _prevExercise,
                enabled: _currentIndex > 0,
              ),
              GestureDetector(
                onTap: _isPlaying ? _pauseSession : _startSession,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: _C.accentGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _C.violet.withOpacity(_isPlaying ? 0.55 : 0.4),
                        blurRadius: _isPlaying ? 24 : 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (c, a) =>
                        ScaleTransition(scale: a, child: c),
                    child: Icon(
                      _isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      key: ValueKey(_isPlaying),
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                ),
              ),
              _controlBtn(
                icon: Icons.skip_next_rounded,
                onTap: () => _nextExercise(),
              ),
            ],
          ),
          if (nextEx != null) ...[
            const SizedBox(height: 14),
            _buildUpNext(nextEx),
          ],
        ],
      ),
    );
  }

  Widget _pill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _C.lilacTint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: _C.violet),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: _C.violet,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionCard(YogaExercise ex) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEBE4F7)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_C.violet, _C.rose],
                ),
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(18),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.self_improvement_rounded,
                          size: 16,
                          color: _C.violet,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'How to do it',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: _C.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 64),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Text(
                          ex.instructions.isNotEmpty
                              ? ex.instructions
                              : 'Breathe steadily. Keep your shoulders relaxed and focus on alignment.',
                          style: const TextStyle(
                            fontSize: 13,
                            color: _C.inkSoft,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpNext(YogaExercise nextEx) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
      decoration: BoxDecoration(
        color: _C.lilacTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              nextEx.illustration.startsWith('http')
                  ? '🧘'
                  : nextEx.illustration,
              style: const TextStyle(fontSize: 20),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Up next',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _C.violet,
                  ),
                ),
                Text(
                  nextEx.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _C.ink,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.schedule_rounded, size: 14, color: _C.inkSoft),
          const SizedBox(width: 4),
          Text(
            _fmt(nextEx.durationSeconds),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: _C.inkSoft,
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
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: enabled ? 1 : 0.4,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFEBE4F7)),
            boxShadow: [
              BoxShadow(
                color: _C.violet.withOpacity(0.10),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: _C.ink, size: 28),
        ),
      ),
    );
  }

  // ───────────────────────── Notes overlay ─────────────────────────

  Widget _buildNotesOverlay(YogaExercise ex) {
    return GestureDetector(
      onTap: _closeNotes,
      child: FadeTransition(
        opacity: _notesAnim,
        child: Container(
          color: Colors.black.withOpacity(0.6),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.4),
                end: Offset.zero,
              ).animate(_notesAnim),
              child: GestureDetector(
                onTap: () {}, // absorb taps inside the sheet
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    24,
                    12,
                    24,
                    24 + MediaQuery.of(context).padding.bottom,
                  ),
                  decoration: const BoxDecoration(
                    color: _C.sheet,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 38,
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDDD3F0),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: _C.accentGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.self_improvement_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              ex.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 20,
                                color: _C.ink,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: _closeNotes,
                            child: const Icon(
                              Icons.close_rounded,
                              color: _C.inkSoft,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        ex.instructions.isNotEmpty
                            ? ex.instructions
                            : 'Breathe steadily. Keep your shoulders relaxed and focus on alignment.',
                        style: const TextStyle(
                          fontSize: 15.5,
                          color: _C.inkSoft,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEEF2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFFFD1D9)),
                        ),
                        child: Row(
                          children: const [
                            Icon(
                              Icons.health_and_safety_rounded,
                              color: Color(0xFFE85D75),
                              size: 22,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Stop immediately if you feel pain or dizziness.',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFC2415A),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Gradient ring painter
// ─────────────────────────────────────────────────────────────
class _RingPainter extends CustomPainter {
  final double progress;
  final List<Color> colors;
  final Color trackColor;
  final double strokeWidth;
  final bool glow;
  final bool knob;

  _RingPainter({
    required this.progress,
    required this.colors,
    required this.trackColor,
    required this.strokeWidth,
    this.glow = false,
    this.knob = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - strokeWidth / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final p = progress.clamp(0.0, 1.0);

    // Track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke,
    );

    if (p <= 0) return;

    final sweep = 2 * math.pi * p;
    final shader = SweepGradient(
      startAngle: 0,
      endAngle: math.max(sweep, 0.01),
      colors: colors,
      transform: const GradientRotation(-math.pi / 2),
    ).createShader(rect);

    if (glow) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..shader = shader
          ..strokeWidth = strokeWidth + 8
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
          ..color = Colors.white.withOpacity(0.35),
      );
    }

    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..shader = shader
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    if (knob) {
      final angle = -math.pi / 2 + sweep;
      final pos = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.drawCircle(pos, strokeWidth * 0.32, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.strokeWidth != strokeWidth ||
      old.trackColor != trackColor;
}

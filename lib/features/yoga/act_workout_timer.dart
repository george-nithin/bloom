import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum _TimerMode { workout, exercise, rest, countdown, interval }

class WorkoutTimerScreen extends StatefulWidget {
  const WorkoutTimerScreen({Key? key}) : super(key: key);

  @override
  State<WorkoutTimerScreen> createState() => _WorkoutTimerScreenState();
}

class _WorkoutTimerScreenState extends State<WorkoutTimerScreen>
    with TickerProviderStateMixin {
  _TimerMode _mode = _TimerMode.workout;
  bool _isRunning = false;
  int _totalSeconds = 0;
  int _currentSeconds = 0;
  int _rounds = 3;
  int _currentRound = 1;
  int _workSecs = 40;
  int _restSecs = 20;
  bool _inRest = false;
  bool _voiceEnabled = true;
  Timer? _timer;

  late AnimationController _ringCtrl;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _currentSeconds = _workSecs;
    _totalSeconds = _workSecs;

    _ringCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ringCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _start() {
    if (_isRunning) return;
    setState(() => _isRunning = true);
    HapticFeedback.lightImpact();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        if (_currentSeconds > 0) {
          _currentSeconds--;
        } else {
          _onSegmentComplete();
        }
      });
    });
  }

  void _onSegmentComplete() {
    HapticFeedback.heavyImpact();
    if (_mode == _TimerMode.interval) {
      if (!_inRest) {
        _inRest = true;
        _currentSeconds = _restSecs;
        _totalSeconds = _restSecs;
      } else {
        _inRest = false;
        if (_currentRound < _rounds) {
          _currentRound++;
          _currentSeconds = _workSecs;
          _totalSeconds = _workSecs;
        } else {
          _stop();
        }
      }
    } else {
      _stop();
    }
  }

  void _pause() {
    setState(() => _isRunning = false);
    _timer?.cancel();
    HapticFeedback.lightImpact();
  }

  void _stop() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _currentSeconds = _totalSeconds;
      _currentRound = 1;
      _inRest = false;
    });
  }

  void _addTime(int seconds) {
    setState(() => _currentSeconds += seconds);
  }

  void _skipRest() {
    if (_inRest) {
      setState(() {
        _inRest = false;
        if (_currentRound < _rounds) {
          _currentRound++;
          _currentSeconds = _workSecs;
          _totalSeconds = _workSecs;
        } else {
          _stop();
        }
      });
    }
  }

  double get _progress {
    if (_totalSeconds == 0) return 0;
    return 1 - (_currentSeconds / _totalSeconds);
  }

  String _fmt(int s) {
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  Color get _timerColor {
    if (_inRest) return const Color(0xFF6BCB9B);
    return const Color(0xFFB07FD4);
  }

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
        title: const Text('Workout Timer',
            style: TextStyle(
                color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _voiceEnabled ? Icons.volume_up : Icons.volume_off,
              color: Colors.black54,
            ),
            onPressed: () =>
                setState(() => _voiceEnabled = !_voiceEnabled),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 12),
            _buildModeSelector(),
            const SizedBox(height: 32),
            _buildTimer(),
            const SizedBox(height: 32),
            if (_mode == _TimerMode.interval) _buildIntervalSettings(),
            _buildControls(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildModeSelector() {
    final modes = [
      ('Workout', _TimerMode.workout),
      ('Exercise', _TimerMode.exercise),
      ('Rest', _TimerMode.rest),
      ('Interval', _TimerMode.interval),
    ];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: modes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final selected = _mode == modes[i].$2;
          return GestureDetector(
            onTap: () {
              setState(() {
                _mode = modes[i].$2;
                _stop();
                switch (_mode) {
                  case _TimerMode.workout:
                    _totalSeconds = _currentSeconds = 1800;
                    break;
                  case _TimerMode.exercise:
                    _totalSeconds = _currentSeconds = 60;
                    break;
                  case _TimerMode.rest:
                    _totalSeconds = _currentSeconds = 30;
                    break;
                  case _TimerMode.interval:
                  case _TimerMode.countdown:
                    _totalSeconds = _currentSeconds = _workSecs;
                    break;
                }
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFB07FD4)
                    : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                modes[i].$1,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black54,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimer() {
    return Center(
      child: SizedBox(
        width: 280,
        height: 280,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer decorative ring
            Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: _timerColor.withOpacity(0.12),
                    blurRadius: 24,
                    spreadRadius: 8,
                  ),
                ],
              ),
            ),
            // Progress ring
            CustomPaint(
              size: const Size(260, 260),
              painter: _TimerRingPainter(
                progress: _progress,
                color: _timerColor,
                bgColor: _timerColor.withOpacity(0.1),
              ),
            ),
            // Center content
            ScaleTransition(
              scale: _isRunning ? _pulseAnim : const AlwaysStoppedAnimation(1.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_mode == _TimerMode.interval)
                    Text(
                      _inRest ? 'REST' : 'WORK',
                      style: TextStyle(
                        color: _timerColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  Text(
                    _fmt(_currentSeconds),
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (_mode == _TimerMode.interval) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Round $_currentRound of $_rounds',
                      style: TextStyle(
                          color: _timerColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntervalSettings() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
                child: _intervalCard('Work', _workSecs, (v) {
              setState(() {
                _workSecs = v;
                if (!_inRest) {
                  _totalSeconds = _currentSeconds = _workSecs;
                }
              });
            })),
            const SizedBox(width: 12),
            Expanded(
                child: _intervalCard('Rest', _restSecs, (v) {
              setState(() {
                _restSecs = v;
                if (_inRest) {
                  _totalSeconds = _currentSeconds = _restSecs;
                }
              });
            })),
            const SizedBox(width: 12),
            Expanded(
                child: _roundsCard()),
          ],
        ),
        const SizedBox(height: 16),
        if (_inRest)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _skipRest,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: Color(0xFF6BCB9B)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Skip Rest →',
                  style: TextStyle(
                      color: Color(0xFF6BCB9B),
                      fontWeight: FontWeight.bold)),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _intervalCard(String label, int seconds, Function(int) onChanged) {
    return Container(
      padding: const EdgeInsets.all(12),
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
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 4),
          Text('${seconds}s',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  if (seconds > 10) onChanged(seconds - 10);
                },
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F0F0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child:
                      const Icon(Icons.remove, size: 14),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => onChanged(seconds + 10),
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB07FD4),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.add,
                      size: 14, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _roundsCard() {
    return Container(
      padding: const EdgeInsets.all(12),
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
      child: Column(
        children: [
          const Text('Rounds',
              style: TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 4),
          Text('$_rounds',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  if (_rounds > 1) setState(() => _rounds--);
                },
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F0F0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.remove, size: 14),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => setState(() => _rounds++),
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB07FD4),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.add,
                      size: 14, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _secondsBtn('-10s', () => _addTime(-10)),
            const SizedBox(width: 20),
            _playPauseBtn(),
            const SizedBox(width: 20),
            _secondsBtn('+10s', () => _addTime(10)),
          ],
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: _stop,
          child: const Text('Reset',
              style: TextStyle(color: Colors.black54, fontSize: 15)),
        ),
      ],
    );
  }

  Widget _secondsBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 3)),
          ],
        ),
        child: Center(
          child: Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 13)),
        ),
      ),
    );
  }

  Widget _playPauseBtn() {
    return GestureDetector(
      onTap: _isRunning ? _pause : _start,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _inRest
                ? [const Color(0xFF6BCB9B), const Color(0xFF4CAF50)]
                : [const Color(0xFFB07FD4), const Color(0xFF9059C3)],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: _timerColor.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(
          _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
          color: Colors.white,
          size: 40,
        ),
      ),
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color bgColor;

  _TimerRingPainter(
      {required this.progress, required this.color, required this.bgColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;

    final bgPaint = Paint()
      ..color = bgColor
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = 14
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
  bool shouldRepaint(_TimerRingPainter old) => old.progress != progress;
}

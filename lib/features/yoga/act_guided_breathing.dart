import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum _BreathingMode {
  box,
  fourSevenEight,
  relaxation,
  pregnancy,
  labor,
  postpartum,
}

class GuidedBreathingScreen extends StatefulWidget {
  const GuidedBreathingScreen({Key? key}) : super(key: key);

  @override
  State<GuidedBreathingScreen> createState() => _GuidedBreathingScreenState();
}

class _GuidedBreathingScreenState extends State<GuidedBreathingScreen>
    with TickerProviderStateMixin {
  _BreathingMode _mode = _BreathingMode.box;
  bool _isRunning = false;
  int _phase = 0; // 0=inhale 1=hold 2=exhale 3=hold2
  int _phaseSeconds = 0;
  int _totalSeconds = 0;
  int _sessionSeconds = 0;
  bool _voiceEnabled = true;
  bool _soundEnabled = true;
  Timer? _timer;

  late AnimationController _circleCtrl;
  late AnimationController _textCtrl;
  late Animation<double> _circleAnim;
  late Animation<double> _textAnim;

  static const _patterns = {
    _BreathingMode.box: [4, 4, 4, 4],
    _BreathingMode.fourSevenEight: [4, 7, 8, 0],
    _BreathingMode.relaxation: [4, 2, 6, 0],
    _BreathingMode.pregnancy: [4, 2, 4, 2],
    _BreathingMode.labor: [3, 0, 3, 0],
    _BreathingMode.postpartum: [4, 4, 6, 0],
  };

  static const _modeLabels = {
    _BreathingMode.box: 'Box Breathing',
    _BreathingMode.fourSevenEight: '4-7-8',
    _BreathingMode.relaxation: 'Relaxation',
    _BreathingMode.pregnancy: 'Pregnancy',
    _BreathingMode.labor: 'Labor',
    _BreathingMode.postpartum: 'Postpartum',
  };

  static const _modeEmojis = {
    _BreathingMode.box: '📦',
    _BreathingMode.fourSevenEight: '4️⃣',
    _BreathingMode.relaxation: '😌',
    _BreathingMode.pregnancy: '🤰',
    _BreathingMode.labor: '💪',
    _BreathingMode.postpartum: '👶',
  };

  List<int> get _pattern => _patterns[_mode]!;

  @override
  void initState() {
    super.initState();
    _phaseSeconds = _pattern[0];
    _totalSeconds = _pattern[0];

    _circleCtrl = AnimationController(vsync: this);
    _textCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _textAnim =
        CurvedAnimation(parent: _textCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _circleCtrl.dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  void _start() {
    if (_isRunning) return;
    setState(() {
      _isRunning = true;
      _phase = 0;
      _phaseSeconds = _pattern[0];
      _totalSeconds = _pattern[0];
    });
    _animatePhase();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _sessionSeconds++;
        if (_phaseSeconds > 0) {
          _phaseSeconds--;
        } else {
          _nextPhase();
        }
      });
    });
  }

  void _animatePhase() {
    _circleCtrl.stop();
    final dur = Duration(seconds: _pattern[_phase]);

    switch (_phase) {
      case 0: // inhale — expand
        _circleCtrl.duration = dur;
        _circleAnim = Tween<double>(begin: 0.6, end: 1.0).animate(
            CurvedAnimation(parent: _circleCtrl, curve: Curves.easeInOut));
        _circleCtrl.forward(from: 0);
        break;
      case 1: // hold — stay big
        _circleCtrl.duration = dur;
        _circleAnim = Tween<double>(begin: 1.0, end: 1.0).animate(_circleCtrl);
        _circleCtrl.forward(from: 0);
        break;
      case 2: // exhale — shrink
        _circleCtrl.duration = dur;
        _circleAnim = Tween<double>(begin: 1.0, end: 0.6).animate(
            CurvedAnimation(parent: _circleCtrl, curve: Curves.easeInOut));
        _circleCtrl.forward(from: 0);
        break;
      case 3: // hold small
        _circleCtrl.duration = dur;
        _circleAnim = Tween<double>(begin: 0.6, end: 0.6).animate(_circleCtrl);
        _circleCtrl.forward(from: 0);
        break;
    }

    _textCtrl.forward(from: 0);
  }

  void _nextPhase() {
    int next = _phase + 1;
    while (next < _pattern.length && _pattern[next] == 0) {
      next++;
    }
    if (next >= _pattern.length) next = 0;
    setState(() {
      _phase = next;
      _phaseSeconds = _pattern[next];
      _totalSeconds = _pattern[next];
    });
    HapticFeedback.lightImpact();
    _animatePhase();
  }

  void _stop() {
    _timer?.cancel();
    _circleCtrl.stop();
    setState(() {
      _isRunning = false;
      _phase = 0;
      _phaseSeconds = _pattern[0];
      _totalSeconds = _pattern[0];
      _sessionSeconds = 0;
    });
  }

  String get _phaseLabel {
    final labels = ['Breathe In', 'Hold', 'Breathe Out', 'Hold'];
    return labels[_phase];
  }

  Color get _phaseColor {
    switch (_phase) {
      case 0:
        return const Color(0xFFB07FD4);
      case 1:
        return const Color(0xFFFCAE68);
      case 2:
        return const Color(0xFF6BCB9B);
      case 3:
        return const Color(0xFF6B9FD4);
    }
    return const Color(0xFFB07FD4);
  }

  String _fmtSession(int s) {
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0A2E),
      body: Stack(
        children: [
          // Gradient background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF2D1250), Color(0xFF0D0520)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                const SizedBox(height: 20),
                _buildModeScroll(),
                const Spacer(),
                _buildBreathingCircle(),
                const SizedBox(height: 24),
                _buildPhaseInfo(),
                const Spacer(),
                _buildBottomControls(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back,
                  color: Colors.white, size: 18),
            ),
          ),
          const Spacer(),
          Column(
            children: [
              Text('Guided Breathing',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18)),
              Text(_fmtSession(_sessionSeconds),
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.6), fontSize: 12)),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              _topBtn(
                  _voiceEnabled ? Icons.volume_up : Icons.volume_off,
                  () => setState(() => _voiceEnabled = !_voiceEnabled)),
              const SizedBox(width: 8),
              _topBtn(
                  _soundEnabled ? Icons.music_note : Icons.music_off,
                  () => setState(() => _soundEnabled = !_soundEnabled),
                  active: _soundEnabled),
            ],
          ),
        ],
      ),
    );
  }

  Widget _topBtn(IconData icon, VoidCallback onTap, {bool active = true}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(active ? 0.15 : 0.05),
          shape: BoxShape.circle,
        ),
        child: Icon(icon,
            color: active ? Colors.white : Colors.white38, size: 18),
      ),
    );
  }

  Widget _buildModeScroll() {
    final modes = _BreathingMode.values;
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: modes.length,
        itemBuilder: (_, i) {
          final selected = _mode == modes[i];
          return GestureDetector(
            onTap: () {
              _stop();
              setState(() => _mode = modes[i]);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? _phaseColor
                    : Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_modeEmojis[modes[i]]!,
                      style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Text(
                    _modeLabels[modes[i]]!,
                    style: TextStyle(
                      color: selected
                          ? Colors.white
                          : Colors.white.withOpacity(0.7),
                      fontSize: 13,
                      fontWeight: selected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBreathingCircle() {
    return AnimatedBuilder(
      animation: _isRunning ? _circleCtrl : const AlwaysStoppedAnimation(0.0),
      builder: (_, __) {
        final scale = _isRunning ? (_circleAnim.value) : 0.7;
        return Center(
          child: SizedBox(
            width: 280,
            height: 280,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer glow rings
                ...List.generate(3, (i) {
                  final opacity = (0.08 - i * 0.02) * scale;
                  return Transform.scale(
                    scale: scale + i * 0.12,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _phaseColor.withOpacity(opacity),
                      ),
                    ),
                  );
                }),
                // Main circle
                Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          _phaseColor.withOpacity(0.8),
                          _phaseColor.withOpacity(0.4),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _phaseColor.withOpacity(0.4),
                          blurRadius: 30,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        _isRunning ? '$_phaseSeconds' : '▶',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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

  Widget _buildPhaseInfo() {
    return FadeTransition(
      opacity: _isRunning ? _textAnim : const AlwaysStoppedAnimation(1.0),
      child: Column(
        children: [
          Text(
            _isRunning ? _phaseLabel : 'Tap to begin',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pattern.length, (i) {
              if (_pattern[i] == 0) return const SizedBox.shrink();
              final phases = ['In', 'Hold', 'Out', 'Hold'];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  children: [
                    Text('${_pattern[i]}s',
                        style: TextStyle(
                          color: _isRunning && _phase == i
                              ? _phaseColor
                              : Colors.white.withOpacity(0.5),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        )),
                    Text(phases[i],
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 11,
                        )),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (_isRunning)
          GestureDetector(
            onTap: _stop,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.stop_rounded,
                  color: Colors.white, size: 28),
            ),
          )
        else
          GestureDetector(
            onTap: _start,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  _phaseColor,
                  _phaseColor.withOpacity(0.7),
                ]),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _phaseColor.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 36),
            ),
          ),
      ],
    );
  }
}

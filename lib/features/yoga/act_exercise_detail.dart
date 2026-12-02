import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/exercise_model.dart';
import '../../models/yoga_models.dart';
import '../../state/yoga_state.dart';
import 'act_workout_session_player.dart';
import 'act_workout_music.dart';
import 'exercise_to_workout.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design tokens (shared with the phase screen / yoga home)
// ─────────────────────────────────────────────────────────────────────────────
class _C {
  static const bg = Color(0xFFF7F4F0);
  static const ink = Color(0xFF1F1A24);
  static const inkMuted = Color(0xFF6B6672);
  static const inkFaint = Color(0xFF9A95A0);
  static const line = Color(0xFFEAE5DF);
  static const body = Color(0xFF3C3744);

  static const rose = Color(0xFFC8566B);
  static const roseDeep = Color(0xFFA63F55);
  static const green = Color(0xFF5E9473);
  static const amber = Color(0xFFC58A2B);
  static const violet = Color(0xFF7C6BB0);
}

Route<T> _fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
  transitionDuration: const Duration(milliseconds: 380),
  reverseTransitionDuration: const Duration(milliseconds: 280),
  pageBuilder: (_, __, ___) => page,
  transitionsBuilder: (_, anim, __, child) {
    final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  },
);

// ─────────────────────────────────────────────────────────────────────────────
// Small reusable pieces
// ─────────────────────────────────────────────────────────────────────────────

/// Scale-down press feedback.
class _Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double scale;
  const _Pressable({
    required this.child,
    required this.onTap,
    this.scale = 0.95,
  });

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;
  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Fades + lifts its child in the first time it is built (i.e. when it scrolls
/// near the viewport) and stays alive so it never replays.
class _Reveal extends StatefulWidget {
  final Widget child;
  final int delayIndex;
  const _Reveal({required this.child, this.delayIndex = 0});

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 520 + widget.delayIndex * 90),
      curve: Curves.easeOutCubic,
      child: widget.child,
      builder: (_, v, c) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, (1 - v) * 26), child: c),
      ),
    );
  }
}

/// Pops a widget in with a little overshoot.
Widget _pop({required int index, required Widget child, int baseMs = 380}) =>
    TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: baseMs + index * 90),
      curve: Curves.easeOutBack,
      child: child,
      builder: (_, v, c) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.scale(scale: v.clamp(0.0, 1.4), child: c),
      ),
    );

/// Fade + slide for list items.
Widget _fadeRise({
  required int index,
  required Widget child,
  double dx = 0,
  double dy = 12,
}) => TweenAnimationBuilder<double>(
  tween: Tween(begin: 0, end: 1),
  duration: Duration(milliseconds: 380 + index * 90),
  curve: Curves.easeOutCubic,
  child: child,
  builder: (_, v, c) => Opacity(
    opacity: v.clamp(0.0, 1.0),
    child: Transform.translate(
      offset: Offset((1 - v) * dx, (1 - v) * dy),
      child: c,
    ),
  ),
);

// ─────────────────────────────────────────────────────────────────────────────
// Illustration: a softly breathing, slowly turning lotus
// ─────────────────────────────────────────────────────────────────────────────
class _LotusPainter extends CustomPainter {
  final double t; // 0..1 ambient
  final Color color;
  _LotusPainter(this.t, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final breathe = 1 + 0.05 * math.sin(t * math.pi);

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(breathe);

    for (var layer = 0; layer < 3; layer++) {
      final petals = layer == 1 ? 6 : 8;
      final scale = 1.0 - layer * 0.28;
      final spin = (layer.isEven ? 1 : -1) * t * 0.35;
      final fill = Paint()
        ..style = PaintingStyle.fill
        ..color = color.withValues(alpha: 0.10 + layer * 0.05);
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = color.withValues(alpha: 0.35);

      for (var i = 0; i < petals; i++) {
        canvas.save();
        canvas.rotate(2 * math.pi * i / petals + spin + (layer * math.pi / 8));
        final rect = Rect.fromCenter(
          center: Offset(0, -r * 0.5 * scale),
          width: r * 0.42 * scale,
          height: r * 0.95 * scale,
        );
        canvas.drawOval(rect, fill);
        canvas.drawOval(rect, stroke);
        canvas.restore();
      }
    }
    canvas.drawCircle(
      Offset.zero,
      r * 0.09,
      Paint()..color = color.withValues(alpha: 0.6),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LotusPainter old) => old.t != t || old.color != color;
}

class _Lotus extends StatelessWidget {
  final Animation<double> anim;
  final double size;
  final Color color;
  const _Lotus({required this.anim, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: anim,
      builder: (_, __) => CustomPaint(
        size: Size(size, size),
        painter: _LotusPainter(anim.value, color),
      ),
    );
  }
}

/// Animated equalizer bars (used on the music button).
class _Equalizer extends StatelessWidget {
  final Animation<double> anim;
  final Color color;
  const _Equalizer({required this.anim, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: anim,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < 4; i++)
              Container(
                width: 4,
                height:
                    8 +
                    16 *
                        (0.5 +
                            0.5 *
                                math.sin(
                                  anim.value * math.pi * (2 + i) + i * 1.3,
                                )),
                margin: EdgeInsets.only(left: i == 0 ? 0 : 3),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class ExerciseDetailScreen extends StatefulWidget {
  final Exercise exercise;

  const ExerciseDetailScreen({Key? key, required this.exercise})
    : super(key: key);

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen>
    with TickerProviderStateMixin {
  static const double _expandedHeight = 360;

  bool _isBookmarked = false;

  late final AnimationController _ambient; // endless gentle motion
  late final AnimationController _intro; // hero entrance
  late final Animation<double> _chipA;
  late final Animation<double> _titleA;

  static const _phaseOrder = ['period', 'follicular', 'ovulation', 'luteal'];
  static const _phaseIcon = {
    'period': Icons.nightlight_outlined,
    'follicular': Icons.spa_outlined,
    'ovulation': Icons.wb_sunny_outlined,
    'luteal': Icons.eco_outlined,
  };
  static const _phaseLabel = {
    'period': 'Menstrual',
    'follicular': 'Follicular',
    'ovulation': 'Ovulation',
    'luteal': 'Luteal',
  };
  static const _phaseColor = {
    'period': _C.rose,
    'follicular': _C.green,
    'ovulation': _C.amber,
    'luteal': _C.violet,
  };
  static const _statusColor = {
    'recommended': _C.green,
    'modify': _C.amber,
    'avoid': _C.rose,
  };
  static const _statusIcon = {
    'recommended': Icons.check_circle_rounded,
    'modify': Icons.tune_rounded,
    'avoid': Icons.block_rounded,
  };

  @override
  void initState() {
    super.initState();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
    _chipA = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
    );
    _titleA = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _ambient.dispose();
    _intro.dispose();
    super.dispose();
  }

  String _resolveImage() {
    final ex = widget.exercise;
    if (ex.imageUrl.isNotEmpty) return ex.imageUrl;
    if (ex.thumbnailUrl.isNotEmpty) return ex.thumbnailUrl;
    final name = ex.name.toLowerCase();
    if (name.contains('relax') ||
        name.contains('sleep') ||
        name.contains('rest')) {
      return 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=900&auto=format&fit=crop';
    }
    if (name.contains('morning') ||
        name.contains('flow') ||
        name.contains('yoga')) {
      return 'https://images.unsplash.com/photo-1599901860904-17e6ed7083a0?q=80&w=900&auto=format&fit=crop';
    }
    if (name.contains('strength') ||
        name.contains('core') ||
        name.contains('hiit')) {
      return 'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=900&auto=format&fit=crop';
    }
    if (name.contains('stretch') || name.contains('flex')) {
      return 'https://images.unsplash.com/photo-1506629082955-511b1aa562c8?q=80&w=900&auto=format&fit=crop';
    }
    if (name.contains('breath') || name.contains('meditat')) {
      return 'https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=900&auto=format&fit=crop';
    }
    return 'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=900&auto=format&fit=crop';
  }

  Color _difficultyColor() {
    switch (widget.exercise.difficulty.toLowerCase()) {
      case 'beginner':
        return _C.green;
      case 'intermediate':
        return _C.amber;
      case 'advanced':
        return _C.rose;
      default:
        return _C.violet;
    }
  }

  void _startWorkout() {
    HapticFeedback.mediumImpact();
    final workout = exerciseToYogaWorkout(widget.exercise);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutSessionPlayerScreen(workout: workout),
      ),
    );
  }

  void _openMusic() {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WorkoutMusicScreen()),
    );
  }

  // ── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;
    final durationMinutes = ex.durationOptionsSeconds.isNotEmpty
        ? ex.durationOptionsSeconds.first ~/ 60
        : 15;
    final calories = durationMinutes * ex.estimatedCaloriesPerMinute;
    final bottom = MediaQuery.of(context).padding.bottom;

    Widget block(Widget w, [int i = 0]) => _Reveal(
      delayIndex: i,
      child: Padding(padding: const EdgeInsets.only(bottom: 28), child: w),
    );

    final blocks = <Widget>[
      block(_buildStatsBar(durationMinutes, calories, ex)),
      block(_buildActionButtons(), 1),
      if (ex.benefits.isNotEmpty)
        block(
          _section(
            Icons.auto_awesome_outlined,
            _C.amber,
            'Benefits',
            _buildBenefitsContent(ex.benefits),
          ),
        ),
      if (ex.instructions.isNotEmpty)
        block(
          _section(
            Icons.format_list_numbered_rounded,
            _C.rose,
            'How to do it',
            _buildInstructionsContent(ex.instructions),
          ),
        ),
      if (ex.menstrualCycle.isNotEmpty)
        block(
          _section(
            Icons.calendar_month_outlined,
            _C.violet,
            'Cycle phase guide',
            _buildCyclePhaseCards(ex),
            pad: false,
          ),
        ),
      if (ex.pregnancySafetyNote.isNotEmpty ||
          ex.postpartumSafetyNote.isNotEmpty)
        block(
          _section(
            Icons.pregnant_woman_rounded,
            _C.green,
            'Pregnancy & postpartum',
            _buildPregnancyContent(ex),
          ),
        ),
      if (ex.precautions.isNotEmpty)
        block(
          _section(
            Icons.health_and_safety_outlined,
            _C.rose,
            'Precautions',
            _buildPrecautionsContent(ex.precautions),
          ),
        ),
      if (ex.bodyArea.isNotEmpty)
        block(
          _section(
            Icons.accessibility_new_rounded,
            _C.violet,
            'Targets',
            _buildBodyAreaChips(ex),
          ),
        ),
      block(_buildRelatedExercises(ex)),
    ];

    return Scaffold(
      backgroundColor: _C.bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildHero(ex),
          SliverPadding(
            padding: EdgeInsets.only(top: 20, bottom: 12 + bottom),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => blocks[i],
                childCount: blocks.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Hero ─────────────────────────────────────────────────────────────────
  Widget _glassButton({required Widget child, required VoidCallback onTap}) {
    return _Pressable(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(child: child),
      ),
    );
  }

  Widget _heroChip(IconData icon, String label, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _reveal(Animation<double> a, Widget child, {double dy = 0.4}) {
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, dy),
          end: Offset.zero,
        ).animate(a),
        child: child,
      ),
    );
  }

  SliverAppBar _buildHero(Exercise ex) {
    final imageUrl = _resolveImage();
    final diffColor = _difficultyColor();

    return SliverAppBar(
      pinned: true,
      expandedHeight: _expandedHeight,
      backgroundColor: _C.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leadingWidth: 68,
      leading: Padding(
        padding: const EdgeInsets.fromLTRB(20, 7, 0, 7),
        child: _glassButton(
          onTap: () => Navigator.pop(context),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 17,
            color: _C.ink,
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 7, 20, 7),
          child: _glassButton(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _isBookmarked = !_isBookmarked);
            },
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 380),
              switchInCurve: Curves.elasticOut,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                _isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                key: ValueKey(_isBookmarked),
                size: 20,
                color: _isBookmarked ? _C.rose : _C.ink,
              ),
            ),
          ),
        ),
      ],
      flexibleSpace: LayoutBuilder(
        builder: (ctx, c) {
          final top = MediaQuery.of(ctx).padding.top;
          final minH = kToolbarHeight + top;
          final maxH = _expandedHeight + top;
          final t = ((c.maxHeight - minH) / (maxH - minH))
              .clamp(0.0, 1.0)
              .toDouble();
          final stretch = ((c.maxHeight - maxH) / maxH)
              .clamp(0.0, 0.4)
              .toDouble();
          final smallOpacity = ((0.4 - t) / 0.4).clamp(0.0, 1.0).toDouble();

          return Stack(
            fit: StackFit.expand,
            children: [
              // Illustrated placeholder (shows while loading / on error)
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFBE3E6), Color(0xFFE7E1F4)],
                  ),
                ),
                child: Align(
                  alignment: const Alignment(0, -0.35),
                  child: _Lotus(anim: _ambient, size: 190, color: _C.roseDeep),
                ),
              ),
              // Photo with parallax + stretch
              Transform.translate(
                offset: Offset(0, (1 - t) * 40),
                child: Transform.scale(
                  scale: 1 + stretch,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    frameBuilder: (_, child, frame, sync) => sync
                        ? child
                        : AnimatedOpacity(
                            opacity: frame == null ? 0 : 1,
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeOut,
                            child: child,
                          ),
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
              // Readability gradient
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    stops: [0.0, 0.55, 1.0],
                    colors: [
                      Color(0xE61F1A24),
                      Color(0x331F1A24),
                      Color(0x00000000),
                    ],
                  ),
                ),
              ),
              // Blend into the page colour as the header collapses
              IgnorePointer(
                child: Opacity(
                  opacity: (1 - t * 1.4).clamp(0.0, 1.0).toDouble(),
                  child: const ColoredBox(color: _C.bg),
                ),
              ),
              // Expanded content
              Positioned(
                left: 20,
                right: 20,
                bottom: 24,
                child: Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, (1 - t) * 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _reveal(
                          _chipA,
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _heroChip(
                                Icons.self_improvement_rounded,
                                ex.category.isNotEmpty
                                    ? ex.category
                                    : 'Workout',
                                _C.ink,
                              ),
                              _heroChip(
                                Icons.signal_cellular_alt_rounded,
                                ex.difficulty.isNotEmpty
                                    ? ex.difficulty
                                    : 'Beginner',
                                diffColor,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _reveal(
                          _titleA,
                          Text(
                            ex.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              height: 1.1,
                            ),
                          ),
                          dy: 0.25,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Collapsed title
              Positioned(
                top: top,
                left: 72,
                right: 72,
                height: kToolbarHeight,
                child: Opacity(
                  opacity: smallOpacity,
                  child: Transform.translate(
                    offset: Offset(0, (1 - smallOpacity) * 8),
                    child: Center(
                      child: Text(
                        ex.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: _C.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Section scaffolding ──────────────────────────────────────────────────
  Widget _section(
    IconData icon,
    Color color,
    String title,
    Widget content, {
    bool pad = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: _pop(
                  index: 0,
                  baseMs: 450,
                  child: Icon(icon, size: 18, color: color),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: _C.ink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (pad)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: content,
          )
        else
          content,
      ],
    );
  }

  BoxDecoration _cardDeco({Color? tint, Color? border}) => BoxDecoration(
    color: tint ?? Colors.white,
    borderRadius: BorderRadius.circular(22),
    border: Border.all(color: border ?? _C.line),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.04),
        blurRadius: 18,
        offset: const Offset(0, 8),
      ),
    ],
  );

  // ── Stats ────────────────────────────────────────────────────────────────
  Widget _floaty(
    Widget icon, {
    double amp = 2.5,
    double rot = 0,
    double scale = 0,
    double phase = 0,
  }) {
    return AnimatedBuilder(
      animation: _ambient,
      child: icon,
      builder: (_, c) {
        final v =
            Curves.easeInOut.transform(
              (_ambient.value + phase) % 1.0 > 0.5
                  ? 1 - (_ambient.value + phase) % 1.0
                  : (_ambient.value + phase) % 1.0,
            ) *
            2;
        return Transform.translate(
          offset: Offset(0, -amp * v),
          child: Transform.rotate(
            angle: rot * (v - 0.5),
            child: Transform.scale(scale: 1 + scale * v, child: c),
          ),
        );
      },
    );
  }

  Widget _stat({
    required IconData icon,
    required Color color,
    required Widget value,
    required String label,
    required Widget Function(Widget) motion,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(child: motion(Icon(icon, size: 21, color: color))),
          ),
          const SizedBox(height: 8),
          FittedBox(fit: BoxFit.scaleDown, child: value),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: _C.inkFaint),
          ),
        ],
      ),
    );
  }

  Widget _countText(int end, String Function(int) fmt) =>
      TweenAnimationBuilder<int>(
        tween: IntTween(begin: 0, end: end),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => Text(
          fmt(v),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13.5,
            color: _C.ink,
          ),
        ),
      );

  Widget _statValue(String s) => Text(
    s,
    style: const TextStyle(
      fontWeight: FontWeight.w800,
      fontSize: 13.5,
      color: _C.ink,
    ),
  );

  Widget _vDivider() => Container(width: 1, height: 52, color: _C.line);

  Widget _buildStatsBar(int durationMinutes, int calories, Exercise ex) {
    final equip = ex.equipmentRequired
        ? (ex.equipment.isNotEmpty ? ex.equipment.first.toString() : 'Required')
        : 'None';
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      decoration: _cardDeco(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stat(
            icon: Icons.timer_outlined,
            color: _C.violet,
            value: _countText(durationMinutes, (v) => '$v min'),
            label: 'Duration',
            motion: (i) => _floaty(i, amp: 0, rot: 0.5),
          ),
          _vDivider(),
          _stat(
            icon: Icons.local_fire_department_outlined,
            color: _C.rose,
            value: _countText(calories, (v) => '~$v kcal'),
            label: 'Calories',
            motion: (i) => _floaty(i, amp: 1.5, scale: 0.12, phase: 0.2),
          ),
          _vDivider(),
          _stat(
            icon: Icons.show_chart_rounded,
            color: _C.amber,
            value: _statValue(ex.impact.isNotEmpty ? ex.impact : 'Low'),
            label: 'Impact',
            motion: (i) => _floaty(i, amp: 3, phase: 0.4),
          ),
          _vDivider(),
          _stat(
            icon: ex.equipmentRequired
                ? Icons.fitness_center_rounded
                : Icons.check_circle_outline_rounded,
            color: _C.green,
            value: _statValue(equip),
            label: 'Equipment',
            motion: (i) => _floaty(
              i,
              amp: 0,
              rot: ex.equipmentRequired ? 0.5 : 0,
              scale: 0.08,
              phase: 0.6,
            ),
          ),
        ],
      ),
    );
  }

  // ── Action buttons ───────────────────────────────────────────────────────
  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _Pressable(
              onTap: _startWorkout,
              scale: 0.97,
              child: AnimatedBuilder(
                animation: _ambient,
                builder: (_, __) {
                  final v = Curves.easeInOut.transform(_ambient.value);
                  return Container(
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_C.rose, _C.roseDeep],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: _C.rose.withValues(alpha: 0.28 + 0.14 * v),
                          blurRadius: 16 + 10 * v,
                          offset: Offset(0, 8 + 2 * v),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Stack(
                        children: [
                          // lotus watermark
                          Positioned(
                            right: -26,
                            top: -34,
                            child: _Lotus(
                              anim: _ambient,
                              size: 120,
                              color: Colors.white,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 44,
                                  height: 44,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Transform.scale(
                                        scale: 1 + 0.3 * v,
                                        child: Container(
                                          width: 38,
                                          height: 38,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white.withValues(
                                              alpha: 0.22 * (1 - v),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: 38,
                                        height: 38,
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Transform.translate(
                                          offset: Offset(1 + 1.5 * v, 0),
                                          child: const Icon(
                                            Icons.play_arrow_rounded,
                                            color: _C.rose,
                                            size: 26,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Start workout',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                    SizedBox(height: 1),
                                    Text(
                                      'Guided session',
                                      style: TextStyle(
                                        color: Color(0xCCFFFFFF),
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          _Pressable(
            onTap: _openMusic,
            child: Container(
              width: 64,
              height: 64,
              decoration: _cardDeco().copyWith(
                borderRadius: BorderRadius.circular(22),
              ),
              child: Center(
                child: _Equalizer(anim: _ambient, color: _C.violet),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Benefits ─────────────────────────────────────────────────────────────
  Widget _buildBenefitsContent(String benefits) {
    final items = benefits
        .split(RegExp(r'[•\n\-]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .take(6)
        .toList();
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: _cardDeco(),
        child: Text(
          benefits,
          style: const TextStyle(fontSize: 14, color: _C.body, height: 1.55),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDeco(),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _pop(
                    index: i,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _C.green.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 15,
                        color: _C.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _fadeRise(
                      index: i,
                      dx: 10,
                      dy: 0,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          items[i],
                          style: const TextStyle(
                            fontSize: 14,
                            color: _C.body,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── Instructions (timeline) ──────────────────────────────────────────────
  Widget _buildInstructionsContent(String instructions) {
    final steps = instructions
        .split(RegExp(r'\n+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .take(8)
        .toList();
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: _cardDeco(),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 28,
                    child: Column(
                      children: [
                        _pop(
                          index: i,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: _C.rose,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (i < steps.length - 1)
                          Expanded(
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: Duration(milliseconds: 500 + i * 90),
                              curve: Curves.easeOutCubic,
                              builder: (_, v, __) => FractionallySizedBox(
                                heightFactor: v,
                                alignment: Alignment.topCenter,
                                child: Container(
                                  width: 2,
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _C.rose.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(1),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _fadeRise(
                      index: i,
                      dx: 10,
                      dy: 0,
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: 4,
                          bottom: i == steps.length - 1 ? 0 : 18,
                        ),
                        child: Text(
                          steps[i],
                          style: const TextStyle(
                            fontSize: 14,
                            color: _C.body,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── Cycle phase guide ────────────────────────────────────────────────────
  Widget _buildCyclePhaseCards(Exercise ex) {
    final phases = _phaseOrder
        .where((p) => ex.menstrualCycle.containsKey(p))
        .toList();

    return SizedBox(
      height: 158,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: phases.length,
        itemBuilder: (ctx, i) {
          final phase = phases[i];
          final mod = ex.menstrualCycle[phase]!;
          final statusColor = _statusColor[mod.status] ?? _C.violet;
          final phaseColor = _phaseColor[phase] ?? _C.violet;

          return _fadeRise(
            index: i,
            dx: 24,
            dy: 0,
            child: Container(
              width: 176,
              margin: EdgeInsets.only(right: i < phases.length - 1 ? 12 : 0),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: phaseColor.withValues(alpha: 0.28)),
                boxShadow: [
                  BoxShadow(
                    color: phaseColor.withValues(alpha: 0.10),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: phaseColor.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: _floaty(
                            Icon(
                              _phaseIcon[phase] ?? Icons.spa_outlined,
                              size: 18,
                              color: phaseColor,
                            ),
                            amp: 1.5,
                            rot: 0.3,
                            phase: i * 0.2,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _statusIcon[mod.status] ??
                                  Icons.info_outline_rounded,
                              size: 11,
                              color: statusColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              mod.status.toUpperCase(),
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _phaseLabel[phase] ?? phase,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: _C.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Text(
                      mod.modification.isNotEmpty
                          ? mod.modification
                          : 'Safe to practise',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: _C.inkMuted,
                        height: 1.35,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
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

  // ── Pregnancy & postpartum ───────────────────────────────────────────────
  Widget _buildPregnancyContent(Exercise ex) {
    return Column(
      children: [
        if (ex.pregnancySafetyNote.isNotEmpty)
          _buildInfoCard(
            Icons.pregnant_woman_rounded,
            'Pregnancy',
            ex.pregnancySafetyNote,
            _C.green,
          ),
        if (ex.postpartumSafetyNote.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(
              top: ex.pregnancySafetyNote.isNotEmpty ? 12 : 0,
            ),
            child: _buildInfoCard(
              Icons.child_friendly_outlined,
              'Postpartum',
              ex.postpartumSafetyNote,
              _C.amber,
            ),
          ),
      ],
    );
  }

  Widget _buildInfoCard(
    IconData icon,
    String title,
    String text,
    Color accent,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: _floaty(
                Icon(icon, size: 19, color: accent),
                amp: 1.5,
                rot: 0.2,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13,
                    color: _C.body,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Precautions ──────────────────────────────────────────────────────────
  Widget _buildPrecautionsContent(String precautions) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.rose.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.rose.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // gentle attention wiggle, once
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOut,
            builder: (_, v, child) => Transform.rotate(
              angle: math.sin(v * math.pi * 6) * 0.22 * (1 - v),
              child: child,
            ),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _C.rose.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: _C.rose,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                precautions,
                style: const TextStyle(
                  fontSize: 13,
                  color: _C.body,
                  height: 1.55,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Targets ──────────────────────────────────────────────────────────────
  Widget _buildBodyAreaChips(Exercise ex) {
    final areas = [
      ...ex.bodyArea,
      ...ex.muscleGroups.take(3),
    ].toSet().take(8).toList();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < areas.length; i++)
          _pop(
            index: i,
            baseMs: 300,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _C.violet.withValues(alpha: 0.28)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.adjust_rounded,
                    size: 13,
                    color: _C.violet.withValues(alpha: 0.9),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    areas[i].toString(),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _C.violet,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // ── Related ──────────────────────────────────────────────────────────────
  Widget _buildRelatedExercises(Exercise ex) {
    final allExercises = context.read<YogaState>().exercises;
    final related = allExercises
        .where(
          (e) =>
              e.id != ex.id &&
              (e.category == ex.category ||
                  e.bodyArea.any((a) => ex.bodyArea.contains(a))),
        )
        .take(5)
        .toList();

    if (related.isEmpty) return const SizedBox.shrink();

    return _section(
      Icons.explore_outlined,
      _C.green,
      'You might also like',
      SizedBox(
        height: 196,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          physics: const BouncingScrollPhysics(),
          itemCount: related.length,
          itemBuilder: (ctx, i) {
            final rel = related[i];
            final relImg = rel.imageUrl.isNotEmpty
                ? rel.imageUrl
                : rel.thumbnailUrl.isNotEmpty
                ? rel.thumbnailUrl
                : 'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=400&auto=format&fit=crop';
            final relDur = rel.durationOptionsSeconds.isNotEmpty
                ? rel.durationOptionsSeconds.first ~/ 60
                : 15;
            return _fadeRise(
              index: i,
              dx: 24,
              dy: 0,
              child: _Pressable(
                scale: 0.96,
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.pushReplacement(
                    ctx,
                    _fadeRoute(ExerciseDetailScreen(exercise: rel)),
                  );
                },
                child: Container(
                  width: 150,
                  margin: EdgeInsets.only(
                    right: i < related.length - 1 ? 12 : 0,
                  ),
                  decoration: _cardDeco(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(21),
                        ),
                        child: SizedBox(
                          height: 108,
                          width: double.infinity,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Container(
                                color: _C.green.withValues(alpha: 0.12),
                              ),
                              Center(
                                child: Icon(
                                  Icons.self_improvement_rounded,
                                  size: 32,
                                  color: _C.green.withValues(alpha: 0.5),
                                ),
                              ),
                              Image.network(
                                relImg,
                                fit: BoxFit.cover,
                                cacheWidth: 400,
                                frameBuilder: (_, child, frame, sync) => sync
                                    ? child
                                    : AnimatedOpacity(
                                        opacity: frame == null ? 0 : 1,
                                        duration: const Duration(
                                          milliseconds: 300,
                                        ),
                                        child: child,
                                      ),
                                errorBuilder: (_, __, ___) =>
                                    const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              rel.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                                height: 1.25,
                                color: _C.ink,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(
                                  Icons.timer_outlined,
                                  size: 12,
                                  color: _C.inkFaint,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$relDur min',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: _C.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      pad: false,
    );
  }
}

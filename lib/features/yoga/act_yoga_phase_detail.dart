import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/exercise_model.dart';
import '../../state/yoga_state.dart';
import 'act_exercise_detail.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design tokens (same as act_yoga_home.dart / act_pose_library.dart)
// ─────────────────────────────────────────────────────────────────────────────
class _C {
  static const bg = Color(0xFFF7F4F0);
  static const ink = Color(0xFF1F1A24);
  static const inkMuted = Color(0xFF6B6672);
  static const inkFaint = Color(0xFF9A95A0);
  static const line = Color(0xFFEAE5DF);
  static const tint = Color(0xFFEFEAE4);
}

// ─────────────────────────────────────────────────────────────────────────────
// Phase content. Wording is deliberately hedged: these are typical patterns,
// not guarantees, and nothing here is medical advice.
// ─────────────────────────────────────────────────────────────────────────────
class _PhaseMeta {
  final String key;
  final String name;
  final String tag;
  final String desc;
  final IconData icon;
  final Color accent;
  final List<Color> gradient;
  final int energy; // 1–5, typical
  final List<String> styles;
  final List<String> tips;
  final List<String> aliases; // keys used in exercise.menstrualCycle

  const _PhaseMeta({
    required this.key,
    required this.name,
    required this.tag,
    required this.desc,
    required this.icon,
    required this.accent,
    required this.gradient,
    required this.energy,
    required this.styles,
    required this.tips,
    required this.aliases,
  });
}

const List<_PhaseMeta> _phases = [
  _PhaseMeta(
    key: 'menstruation',
    name: 'Menstrual',
    tag: 'Rest & restore',
    desc:
        'Energy is often lower. Gentle, grounding movement can ease cramps and release tension, and resting is just as valid.',
    icon: Icons.nightlight_outlined,
    accent: Color(0xFFC8566B),
    gradient: [Color(0xFFFBE3E6), Color(0xFFFFF3F4)],
    energy: 2,
    styles: ['Restorative', 'Yin', 'Gentle stretching'],
    tips: [
      'Use bolsters or pillows for extra support.',
      'Focus on slow belly breathing and gentle hip opening.',
      'Skip anything that hurts. Some people prefer to avoid deep inversions on heavy days.',
    ],
    aliases: ['menstruation', 'period', 'menstrual'],
  ),
  _PhaseMeta(
    key: 'follicular',
    name: 'Follicular',
    tag: 'Build energy',
    desc:
        'Rising estrogen often brings more energy and focus. It can be a good time to try something new and build strength.',
    icon: Icons.spa_outlined,
    accent: Color(0xFF5E9473),
    gradient: [Color(0xFFE1EFE5), Color(0xFFF3F9F4)],
    energy: 4,
    styles: ['Vinyasa', 'Strength', 'New sequences'],
    tips: [
      'Try dynamic flows like Sun Salutations.',
      'Learn a new pose or sequence.',
      'Build core and upper-body strength gradually.',
    ],
    aliases: ['follicular', 'follicular phase'],
  ),
  _PhaseMeta(
    key: 'ovulation',
    name: 'Ovulation',
    tag: 'Peak energy',
    desc:
        'Many people feel strongest and most energetic around ovulation. If you feel good, this can be a great time for more challenging sessions.',
    icon: Icons.wb_sunny_outlined,
    accent: Color(0xFFC58A2B),
    gradient: [Color(0xFFF8EACB), Color(0xFFFEF7E6)],
    energy: 5,
    styles: ['Power yoga', 'Core', 'Cardio intervals'],
    tips: [
      'Warm up well and raise intensity gradually.',
      'Add standing balances and backbends if they feel good.',
      'Stay hydrated and finish with a proper cool-down.',
    ],
    aliases: ['ovulation', 'ovulation phase'],
  ),
  _PhaseMeta(
    key: 'luteal',
    name: 'Luteal',
    tag: 'Slow & steady',
    desc:
        'Progesterone rises and energy often dips toward your period. Calmer, steadier movement can help with tension, tiredness and PMS discomfort.',
    icon: Icons.eco_outlined,
    accent: Color(0xFF7C6BB0),
    gradient: [Color(0xFFE7E1F4), Color(0xFFF5F2FB)],
    energy: 3,
    styles: ['Pilates', 'Hatha', 'Slow flow'],
    tips: [
      'Ease off intensity if you feel tired.',
      'Favour slow flows and hamstring stretches.',
      'End with a long, restful savasana.',
    ],
    aliases: ['luteal', 'luteal phase'],
  ),
];

String _keyFromTitle(String title) {
  final lower = title.toLowerCase();
  if (lower.contains('menstrual') || lower.contains('period')) {
    return 'menstruation';
  }
  if (lower.contains('follicular')) return 'follicular';
  if (lower.contains('ovulation')) return 'ovulation';
  if (lower.contains('luteal')) return 'luteal';
  return 'menstruation';
}

// ─────────────────────────────────────────────────────────────────────────────
// Session ranking
//   tier 0 = marked "recommended" for this phase
//   tier 1 = suitable for this phase
//   tier 2 = matched by name/intensity heuristics (only when data is sparse)
//   Anything explicitly marked "avoid" for the phase is never shown.
// ─────────────────────────────────────────────────────────────────────────────
class _Ranked {
  final Exercise session;
  final int tier;
  const _Ranked(this.session, this.tier);
}

bool _heuristic(String phaseKey, Exercise s) {
  final n = s.name.toLowerCase();
  final c = s.category.toLowerCase();
  final i = s.intensity.toLowerCase();
  switch (phaseKey) {
    case 'menstruation':
      return n.contains('yin') ||
          n.contains('restorative') ||
          n.contains('stretch') ||
          n.contains('gentle') ||
          n.contains('relax') ||
          i == 'low';
    case 'follicular':
      return n.contains('flow') ||
          n.contains('vinyasa') ||
          c.contains('strength') ||
          i == 'medium';
    case 'ovulation':
      return n.contains('power') ||
          n.contains('core') ||
          n.contains('hiit') ||
          i == 'high' ||
          i == 'medium';
    default:
      return n.contains('pilates') ||
          n.contains('balance') ||
          n.contains('stretch') ||
          n.contains('hatha') ||
          i == 'low' ||
          i == 'medium';
  }
}

List<_Ranked> _resolve(List<Exercise> pool, _PhaseMeta meta) {
  String? statusOf(Exercise s) {
    for (final k in meta.aliases) {
      final v = s.menstrualCycle[k];
      if (v != null) return v.status;
    }
    return null;
  }

  final recommended = <_Ranked>[];
  final suitable = <_Ranked>[];
  final unknown = <Exercise>[];

  for (final s in pool) {
    final st = statusOf(s);
    if (st == 'avoid') continue;
    if (st == 'recommended') {
      recommended.add(_Ranked(s, 0));
    } else if (st != null) {
      suitable.add(_Ranked(s, 1));
    } else {
      unknown.add(s);
    }
  }

  final direct = [...recommended, ...suitable];
  if (direct.length >= 3) return direct;

  final heuristic = unknown
      .where((s) => _heuristic(meta.key, s))
      .map((s) => _Ranked(s, 2))
      .toList();
  final combined = [...direct, ...heuristic];
  if (combined.isNotEmpty) return combined;

  return unknown.take(8).map((s) => _Ranked(s, 2)).toList();
}

enum _Filter { all, recommended, short, beginner }

String _filterLabel(_Filter f) {
  switch (f) {
    case _Filter.all:
      return 'All';
    case _Filter.recommended:
      return 'Recommended';
    case _Filter.short:
      return 'Under 15 min';
    case _Filter.beginner:
      return 'Beginner';
  }
}

int? _durMin(Exercise s) => s.durationOptionsSeconds.isNotEmpty
    ? s.durationOptionsSeconds.first ~/ 60
    : null;

bool _isBeginner(Exercise s) =>
    s.difficulty.isEmpty || s.difficulty.toLowerCase() == 'beginner';

bool _matches(_Ranked r, _Filter f) {
  switch (f) {
    case _Filter.all:
      return true;
    case _Filter.recommended:
      return r.tier == 0;
    case _Filter.short:
      final d = _durMin(r.session);
      return d != null && d <= 15;
    case _Filter.beginner:
      return _isBeginner(r.session);
  }
}

String _resolveImage(Exercise session) {
  if (session.imageUrl.isNotEmpty) return session.imageUrl;
  if (session.thumbnailUrl.isNotEmpty) return session.thumbnailUrl;
  final name = session.name.toLowerCase();
  if (name.contains('relax') ||
      name.contains('sleep') ||
      name.contains('rest')) {
    return 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600&auto=format&fit=crop';
  }
  if (name.contains('flow') ||
      name.contains('morning') ||
      name.contains('yoga')) {
    return 'https://images.unsplash.com/photo-1599901860904-17e6ed7083a0?q=80&w=600&auto=format&fit=crop';
  }
  if (name.contains('strength') ||
      name.contains('core') ||
      name.contains('hiit')) {
    return 'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=600&auto=format&fit=crop';
  }
  return 'https://images.unsplash.com/photo-1506629082955-511b1aa562c8?q=80&w=600&auto=format&fit=crop';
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

Widget _overline(String text) => Text(
  text,
  style: const TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    color: _C.inkMuted,
  ),
);

/// Fade + rise, used for staggered reveals.
Widget _fadeRise({required int index, required Widget child, double dy = 10}) =>
    TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + index * 80),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (_, v, c) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, (1 - v) * dy), child: c),
      ),
    );

// ─────────────────────────────────────────────────────────────────────────────
// Small reusable press-feedback wrapper (scale down on touch)
// ─────────────────────────────────────────────────────────────────────────────
class _Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double scale;

  const _Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.scale = 0.94,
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

// ─────────────────────────────────────────────────────────────────────────────
// SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class YogaPhaseDetailScreen extends StatefulWidget {
  final String phaseTitle;
  final Color
  color; // kept for call-site compatibility; the screen uses the phase palette
  final List<Exercise> allSessions;

  const YogaPhaseDetailScreen({
    Key? key,
    required this.phaseTitle,
    required this.color,
    required this.allSessions,
  }) : super(key: key);

  @override
  State<YogaPhaseDetailScreen> createState() => _YogaPhaseDetailScreenState();
}

class _YogaPhaseDetailScreenState extends State<YogaPhaseDetailScreen>
    with TickerProviderStateMixin {
  static const int _pageSize = 8;
  static const double _expandedHeight = 240;

  final ScrollController _scroll = ScrollController();
  final ValueNotifier<bool> _showTop = ValueNotifier(false);

  late final _PhaseMeta _meta;

  // Hero animations: one-shot entrance + endless gentle ambient motion.
  late final AnimationController _intro;
  late final AnimationController _ambient;
  late final Animation<double> _chipA;
  late final Animation<double> _titleA;
  late final Animation<double> _subA;
  late final Animation<double> _iconA;

  _Filter _filter = _Filter.all;
  int _shown = _pageSize;
  int _total = 0;
  final Set<String> _animated = {};

  @override
  void initState() {
    super.initState();
    final key = _keyFromTitle(widget.phaseTitle);
    _meta = _phases.firstWhere((p) => p.key == key);

    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..forward();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    Animation<double> iv(double a, double b, [Curve c = Curves.easeOutCubic]) =>
        CurvedAnimation(
          parent: _intro,
          curve: Interval(a, b, curve: c),
        );
    _chipA = iv(0.0, 0.45);
    _titleA = iv(0.12, 0.65);
    _subA = iv(0.28, 0.8);
    _iconA = iv(0.15, 1.0, Curves.easeOutBack);

    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _showTop.dispose();
    _intro.dispose();
    _ambient.dispose();
    super.dispose();
  }

  /// Pagination: reveal the next page of sessions as the user nears the end.
  /// (The sessions already live in YogaState, so this keeps the widget tree and
  /// image requests small instead of building every card up front.)
  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.extentAfter < 600 && _shown < _total) _showMore();
    final show = _scroll.offset > 420;
    if (show != _showTop.value) _showTop.value = show;
  }

  void _showMore() => setState(() => _shown += _pageSize);

  void _selectFilter(_Filter f) {
    if (f == _filter) return;
    HapticFeedback.selectionClick();
    setState(() {
      _filter = f;
      _shown = _pageSize;
      _animated.clear();
    });
  }

  void _scrollToTop() {
    HapticFeedback.selectionClick();
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
    );
  }

  // ── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final yoga = context.watch<YogaState>();
    final meta = _meta;
    final pool = yoga.exercises.isNotEmpty
        ? yoga.exercises
        : widget.allSessions;

    final ranked = _resolve(pool, meta);
    final filters = <_Filter>[
      _Filter.all,
      if (ranked.any((r) => r.tier == 0)) _Filter.recommended,
      if (ranked.any((r) => _matches(r, _Filter.short))) _Filter.short,
      if (ranked.any((r) => _matches(r, _Filter.beginner))) _Filter.beginner,
    ];
    final active = filters.contains(_filter) ? _filter : _Filter.all;
    final filtered = ranked.where((r) => _matches(r, active)).toList();
    _total = filtered.length;
    final visible = filtered.take(_shown).toList();

    return Scaffold(
      backgroundColor: _C.bg,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scroll,
            physics: const BouncingScrollPhysics(),
            slivers: [
              _appBar(meta, ranked.length),
              // Sessions come first; phase info lives at the bottom.
              SliverToBoxAdapter(
                child: _listHeader(meta, filtered.length, filters, active),
              ),
              if (filtered.isEmpty)
                SliverToBoxAdapter(child: _emptyState(meta))
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((ctx, i) {
                      final r = visible[i];
                      final key = '${meta.key}_${active.name}_${r.session.id}';
                      return _SessionTile(
                        key: ValueKey(key),
                        session: r.session,
                        recommended: r.tier == 0,
                        accent: meta.accent,
                        delayMs: ((i % _pageSize) * 50).clamp(0, 350).toInt(),
                        animateIn: !_animated.contains(key),
                        onShown: () => _animated.add(key),
                        onTap: () => Navigator.push(
                          context,
                          _fadeRoute(ExerciseDetailScreen(exercise: r.session)),
                        ),
                      );
                    }, childCount: visible.length),
                  ),
                ),
              SliverToBoxAdapter(
                child: _footer(meta, visible.length, filtered.length),
              ),
            ],
          ),
          // Scroll-to-top button
          Positioned(
            right: 20,
            bottom: 24 + MediaQuery.of(context).padding.bottom,
            child: ValueListenableBuilder<bool>(
              valueListenable: _showTop,
              builder: (_, show, child) => IgnorePointer(
                ignoring: !show,
                child: AnimatedSlide(
                  offset: show ? Offset.zero : const Offset(0, 0.6),
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  child: AnimatedScale(
                    scale: show ? 1 : 0.6,
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutBack,
                    child: AnimatedOpacity(
                      opacity: show ? 1 : 0,
                      duration: const Duration(milliseconds: 220),
                      child: child,
                    ),
                  ),
                ),
              ),
              child: _Pressable(
                onTap: _scrollToTop,
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: meta.accent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: meta.accent.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.keyboard_arrow_up_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Collapsing hero header ───────────────────────────────────────────────
  Widget _reveal(Animation<double> a, Widget child, {double dy = 0.5}) {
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

  Widget _appBar(_PhaseMeta meta, int sessionCount) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: _expandedHeight,
      backgroundColor: meta.gradient.first,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leadingWidth: 62,
      leading: Padding(
        padding: const EdgeInsets.fromLTRB(20, 7, 0, 7),
        child: _Pressable(
          onTap: () => Navigator.pop(context),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 17,
              color: _C.ink,
            ),
          ),
        ),
      ),
      flexibleSpace: LayoutBuilder(
        builder: (ctx, c) {
          final top = MediaQuery.of(ctx).padding.top;
          final minH = kToolbarHeight + top;
          final maxH = _expandedHeight + top;
          final t = ((c.maxHeight - minH) / (maxH - minH))
              .clamp(0.0, 1.0)
              .toDouble();
          final smallOpacity = ((0.45 - t) / 0.45).clamp(0.0, 1.0).toDouble();
          final parallax = (1 - t) * 36; // shapes drift slower than the scroll

          return Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: meta.gradient,
                  ),
                ),
              ),
              // Ambient floating shapes + icon (gentle, endless)
              AnimatedBuilder(
                animation: _ambient,
                builder: (_, __) {
                  final v = Curves.easeInOut.transform(_ambient.value);
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned(
                        top: -50 + v * 14 - parallax * 0.4,
                        right: -40 - v * 10,
                        child: _blob(200, Colors.white.withValues(alpha: 0.45)),
                      ),
                      Positioned(
                        bottom: 30 - v * 12 + parallax * 0.3,
                        right: 36 + v * 12,
                        child: _blob(86, meta.accent.withValues(alpha: 0.08)),
                      ),
                      Positioned(
                        left: -30 + v * 8,
                        bottom: -40 - v * 6,
                        child: _blob(120, Colors.white.withValues(alpha: 0.25)),
                      ),
                      Positioned(
                        right: 24,
                        bottom: 54 + v * 8 - parallax * 0.7,
                        child: Opacity(
                          opacity: t,
                          child: ScaleTransition(
                            scale: _iconA,
                            child: Transform.rotate(
                              angle: (v - 0.5) * 0.12,
                              child: Icon(
                                meta.icon,
                                size: 96,
                                color: meta.accent.withValues(alpha: 0.2),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              // expanded content (staggered entrance)
              Positioned(
                left: 20,
                right: 20,
                bottom: 22,
                child: Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, (1 - t) * 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _reveal(
                          _chipA,
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.75),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(meta.icon, size: 13, color: meta.accent),
                                const SizedBox(width: 6),
                                Text(
                                  meta.tag,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: meta.accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _reveal(
                          _titleA,
                          Text(
                            '${meta.name} phase',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.9,
                              height: 1.05,
                              color: _C.ink,
                            ),
                          ),
                          dy: 0.35,
                        ),
                        const SizedBox(height: 8),
                        _reveal(
                          _subA,
                          Row(
                            children: [
                              // growing accent underline
                              AnimatedBuilder(
                                animation: _subA,
                                builder: (_, __) => Container(
                                  width: 22 * _subA.value,
                                  height: 3,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    color: meta.accent,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                              TweenAnimationBuilder<int>(
                                tween: IntTween(begin: 0, end: sessionCount),
                                duration: const Duration(milliseconds: 900),
                                curve: Curves.easeOutCubic,
                                builder: (_, v, __) => Text(
                                  '$v session${sessionCount == 1 ? '' : 's'} picked for you',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: _C.inkMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          dy: 0.4,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // collapsed title
              Positioned(
                top: top,
                left: 70,
                right: 70,
                height: kToolbarHeight,
                child: Opacity(
                  opacity: smallOpacity,
                  child: Transform.translate(
                    offset: Offset(0, (1 - smallOpacity) * 8),
                    child: Center(
                      child: Text(
                        '${meta.name} phase',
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

  Widget _blob(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );

  // ── List header + filters (the only tab bar on the page) ─────────────────
  Widget _listHeader(
    _PhaseMeta meta,
    int count,
    List<_Filter> filters,
    _Filter active,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Expanded(
                  child: Text(
                    'Sessions',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: _C.ink,
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.4),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Text(
                    '$count total',
                    key: ValueKey(count),
                    style: const TextStyle(fontSize: 12.5, color: _C.inkMuted),
                  ),
                ),
              ],
            ),
          ),
          if (filters.length > 1) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                physics: const BouncingScrollPhysics(),
                itemCount: filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final f = filters[i];
                  final sel = f == active;
                  return _fadeRise(
                    index: i,
                    dy: 6,
                    child: _Pressable(
                      scale: 0.95,
                      onTap: () => _selectFilter(f),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.center,
                        padding: EdgeInsets.only(
                          left: sel ? 12 : 16,
                          right: 16,
                        ),
                        decoration: BoxDecoration(
                          color: sel ? _C.ink : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: sel ? _C.ink : _C.line),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedSize(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              child: sel
                                  ? const Padding(
                                      padding: EdgeInsets.only(right: 6),
                                      child: Icon(
                                        Icons.check_rounded,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: sel ? Colors.white : _C.ink,
                              ),
                              child: Text(_filterLabel(f)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _emptyState(_PhaseMeta meta) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, (1 - v) * 16),
          child: child,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: meta.accent.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.spa_outlined, color: meta.accent, size: 28),
            ),
            const SizedBox(height: 14),
            const Text(
              'No sessions here yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _C.ink,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Try another filter.',
              style: TextStyle(fontSize: 13, color: _C.inkMuted),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => _selectFilter(_Filter.all),
              style: OutlinedButton.styleFrom(
                foregroundColor: _C.ink,
                backgroundColor: Colors.white,
                side: const BorderSide(color: _C.line),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Show all',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Footer (pagination + collapsible phase info + disclaimer) ───────────
  Widget _footer(_PhaseMeta meta, int shown, int total) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 32 + bottom),
      child: Column(
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: (total > 0 && shown < total)
                  ? _Pressable(
                      key: const ValueKey('more'),
                      onTap: _showMore,
                      scale: 0.96,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: _C.line),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Show more  ·  $shown of $total',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: _C.ink,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: _C.ink,
                            ),
                          ],
                        ),
                      ),
                    )
                  : (total > _pageSize
                        ? Text(
                            "That's all $total sessions",
                            key: const ValueKey('end'),
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: _C.inkFaint,
                            ),
                          )
                        : const SizedBox.shrink(key: ValueKey('none'))),
            ),
          ),
          const SizedBox(height: 20),
          _AboutPhaseCard(meta: meta),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _C.line),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.favorite_rounded,
                    size: 15,
                    color: meta.accent,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'These suggestions are general and not medical advice. If you have pain, heavy bleeding or a health condition, check with a healthcare professional before changing your routine.',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.5,
                      color: _C.inkMuted,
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
}

// ─────────────────────────────────────────────────────────────────────────────
// Compact, collapsible phase info (replaces the big description card)
// ─────────────────────────────────────────────────────────────────────────────
class _AboutPhaseCard extends StatefulWidget {
  final _PhaseMeta meta;
  const _AboutPhaseCard({required this.meta});

  @override
  State<_AboutPhaseCard> createState() => _AboutPhaseCardState();
}

class _AboutPhaseCardState extends State<_AboutPhaseCard> {
  bool _open = false;

  void _toggle() {
    HapticFeedback.selectionClick();
    setState(() => _open = !_open);
  }

  @override
  Widget build(BuildContext context) {
    final meta = widget.meta;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _open ? meta.accent.withValues(alpha: 0.35) : _C.line,
        ),
        boxShadow: [
          BoxShadow(
            color: meta.accent.withValues(alpha: _open ? 0.12 : 0.05),
            blurRadius: _open ? 22 : 12,
            offset: Offset(0, _open ? 9 : 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _Pressable(
            scale: 0.985,
            onTap: _toggle,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: meta.accent.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(meta.icon, size: 19, color: meta.accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'About the ${meta.name.toLowerCase()} phase',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: _C.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          meta.tag,
                          style: const TextStyle(
                            fontSize: 12,
                            color: _C.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: meta.accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _open
                ? _details(meta)
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _details(_PhaseMeta meta) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 1, color: _C.line),
          const SizedBox(height: 14),
          _fadeRise(
            index: 0,
            child: Text(
              meta.desc,
              style: const TextStyle(
                fontSize: 13,
                height: 1.55,
                color: Color(0xFF3C3744),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _fadeRise(
            index: 1,
            child: Row(
              children: [
                _overline('TYPICAL ENERGY'),
                const Spacer(),
                for (var i = 0; i < 5; i++)
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: 350 + i * 110),
                    curve: Curves.easeOutBack,
                    builder: (_, v, __) => Container(
                      width: 20 * v.clamp(0.0, 1.2),
                      height: 6,
                      margin: const EdgeInsets.only(left: 4),
                      decoration: BoxDecoration(
                        color: i < meta.energy
                            ? meta.accent
                            : meta.accent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _fadeRise(index: 2, child: _overline('GOOD STYLES')),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < meta.styles.length; i++)
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 380 + i * 90),
                  curve: Curves.easeOutBack,
                  builder: (_, v, child) => Opacity(
                    opacity: v.clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: 0.85 + 0.15 * v,
                      child: child,
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: meta.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      meta.styles[i],
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: meta.accent,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _fadeRise(index: 3, child: _overline('EASE INTO IT')),
          const SizedBox(height: 10),
          for (var i = 0; i < meta.tips.length; i++)
            _fadeRise(
              index: 4 + i,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: meta.accent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        meta.tips[i],
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: _C.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Session tile — entrance (fade + rise, staggered per page) and press feedback
// ─────────────────────────────────────────────────────────────────────────────
class _SessionTile extends StatefulWidget {
  final Exercise session;
  final bool recommended;
  final Color accent;
  final int delayMs;
  final bool animateIn;
  final VoidCallback onShown;
  final VoidCallback onTap;

  const _SessionTile({
    Key? key,
    required this.session,
    required this.recommended,
    required this.accent,
    required this.delayMs,
    required this.animateIn,
    required this.onShown,
    required this.onTap,
  }) : super(key: key);

  @override
  State<_SessionTile> createState() => _SessionTileState();
}

class _SessionTileState extends State<_SessionTile>
    with SingleTickerProviderStateMixin {
  static const int _baseMs = 480;
  late final AnimationController _enter;
  late final Animation<double> _t;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    final total = _baseMs + widget.delayMs;
    _enter = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: total),
    );
    _t = CurvedAnimation(
      parent: _enter,
      curve: Interval(widget.delayMs / total, 1.0, curve: Curves.easeOutCubic),
    );
    if (widget.animateIn) {
      _enter.forward();
    } else {
      _enter.value = 1;
    }
    widget.onShown();
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  void _setPressed(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final accent = widget.accent;
    final dur = _durMin(s);
    final difficulty = s.difficulty.isNotEmpty ? s.difficulty : 'Beginner';

    final tile = GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: _pressed ? accent.withValues(alpha: 0.35) : _C.line,
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: _pressed ? 0.06 : 0.12),
                blurRadius: _pressed ? 8 : 20,
                offset: Offset(0, _pressed ? 3 : 8),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  width: 96,
                  height: 96,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(color: accent.withValues(alpha: 0.12)),
                      Center(
                        child: Icon(
                          Icons.self_improvement_rounded,
                          size: 34,
                          color: accent.withValues(alpha: 0.5),
                        ),
                      ),
                      AnimatedScale(
                        scale: _pressed ? 1.08 : 1,
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOutCubic,
                        child: Image.network(
                          _resolveImage(s),
                          fit: BoxFit.cover,
                          cacheWidth: 260,
                          filterQuality: FilterQuality.low,
                          frameBuilder: (_, child, frame, sync) => sync
                              ? child
                              : AnimatedOpacity(
                                  opacity: frame == null ? 0 : 1,
                                  duration: const Duration(milliseconds: 300),
                                  child: child,
                                ),
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.recommended) ...[
                      Row(
                        children: [
                          Icon(Icons.favorite_rounded, size: 10, color: accent),
                          const SizedBox(width: 4),
                          Text(
                            'RECOMMENDED',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: accent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      s.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        height: 1.2,
                        color: _C.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.benefits.isNotEmpty
                          ? s.benefits
                          : 'Suited to this phase of your cycle',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: _C.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (dur != null) ...[
                          const Icon(
                            Icons.timer_outlined,
                            size: 13,
                            color: _C.inkFaint,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$dur min',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: _C.inkMuted,
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            difficulty,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _pressed ? accent : accent.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: AnimatedSlide(
                  offset: _pressed ? const Offset(0.08, 0) : Offset.zero,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    Icons.play_arrow_rounded,
                    size: 22,
                    color: _pressed ? Colors.white : accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _t,
        child: tile,
        builder: (_, child) => Opacity(
          opacity: _t.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 22 * (1 - _t.value)),
            child: child,
          ),
        ),
      ),
    );
  }
}

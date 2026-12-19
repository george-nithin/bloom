import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/bloom_state.dart';
import '../../state/yoga_state.dart';
import '../../models/yoga_models.dart';
import '../../domain/reproductive/reproductive.dart';
import '../../models/exercise_model.dart';
import '../../services/analytics_service.dart';

import 'act_exercise_detail.dart';
import 'act_yoga_phase_detail.dart';
import 'act_pregnancy_yoga_program.dart';
import 'act_weekly_challenge.dart';
import 'act_pose_library.dart';
import 'act_workout_insights.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design tokens
//   Palette : warm neutral canvas, near-black plum ink, ONE brand accent.
//             Phase colours are muted and used only as small signals.
//   Radius  : 14 (inputs/thumbs) · 20 (cards) · 28 (hero)
//   Spacing : 4pt grid — 8 / 12 / 16 / 20 / 32
//   Type    : one family, hierarchy through size + weight, not colour.
// ─────────────────────────────────────────────────────────────────────────────
class _C {
  static const bg = Color(0xFFF7F4F0);
  static const ink = Color(0xFF1F1A24);
  static const inkMuted = Color(0xFF6B6672);
  static const inkFaint = Color(0xFF9A95A0);
  static const line = Color(0xFFEAE5DF);
  static const tint = Color(0xFFEFEAE4);
  static const accent = Color(0xFFC83E6B);
  static const accentTint = Color(0xFFFBEAF0);
}

class _T {
  static const h1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    height: 1.1,
    color: _C.ink,
  );
  static const h2 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: _C.ink,
  );
  static const title = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: _C.ink,
  );
  static const body = TextStyle(fontSize: 13, height: 1.4, color: _C.inkMuted);
  static const caption = TextStyle(fontSize: 12, color: _C.inkMuted);
  static const overline = TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    color: _C.inkMuted,
  );
}

const List<BoxShadow> _softShadow = [
  BoxShadow(color: Color(0x0F1F1A24), blurRadius: 18, offset: Offset(0, 8)),
];

BoxDecoration _cardDeco({double radius = 20, Color color = Colors.white}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: _C.line),
      boxShadow: _softShadow,
    );

// ─────────────────────────────────────────────────────────────────────────────
// YOGA HOME SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class YogaHomeScreen extends StatefulWidget {
  const YogaHomeScreen({Key? key}) : super(key: key);

  @override
  State<YogaHomeScreen> createState() => _YogaHomeScreenState();
}

class _YogaHomeScreenState extends State<YogaHomeScreen> {
  final TextEditingController _search = TextEditingController();
  final PageController _pickCtrl = PageController(viewportFraction: 0.9);
  int _pickPage = 0;
  int _category = 0;

  static const _categories = [
    'All',
    'Yoga',
    'Strength',
    'Cardio',
    'Pilates',
    'Core',
    'Meditate',
  ];

  /// Data keys vary between tables ("period" vs "menstrual"), so every lookup
  /// accepts the known aliases for a phase.
  static const Map<String, List<String>> _phaseAliases = {
    'Menstrual': ['period', 'menstrual', 'menstruation'],
    'Follicular': ['follicular', 'follicular phase'],
    'Ovulation': ['ovulation', 'ovulation phase'],
    'Luteal': ['luteal', 'luteal phase'],
  };

  @override
  void dispose() {
    _search.dispose();
    _pickCtrl.dispose();
    super.dispose();
  }

  // ── Phase helpers ─────────────────────────────────────────────────────────

  String _currentPhaseLabel(BloomState state) {
    if (state.isPregnant) {
      final trimester = state.currentGestationalAge?.trimester;
      return switch (trimester) {
        Trimester.first => 'First Trimester',
        Trimester.second => 'Second Trimester',
        Trimester.third => 'Third Trimester',
        null => 'Pregnancy',
      };
    }
    final ssotPhase = state.currentDayReproductiveState.phase.value;
    return switch (ssotPhase) {
      CyclePhase.menstrual => 'Menstrual',
      CyclePhase.ovulation || CyclePhase.fertileWindow => 'Ovulation',
      CyclePhase.follicular => 'Follicular',
      CyclePhase.luteal || CyclePhase.latePeriod => 'Luteal',
      CyclePhase.postpartum => 'Postpartum',
      CyclePhase.pregnant => 'Pregnancy',
      CyclePhase.unknown || null => 'Follicular',
    };
  }

  Color _phaseColor(String phase) {
    switch (phase) {
      case 'Menstrual':
      case 'Third Trimester':
        return const Color(0xFFC8566B);
      case 'Follicular':
      case 'First Trimester':
        return const Color(0xFF5E9473);
      case 'Ovulation':
      case 'Second Trimester':
        return const Color(0xFFC58A2B);
      case 'Luteal':
        return const Color(0xFF7C6BB0);
      default:
        return _C.accent;
    }
  }

  String? _statusFor(Exercise e, List<String> keys) {
    for (final k in keys) {
      final v = e.menstrualCycle[k];
      if (v != null) return v.status;
    }
    return null;
  }

  // ── Data helpers ──────────────────────────────────────────────────────────

  int _dur(Exercise s) => s.durationOptionsSeconds.isNotEmpty
      ? s.durationOptionsSeconds.first ~/ 60
      : 15;

  String _diff(Exercise s) =>
      s.difficulty.isNotEmpty ? s.difficulty : 'Beginner';

  String _meta(Exercise s) => '${_dur(s)} min  ·  ${_diff(s)}';

  List<Exercise> _filteredSessions(YogaState state) {
    if (_category == 0) return state.exercises;
    final cat = _categories[_category].toLowerCase();
    if (cat == 'strength') {
      return state.exercises
          .where(
            (e) =>
                e.category.toLowerCase().contains('strength') ||
                e.category.toLowerCase().contains('upper body'),
          )
          .toList();
    }
    return state.exercises
        .where((e) => e.category.toLowerCase().contains(cat))
        .toList();
  }

  /// Returns (sessions, matchedToPhase). Pregnant users are only ever shown
  /// sessions explicitly marked as recommended for their trimester.
  (List<Exercise>, bool) _recommended(
    YogaState yoga,
    BloomState bloom,
    String phase,
  ) {
    if (bloom.isPregnant) {
      final key = phase == 'Third Trimester'
          ? 'third_trimester'
          : phase == 'Second Trimester'
          ? 'second_trimester'
          : 'first_trimester';
      final list = yoga.exercises
          .where(
            (e) =>
                e.pregnancy.isNotEmpty &&
                e.pregnancy[key]?.status == 'recommended',
          )
          .take(6)
          .toList();
      return (list, list.isNotEmpty);
    }
    final keys = _phaseAliases[phase] ?? const <String>[];
    final matched = yoga.exercises
        .where((e) => _statusFor(e, keys) == 'recommended')
        .take(6)
        .toList();
    if (matched.isNotEmpty) return (matched, true);
    return (yoga.exercises.take(6).toList(), false);
  }

  List<Exercise> _periodSessions(YogaState state) {
    final keys = _phaseAliases['Menstrual']!;
    final tagged = state.exercises
        .where(
          (e) =>
              e.womenWellnessTags.any(
                (t) =>
                    t.toLowerCase().contains('period') ||
                    t.toLowerCase().contains('cramp') ||
                    t.toLowerCase().contains('menstrual'),
              ) ||
              _statusFor(e, keys) == 'recommended',
        )
        .take(8)
        .toList();
    if (tagged.isNotEmpty) return tagged;
    return state.exercises
        .where(
          (e) =>
              e.difficulty.toLowerCase() == 'beginner' ||
              e.intensity.toLowerCase() == 'low' ||
              e.name.toLowerCase().contains('stretch') ||
              e.name.toLowerCase().contains('relax'),
        )
        .take(6)
        .toList();
  }

  int _phaseCount(YogaState state, String phase) {
    final keys = _phaseAliases[phase] ?? const <String>[];
    return state.exercises.where((s) {
      final status = _statusFor(s, keys);
      if (status != null && status != 'avoid') return true;
      final n = s.name.toLowerCase();
      final i = s.intensity.toLowerCase();
      switch (phase) {
        case 'Menstrual':
          return n.contains('yin') ||
              n.contains('restorative') ||
              n.contains('stretch') ||
              i == 'low';
        case 'Follicular':
          return n.contains('flow') || n.contains('vinyasa') || i == 'medium';
        case 'Ovulation':
          return n.contains('power') || n.contains('core') || i == 'high';
        case 'Luteal':
          return n.contains('pilates') ||
              n.contains('balance') ||
              n.contains('gentle');
      }
      return false;
    }).length;
  }

  List<Exercise> _searchMatches(YogaState state) {
    final q = _search.text.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return state.exercises
        .where(
          (e) =>
              e.name.toLowerCase().contains(q) ||
              e.category.toLowerCase().contains(q) ||
              e.womenWellnessTags.any((t) => t.toLowerCase().contains(q)),
        )
        .toList();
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
      return 'https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?q=80&w=600&auto=format&fit=crop';
    }
    if (name.contains('stretch') || name.contains('flex')) {
      return 'https://images.unsplash.com/photo-1506629082955-511b1aa562c8?q=80&w=600&auto=format&fit=crop';
    }
    if (name.contains('breath') || name.contains('meditat')) {
      return 'https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=600&auto=format&fit=crop';
    }
    return 'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=600&auto=format&fit=crop';
  }

  void _openExercise(Exercise session) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExerciseDetailScreen(exercise: session),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final yoga = context.watch<YogaState>();
    final bloom = context.watch<BloomState>();
    final phase = _currentPhaseLabel(bloom);
    final searching = _search.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: _C.bg,
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: SafeArea(bottom: false, child: _header(bloom, phase)),
          ),
          SliverList(
            delegate: SliverChildListDelegate(
              searching
                  ? _searchResults(yoga)
                  : _homeSections(yoga, bloom, phase),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _homeSections(YogaState yoga, BloomState bloom, String phase) {
    final pregnant = bloom.isPregnant;
    final rec = _recommended(yoga, bloom, phase);
    final picks = rec.$1.take(3).toList();
    final isMenstrual = phase == 'Menstrual';
    final Widget? period = pregnant ? null : _periodSection(yoga);

    // Order follows intent: today → habit → browse → personalise → learn.
    return [
      _hero(picks, phase, rec.$2, pregnant),
      if (pregnant) _pregnancySection(bloom),
      if (!pregnant && isMenstrual && period != null) period,
      _weeklySection(yoga),
      _exploreSection(yoga),
      if (!pregnant) _cycleSection(yoga, phase),
      if (!pregnant && !isMenstrual && period != null) period,
      if (!pregnant && rec.$2)
        _morePhaseSection(rec.$1.skip(3).toList(), phase),
      if (!pregnant) _pregnancySection(bloom),
      _poseLibraryCta(),
      SizedBox(height: 48 + MediaQuery.of(context).padding.bottom),
    ];
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Header + search
  // ─────────────────────────────────────────────────────────────────────────
  Widget _header(BloomState bloom, String phase) {
    final color = _phaseColor(phase);
    final label = bloom.isPregnant ? phase : '$phase phase';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconButton(
                Icons.arrow_back_ios_new_rounded,
                () => Navigator.pop(context),
              ),
              const Spacer(),
              _iconButton(
                Icons.bar_chart_rounded,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WorkoutInsightsScreen(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Yoga & Workouts', style: _T.h1),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _searchBar(),
        ],
      ),
    );
  }

  Widget _iconButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: _C.line),
        ),
        child: Icon(icon, size: 18, color: _C.ink),
      ),
    );
  }

  Widget _searchBar() {
    return TextField(
      controller: _search,
      onChanged: (_) => setState(() {}),
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 14, color: _C.ink),
      decoration: InputDecoration(
        hintText: 'Search workouts, poses or goals',
        hintStyle: const TextStyle(color: _C.inkFaint, fontSize: 14),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: _C.inkFaint,
          size: 22,
        ),
        suffixIcon: _search.text.isNotEmpty
            ? IconButton(
                icon: const Icon(
                  Icons.close_rounded,
                  color: _C.inkFaint,
                  size: 20,
                ),
                onPressed: () => setState(_search.clear),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _C.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _C.ink, width: 1.2),
        ),
      ),
    );
  }

  List<Widget> _searchResults(YogaState yoga) {
    final results = _searchMatches(yoga);
    if (results.isEmpty) {
      return [
        const SizedBox(height: 72),
        const Icon(Icons.search_off_rounded, size: 40, color: _C.inkFaint),
        const SizedBox(height: 12),
        const Center(child: Text('No sessions found', style: _T.h2)),
        const SizedBox(height: 4),
        const Center(
          child: Text('Try a different name or category.', style: _T.caption),
        ),
      ];
    }
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Text(
          '${results.length} result${results.length == 1 ? '' : 's'}',
          style: _T.overline,
        ),
      ),
      for (final s in results)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: _resultRow(s),
        ),
      const SizedBox(height: 40),
    ];
  }

  Widget _resultRow(Exercise s) {
    return GestureDetector(
      onTap: () => _openExercise(s),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: _cardDeco(radius: 18),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: _netImage(_resolveImage(s), height: 64, width: 64),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.name,
                    style: _T.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(_meta(s), style: _T.caption),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: _C.inkFaint),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Hero — personalised pick
  // ─────────────────────────────────────────────────────────────────────────
  Widget _hero(
    List<Exercise> picks,
    String phase,
    bool matched,
    bool pregnant,
  ) {
    if (picks.isEmpty) return const SizedBox.shrink();
    final height = (MediaQuery.of(context).size.height * 0.36)
        .clamp(270.0, 340.0)
        .toDouble();
    final why = !matched
        ? "Today's pick"
        : pregnant
        ? 'Picked for your ${phase.toLowerCase()}'
        : 'Picked for your ${phase.toLowerCase()} phase';

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        children: [
          SizedBox(
            height: height,
            child: PageView.builder(
              controller: _pickCtrl,
              padEnds: false,
              onPageChanged: (i) => setState(() => _pickPage = i),
              itemCount: picks.length,
              itemBuilder: (_, i) => _heroCard(picks[i], why),
            ),
          ),
          if (picks.length > 1) ...[
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                picks.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _pickPage == i ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _pickPage == i ? _C.ink : _C.line,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _heroCard(Exercise s, String why) {
    final dur = _dur(s);
    final kcal = (dur * s.estimatedCaloriesPerMinute).round();

    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: GestureDetector(
        onTap: () => _openExercise(s),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _netImage(_resolveImage(s)),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0xEB1F1A24), Color(0x001F1A24)],
                    stops: [0.0, 0.72],
                  ),
                ),
              ),
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x59000000),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    why.toUpperCase(),
                    style: _T.overline.copyWith(color: Colors.white),
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: 20,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (s.category.isNotEmpty ? s.category : 'Workout')
                          .toUpperCase(),
                      style: _T.overline.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$dur min  ·  ${_diff(s)}  ·  ~$kcal kcal',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.play_arrow_rounded,
                                size: 18,
                                color: _C.ink,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Start',
                                style: TextStyle(
                                  color: _C.ink,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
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
  }

  // ─────────────────────────────────────────────────────────────────────────
  // This week (real progress from history — no placeholder banners)
  // ─────────────────────────────────────────────────────────────────────────
  bool _isDone(YogaWeeklyChallenge day, YogaState state) {
    final id = day.sessionId;
    if (id == null) return false;
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return state.yogaHistory.any(
      (h) => h.sessionId == id && h.completedAt.isAfter(cutoff),
    );
  }

  String _abbr(String s) =>
      s.length >= 3 ? s.substring(0, 3).toUpperCase() : s.toUpperCase();

  void _openChallenges() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => WeeklyChallengeScreen()),
  );

  Widget _weeklySection(YogaState state) {
    final days = state.yogaWeeklyChallenges.take(7).toList();

    if (days.isEmpty) {
      return _section(
        title: 'This week',
        subtitle: 'Build a routine with short daily sessions',
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _ctaCard(
            icon: Icons.flag_outlined,
            title: 'Start a weekly challenge',
            subtitle: 'One short session a day, tracked for you.',
            onTap: _openChallenges,
          ),
        ),
      );
    }

    final done = days.where((d) => _isDone(d, state)).length;
    final xp = days
        .where((d) => _isDone(d, state))
        .fold<num>(0, (sum, d) => sum + d.xp)
        .round();

    return _section(
      title: 'This week',
      subtitle: 'Small sessions, built into your routine',
      actionLabel: 'See all',
      onAction: _openChallenges,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: _cardDeco(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('$done of ${days.length} complete', style: _T.title),
                      const Spacer(),
                      Text('$xp XP earned', style: _T.caption),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: days.isEmpty ? 0 : done / days.length,
                      minHeight: 6,
                      backgroundColor: _C.tint,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        _C.accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _hList(
            height: 112,
            count: days.length,
            builder: (_, i) => _challengeDayCard(days[i], state),
          ),
        ],
      ),
    );
  }

  Widget _challengeDayCard(YogaWeeklyChallenge day, YogaState state) {
    final done = _isDone(day, state);

    return GestureDetector(
      onTap: () {
        Exercise? session;
        final targetId = day.exerciseId ?? day.sessionId;
        if (targetId != null) {
          session = state.exercises.cast<Exercise?>().firstWhere(
            (s) => s?.id == targetId,
            orElse: () => null,
          );
        }
        session ??= state.exercises.isNotEmpty ? state.exercises.first : null;
        if (session != null) _openExercise(session);
      },
      child: Container(
        width: 136,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: done ? _C.accentTint : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: done ? _C.accent.withValues(alpha: 0.25) : _C.line,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  _abbr(day.dayName),
                  style: _T.overline.copyWith(
                    color: done ? _C.accent : _C.inkMuted,
                  ),
                ),
                const Spacer(),
                Icon(
                  done
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 18,
                  color: done ? _C.accent : _C.line,
                ),
              ],
            ),
            Text(
              day.title,
              style: _T.title.copyWith(fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${day.durationMinutes} min  ·  +${day.xp} XP',
              style: _T.caption.copyWith(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Explore (category chips + sessions)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _exploreSection(YogaState state) {
    final sessions = _filteredSessions(state);

    return _section(
      title: 'Explore',
      subtitle: '${sessions.length} session${sessions.length == 1 ? '' : 's'}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const BouncingScrollPhysics(),
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final selected = i == _category;
                return GestureDetector(
                  onTap: () => setState(() => _category = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      color: selected ? _C.ink : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: selected ? _C.ink : _C.line),
                    ),
                    child: Text(
                      _categories[i],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : _C.ink,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          if (sessions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('No sessions in this category yet.', style: _T.body),
            )
          else
            _hList(
              height: 206,
              count: math.min(sessions.length, 10),
              builder: (_, i) => _sessionCard(sessions[i]),
            ),
        ],
      ),
    );
  }

  Widget _sessionCard(Exercise s) {
    return GestureDetector(
      onTap: () => _openExercise(s),
      child: Container(
        width: 168,
        margin: const EdgeInsets.only(right: 12),
        decoration: _cardDeco(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              child: _netImage(
                _resolveImage(s),
                height: 116,
                width: double.infinity,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.name,
                    style: _T.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _meta(s),
                    style: _T.caption.copyWith(fontSize: 11.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Train with your cycle
  // ─────────────────────────────────────────────────────────────────────────
  Widget _cycleSection(YogaState state, String currentPhase) {
    const phases = [
      ('Menstrual', Icons.nightlight_outlined, 'Rest & gentle flow'),
      ('Follicular', Icons.spa_outlined, 'Build energy & flow'),
      ('Ovulation', Icons.wb_sunny_outlined, 'Peak strength & HIIT'),
      ('Luteal', Icons.eco_outlined, 'Calm, stretch & pilates'),
    ];

    return _section(
      title: 'Train with your cycle',
      subtitle: 'Sessions matched to each hormonal phase',
      child: GridView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 132,
        ),
        children: [
          for (final p in phases)
            _phaseTile(
              state: state,
              name: p.$1,
              icon: p.$2,
              focus: p.$3,
              isCurrent: p.$1 == currentPhase,
            ),
        ],
      ),
    );
  }

  Widget _phaseTile({
    required YogaState state,
    required String name,
    required IconData icon,
    required String focus,
    required bool isCurrent,
  }) {
    final color = _phaseColor(name);
    final count = _phaseCount(state, name);

    return GestureDetector(
      onTap: () {
        AnalyticsService.logEvent(
          eventType: 'click_yoga_phase',
          targetName: name,
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => YogaPhaseDetailScreen(
              phaseTitle: '$name Phase',
              color: color.withValues(alpha: 0.15),
              allSessions: state.exercises,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: color.withValues(alpha: isCurrent ? 0.55 : 0.18),
            width: isCurrent ? 1.4 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
                const Spacer(),
                if (isCurrent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'NOW',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            Text(
              name,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _C.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              focus,
              style: _T.caption.copyWith(fontSize: 11.5),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (count > 0) ...[
              const SizedBox(height: 2),
              Text(
                '$count sessions',
                style: _T.caption.copyWith(fontSize: 11, color: _C.inkFaint),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Period comfort / More for your phase
  // ─────────────────────────────────────────────────────────────────────────
  Widget _periodSection(YogaState state) {
    final sessions = _periodSessions(state);
    if (sessions.isEmpty) return const SizedBox.shrink();

    return _section(
      title: 'Period comfort',
      subtitle: 'Gentle sessions for cramps, lower back tension and low energy',
      child: _hList(
        height: 206,
        count: sessions.length,
        builder: (_, i) => _sessionCard(sessions[i]),
      ),
    );
  }

  Widget _morePhaseSection(List<Exercise> sessions, String phase) {
    if (sessions.isEmpty) return const SizedBox.shrink();
    return _section(
      title: 'More for your ${phase.toLowerCase()} phase',
      subtitle: 'Recommended based on where you are in your cycle',
      child: _hList(
        height: 206,
        count: sessions.length,
        builder: (_, i) => _sessionCard(sessions[i]),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Pregnancy
  // ─────────────────────────────────────────────────────────────────────────
  Widget _pregnancySection(BloomState bloom) {
    const trimesters = [
      (
        'First Trimester',
        'Weeks 1–13',
        'Gentle movement to ease nausea and build energy',
        '1',
      ),
      (
        'Second Trimester',
        'Weeks 14–27',
        'Strengthen and prepare as your bump grows',
        '2',
      ),
      (
        'Third Trimester',
        'Weeks 28–40',
        'Safe stretches and birth preparation',
        '3',
      ),
    ];
    final current = bloom.isPregnant ? _currentPhaseLabel(bloom) : '';

    return _section(
      title: 'Pregnancy workouts',
      subtitle: 'Gentle, trimester-specific programs',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final t in trimesters)
              _trimesterRow(
                title: t.$1,
                weeks: t.$2,
                desc: t.$3,
                number: t.$4,
                isCurrent: t.$1 == current,
              ),
            const SizedBox(height: 2),
            const Text(
              'Check with your healthcare provider before starting any exercise during pregnancy.',
              style: TextStyle(fontSize: 11, height: 1.4, color: _C.inkFaint),
            ),
          ],
        ),
      ),
    );
  }

  Widget _trimesterRow({
    required String title,
    required String weeks,
    required String desc,
    required String number,
    required bool isCurrent,
  }) {
    final color = _phaseColor(title);
    return GestureDetector(
      onTap: () {
        AnalyticsService.logEvent(
          eventType: 'click_yoga_pregnancy',
          targetName: title,
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PregnancyYogaProgramScreen(trimester: title),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: _cardDeco(),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                number,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: _T.title.copyWith(fontSize: 14.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isCurrent) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'CURRENT',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(weeks, style: _T.caption),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: _T.body.copyWith(fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: _C.inkFaint),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Pose library CTA
  // ─────────────────────────────────────────────────────────────────────────
  Widget _poseLibraryCta() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
      child: _ctaCard(
        icon: Icons.self_improvement_rounded,
        title: 'Pose library',
        subtitle: 'Step-by-step guidance for every pose.',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PoseLibraryScreen()),
        ),
      ),
    );
  }

  Widget _ctaCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: _cardDeco(),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _C.accentTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: _C.accent, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _C.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: _T.caption),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: _C.inkFaint),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Shared building blocks
  // ─────────────────────────────────────────────────────────────────────────
  Widget _section({
    required String title,
    String? subtitle,
    String? actionLabel,
    VoidCallback? onAction,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: _T.h2),
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
                        Text(subtitle, style: _T.caption),
                      ],
                    ],
                  ),
                ),
                if (actionLabel != null)
                  GestureDetector(
                    onTap: onAction,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 0, 4),
                      child: Text(
                        actionLabel,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _C.accent,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _hList({
    required double height,
    required int count,
    required IndexedWidgetBuilder builder,
  }) {
    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        physics: const BouncingScrollPhysics(),
        itemCount: count,
        itemBuilder: builder,
      ),
    );
  }

  Widget _netImage(String url, {double? height, double? width}) {
    return Image.network(
      url,
      height: height,
      width: width,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : Container(height: height, width: width, color: _C.tint),
      errorBuilder: (_, __, ___) => Container(
        height: height,
        width: width,
        color: _C.tint,
        child: const Center(
          child: Icon(
            Icons.self_improvement_rounded,
            size: 30,
            color: _C.inkFaint,
          ),
        ),
      ),
    );
  }
}

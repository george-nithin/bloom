import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/exercise_model.dart';
import '../../models/yoga_models.dart';
import '../../state/yoga_state.dart';
import 'act_pose_detail_v2.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design tokens (same as act_yoga_home.dart — move to a shared file later)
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

/// Cycle phases used for filtering AND for the little colour dots on cards,
/// so the colour a user taps in the header is the colour they see on a pose.
const List<(String, IconData, Color)> _phaseMeta = [
  ('Period', Icons.nightlight_outlined, Color(0xFFC8566B)),
  ('Follicular', Icons.spa_outlined, Color(0xFF5E9473)),
  ('Ovulation', Icons.wb_sunny_outlined, Color(0xFFC58A2B)),
  ('Luteal', Icons.eco_outlined, Color(0xFF7C6BB0)),
];

/// Tonal palettes for image-less cards (picked deterministically per pose).
const List<(Color, Color)> _tones = [
  (Color(0xFFF1E1E4), Color(0xFFC8566B)),
  (Color(0xFFE1EDE5), Color(0xFF5E9473)),
  (Color(0xFFF4E9D4), Color(0xFFC58A2B)),
  (Color(0xFFE8E4F2), Color(0xFF7C6BB0)),
  (Color(0xFFE0EBEE), Color(0xFF4A8A99)),
];

(Color, Color) _toneFor(String key) =>
    _tones[key.codeUnits.fold<int>(0, (a, b) => a + b) % _tones.length];

/// bestPhase can be a List or a String depending on the schema.
List<String> _phasesOf(YogaPose p) {
  final dynamic bp = p.bestPhase;
  if (bp is Iterable) return bp.map((e) => e.toString()).toList();
  if (bp is String && bp.isNotEmpty) {
    return bp
        .split(RegExp(r'[,/|]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
  return const [];
}

Color _difficultyDot(String d) {
  switch (d) {
    case 'Beginner':
      return const Color(0xFF9ED3B0);
    case 'Intermediate':
      return const Color(0xFFF0CD85);
    case 'Advanced':
      return const Color(0xFFF1A0AC);
    default:
      return Colors.white70;
  }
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
// SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class PoseLibraryScreen extends StatefulWidget {
  const PoseLibraryScreen({Key? key}) : super(key: key);

  @override
  State<PoseLibraryScreen> createState() => _PoseLibraryScreenState();
}

class _PoseLibraryScreenState extends State<PoseLibraryScreen> {
  // ── Pagination config ────────────────────────────────────────────────────
  static const int _pageSize = 20;

  final ScrollController _scroll = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;

  List<YogaPose> _allExercisePoses = [];
  List<YogaPose> _poses = [];
  List<String> _categories = ['All'];
  bool _loading = true; // first page
  bool _loadingMore = false;
  bool _hasMore = true;
  bool _error = false;
  bool _moreError = false;
  bool _showTop = false;
  int _requestId = 0; // discards stale responses
  final Set<String> _animated = {}; // cards that already played their entrance

  String _query = '';
  String _difficulty = 'All';
  String _phase = 'All';
  String _category = 'All';

  static const _gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    crossAxisSpacing: 12,
    mainAxisSpacing: 12,
    mainAxisExtent: 238,
  );

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    Future.microtask(() => _load(reset: true));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final pos = _scroll.position;
    if (pos.extentAfter < 700) _load();
    final show = pos.pixels > 700;
    if (show != _showTop) setState(() => _showTop = show);
  }

  // ── Data (Single Source of Truth: YogaState.exercises / public.exercises) ──
  static List<String> _splitLines(String raw) {
    if (raw.trim().isEmpty) return const [];
    return raw
        .split(RegExp(r'[\n•]+'))
        .map((s) => s.replaceFirst(RegExp(r'^\s*\d+[\.\)]\s*'), '').trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  static bool _isAllowedStatus(WellnessModification? mod) {
    if (mod == null) return false;
    final s = mod.status.toLowerCase().trim();
    if (s.isEmpty) return true;
    return !s.contains('avoid') &&
        !s.contains('contraindic') &&
        !s.contains('not_recommend') &&
        !s.contains('not recommend') &&
        s != 'no' &&
        s != 'false';
  }

  static List<String> _extractBestPhases(Exercise ex) {
    final phases = <String>[];
    for (final entry in ex.menstrualCycle.entries) {
      if (!_isAllowedStatus(entry.value)) continue;
      final k = entry.key.toLowerCase();
      if (k.contains('menstr') || k.contains('period')) {
        if (!phases.contains('Period')) phases.add('Period');
      } else if (k.contains('follic')) {
        if (!phases.contains('Follicular')) phases.add('Follicular');
      } else if (k.contains('ovul')) {
        if (!phases.contains('Ovulation')) phases.add('Ovulation');
      } else if (k.contains('luteal') || k.contains('pms')) {
        if (!phases.contains('Luteal')) phases.add('Luteal');
      }
    }
    // If an exercise has no cycle metadata yet, allow all phases so filters never blank out.
    if (phases.isEmpty && ex.menstrualCycle.isEmpty) {
      return const ['Period', 'Follicular', 'Ovulation', 'Luteal'];
    }
    return phases;
  }

  static bool _matchesDifficulty(String poseDiff, String selectedDiff) {
    final p = poseDiff.toLowerCase().trim();
    final s = selectedDiff.toLowerCase().trim();
    if (s == 'all' || p.contains('all')) return true;
    if (p == s || p.contains(s)) return true;
    if (s == 'beginner' && (p.contains('easy') || p.contains('gentle') || p.contains('low'))) {
      return true;
    }
    if (s == 'intermediate' && (p.contains('moderate') || p.contains('medium'))) {
      return true;
    }
    if (s == 'advanced' && (p.contains('hard') || p.contains('high') || p.contains('intense'))) {
      return true;
    }
    return false;
  }

  static YogaPose _exerciseToPose(Exercise ex) {
    final parts = ex.name.split(' — ');
    final displayName = parts.first.trim();
    final sanskrit = parts.length > 1 ? parts.sublist(1).join(' — ').trim() : '';
    final img = ex.imageUrl.isNotEmpty ? ex.imageUrl : ex.thumbnailUrl;
    final duration = ex.durationOptionsSeconds.isNotEmpty
        ? ex.durationOptionsSeconds.first
        : 60;
    final bestPhase = _extractBestPhases(ex);
    final isPeriodSafe =
        _isAllowedStatus(ex.menstrualCycle['menstrual']) ||
        _isAllowedStatus(ex.menstrualCycle['period']) ||
        bestPhase.contains('Period');
    final isPregnancySafe = ex.pregnancy.values.any(_isAllowedStatus);

    final avoidList = <String>[
      ..._splitLines(ex.contraindications),
      ..._splitLines(ex.precautions),
    ];

    return YogaPose(
      id: ex.id,
      name: displayName,
      sanskrit: sanskrit,
      emoji: '🧘',
      imageUrl: img.isNotEmpty ? img : null,
      difficulty: ex.difficulty.isNotEmpty ? ex.difficulty : 'Beginner',
      durationSeconds: duration,
      category: ex.category.isNotEmpty ? ex.category : 'Yoga',
      bodyFocus: ex.bodyArea.isNotEmpty ? ex.bodyArea : ex.muscleGroups,
      bestPhase: bestPhase,
      benefits: _splitLines(ex.benefits),
      avoidIf: avoidList,
      steps: _splitLines(ex.instructions),
      breathing: 'Inhale deeply to lengthen, exhale gently into the movement.',
      tips: ex.cyclePersonalizationNote.isNotEmpty
          ? ex.cyclePersonalizationNote
          : ex.precautions,
      modification: ex.pregnancySafetyNote.isNotEmpty
          ? ex.pregnancySafetyNote
          : ex.postpartumSafetyNote,
      isPregnancySafe: isPregnancySafe,
      isPeriodSafe: isPeriodSafe,
    );
  }

  Future<void> _ensureExercisesLoaded() async {
    final yogaState = context.read<YogaState>();
    if (yogaState.exercises.isEmpty) {
      await yogaState.init(null);
    }
    if (!mounted) return;
    final list = yogaState.exercises.map(_exerciseToPose).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final cats = list
        .map((p) => p.category)
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    _allExercisePoses = list;
    _categories = ['All', ...cats];
  }

  List<YogaPose> _filteredPoses() {
    final term = _query.trim().toLowerCase();
    return _allExercisePoses.where((p) {
      if (_difficulty != 'All' &&
          !_matchesDifficulty(p.difficulty, _difficulty)) {
        return false;
      }
      if (_category != 'All' &&
          p.category.toLowerCase() != _category.toLowerCase()) {
        return false;
      }
      if (_phase != 'All' &&
          !p.bestPhase.any((ph) => ph.toLowerCase() == _phase.toLowerCase())) {
        return false;
      }
      if (term.isNotEmpty) {
        final hay =
            '${p.name} ${p.sanskrit} ${p.category} ${p.bodyFocus.join(' ')}'
                .toLowerCase();
        if (!hay.contains(term)) return false;
      }
      return true;
    }).toList();
  }

  Future<void> _load({bool reset = false}) async {
    if (reset) {
      _requestId++;
      setState(() {
        _poses = [];
        _animated.clear();
        _loading = true;
        _loadingMore = false;
        _error = false;
        _moreError = false;
        _hasMore = true;
      });
    } else {
      if (_loading || _loadingMore || !_hasMore || _moreError) return;
      setState(() => _loadingMore = true);
    }

    final id = _requestId;
    final from = reset ? 0 : _poses.length;

    try {
      final yogaState = context.read<YogaState>();
      if (_allExercisePoses.isEmpty ||
          yogaState.exercises.length != _allExercisePoses.length) {
        await _ensureExercisesLoaded();
      }
      if (!mounted || id != _requestId) return;
      final filtered = _filteredPoses();
      final end = math.min(from + _pageSize, filtered.length);
      final batch = from < filtered.length
          ? filtered.sublist(from, end)
          : <YogaPose>[];
      setState(() {
        _poses = reset ? batch : [..._poses, ...batch];
        _hasMore = end < filtered.length;
        _loading = false;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted || id != _requestId) return;
      setState(() {
        if (_poses.isEmpty) {
          _error = true;
        } else {
          _moreError = true;
        }
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  void _reloadFromTop() {
    _load(reset: true);
    if (_scroll.hasClients && _scroll.offset > 0) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _onSearchChanged(String v) {
    setState(() => _query = v);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _reloadFromTop);
  }

  void _setCategory(String c) {
    if (_category == c) return;
    setState(() => _category = c);
    _reloadFromTop();
  }

  void _togglePhase(String p) {
    setState(() => _phase = _phase == p ? 'All' : p);
    _reloadFromTop();
  }

  int get _activeFilterCount =>
      (_difficulty != 'All' ? 1 : 0) + (_phase != 'All' ? 1 : 0);

  bool get _hasAnyFilter =>
      _activeFilterCount > 0 || _category != 'All' || _query.trim().isNotEmpty;

  void _clearAll() {
    _searchCtrl.clear();
    setState(() {
      _query = '';
      _difficulty = 'All';
      _phase = 'All';
      _category = 'All';
    });
    _reloadFromTop();
  }

  // ── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: _C.bg,
      floatingActionButton: AnimatedSlide(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        offset: _showTop ? Offset.zero : const Offset(0, 2),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: _showTop ? 1 : 0,
          child: FloatingActionButton.small(
            heroTag: 'pose_top',
            backgroundColor: _C.ink,
            foregroundColor: Colors.white,
            elevation: 2,
            shape: const CircleBorder(),
            onPressed: () => _scroll.animateTo(
              0,
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
            ),
            child: const Icon(Icons.keyboard_arrow_up_rounded),
          ),
        ),
      ),
      body: Stack(
        children: [
          // soft blush wash behind the top of the page
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 380,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFF6E3E8), _C.bg],
                ),
              ),
            ),
          ),
          RefreshIndicator(
            color: _C.accent,
            edgeOffset: inset + 110,
            onRefresh: () => _load(reset: true),
            child: CustomScrollView(
              controller: _scroll,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _PinnedBarDelegate(
                    height: inset + 118,
                    child: _topBar(inset),
                  ),
                ),
                SliverToBoxAdapter(child: _intro()),
                SliverToBoxAdapter(child: _countRow()),
                ..._bodySlivers(bottomInset),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Pinned search bar ────────────────────────────────────────────────────
  Widget _topBar(double inset) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, inset + 8, 20, 0),
      child: Column(
        children: [
          Row(
            children: [
              _roundButton(
                Icons.arrow_back_ios_new_rounded,
                () => Navigator.pop(context),
              ),
              const SizedBox(width: 10),
              Expanded(child: _searchField()),
              const SizedBox(width: 10),
              _filterButton(),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => _chip(
                _categories[i],
                selected: _category == _categories[i],
                onTap: () => _setCategory(_categories[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.line),
        ),
        child: Icon(icon, size: 18, color: _C.ink),
      ),
    );
  }

  Widget _searchField() {
    return SizedBox(
      height: 50,
      child: TextField(
        controller: _searchCtrl,
        onChanged: _onSearchChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 14, color: _C.ink),
        decoration: InputDecoration(
          hintText: 'Search poses',
          hintStyle: const TextStyle(color: _C.inkFaint, fontSize: 14),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: _C.inkFaint,
            size: 22,
          ),
          suffixIcon: _query.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: _C.inkFaint,
                    size: 20,
                  ),
                  onPressed: () {
                    _searchCtrl.clear();
                    _onSearchChanged('');
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _C.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _C.ink, width: 1.2),
          ),
        ),
      ),
    );
  }

  Widget _filterButton() {
    final active = _activeFilterCount > 0;
    return GestureDetector(
      onTap: _showFilters,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: active ? _C.ink : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: active ? _C.ink : _C.line),
            ),
            child: Icon(
              Icons.tune_rounded,
              size: 22,
              color: active ? Colors.white : _C.ink,
            ),
          ),
          if (active)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                width: 18,
                height: 18,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: _C.accent,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$_activeFilterCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _chip(
    String label, {
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? _C.ink : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? _C.ink : _C.line),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : _C.ink,
          ),
        ),
      ),
    );
  }

  // ── Intro: title + "match your cycle" ────────────────────────────────────
  Widget _intro() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pose library',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              height: 1.05,
              color: _C.ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Step-by-step guidance for every pose,\nmatched to how your body feels.',
            style: TextStyle(fontSize: 13.5, height: 1.4, color: _C.inkMuted),
          ),
          const SizedBox(height: 22),
          const Text(
            'MATCH YOUR CYCLE',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: _C.inkMuted,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 20),
              physics: const BouncingScrollPhysics(),
              itemCount: _phaseMeta.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) => _phaseTile(_phaseMeta[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _phaseTile((String, IconData, Color) meta) {
    final selected = _phase == meta.$1;
    final color = meta.$3;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        _togglePhase(meta.$1);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : color.withValues(alpha: 0.25),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.22)
                    : color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                meta.$2,
                size: 18,
                color: selected ? Colors.white : color,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              meta.$1,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : _C.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _countRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Row(
        children: [
          Text(
            _loading || _error
                ? ' '
                : '${_poses.length}${_hasMore ? '+' : ''} pose${_poses.length == 1 && !_hasMore ? '' : 's'}',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: _C.inkMuted,
            ),
          ),
          const Spacer(),
          if (_hasAnyFilter && !_loading)
            GestureDetector(
              onTap: _clearAll,
              behavior: HitTestBehavior.opaque,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                child: Text(
                  'Clear all',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _C.accent,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Body: skeletons / states / paginated grid ────────────────────────────
  List<Widget> _bodySlivers(double bottomInset) {
    if (_loading) {
      return [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverGrid(
            gridDelegate: _gridDelegate,
            delegate: SliverChildBuilderDelegate(
              (_, __) => const _SkeletonCard(),
              childCount: 6,
            ),
          ),
        ),
      ];
    }
    if (_error) {
      return [
        SliverToBoxAdapter(
          child: _stateMessage(
            icon: Icons.cloud_off_rounded,
            title: "Couldn't load poses",
            subtitle: 'Check your connection and try again.',
            actionLabel: 'Try again',
            onAction: () => _load(reset: true),
          ),
        ),
      ];
    }
    if (_poses.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: _stateMessage(
            icon: Icons.search_off_rounded,
            title: 'No poses match',
            subtitle: 'Try a different name or loosen your filters.',
            actionLabel: _hasAnyFilter ? 'Clear filters' : null,
            onAction: _clearAll,
          ),
        ),
      ];
    }

    final extra = _loadingMore ? 2 : 0; // skeletons while the next page loads
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverGrid(
          gridDelegate: _gridDelegate,
          delegate: SliverChildBuilderDelegate((_, i) {
            if (i >= _poses.length) return const _SkeletonCard();
            final pose = _poses[i];
            final key = '${pose.name}_$i';
            final animateIn = !_animated.contains(key);
            return _PoseCard(
              key: ValueKey(key),
              pose: pose,
              // stagger within the page that just arrived
              delayMs: math.min((i % _pageSize) * 45, 360),
              animateIn: animateIn,
              onShown: () => _animated.add(key),
              onTap: () => Navigator.push(
                context,
                _fadeRoute(PoseDetailV2Screen(pose: pose)),
              ),
            );
          }, childCount: _poses.length + extra),
        ),
      ),
      SliverToBoxAdapter(child: _footer(bottomInset)),
    ];
  }

  Widget _footer(double bottomInset) {
    Widget child;
    if (_moreError) {
      child = Column(
        children: [
          const Text(
            "Couldn't load more poses",
            style: TextStyle(fontSize: 13, color: _C.inkMuted),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              setState(() => _moreError = false);
              _load();
            },
            child: const Text(
              'Retry',
              style: TextStyle(color: _C.accent, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      );
    } else if (!_hasMore) {
      child = Column(
        children: [
          Container(
            width: 36,
            height: 3,
            decoration: BoxDecoration(
              color: _C.line,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "You've seen all ${_poses.length} pose${_poses.length == 1 ? '' : 's'}",
            style: const TextStyle(fontSize: 12.5, color: _C.inkFaint),
          ),
        ],
      );
    } else {
      child = const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 28, 20, 40 + bottomInset),
      child: Center(child: child),
    );
  }

  Widget _stateMessage({
    required IconData icon,
    required String title,
    required String subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 0),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(
              color: _C.accentTint,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: _C.accent, size: 30),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _C.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: _C.inkMuted,
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: onAction,
              style: OutlinedButton.styleFrom(
                foregroundColor: _C.ink,
                side: const BorderSide(color: _C.line),
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                actionLabel,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Filter sheet (difficulty + phase). Applies once, not on every tap. ───
  void _showFilters() {
    String tmpDiff = _difficulty;
    String tmpPhase = _phase;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            return Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              decoration: const BoxDecoration(
                color: _C.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: _C.line,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Filters',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: _C.ink,
                      ),
                    ),
                    const SizedBox(height: 22),
                    _sheetLabel('DIFFICULTY'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final d in const [
                          'All',
                          'Beginner',
                          'Intermediate',
                          'Advanced',
                        ])
                          SizedBox(
                            height: 38,
                            child: _chip(
                              d,
                              selected: tmpDiff == d,
                              onTap: () => setSheet(() => tmpDiff = d),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    _sheetLabel('BEST FOR CYCLE PHASE'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        SizedBox(
                          height: 38,
                          child: _chip(
                            'Any phase',
                            selected: tmpPhase == 'All',
                            onTap: () => setSheet(() => tmpPhase = 'All'),
                          ),
                        ),
                        for (final p in _phaseMeta)
                          SizedBox(
                            height: 38,
                            child: _chip(
                              p.$1,
                              selected: tmpPhase == p.$1,
                              onTap: () => setSheet(() => tmpPhase = p.$1),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () => setSheet(() {
                            tmpDiff = 'All';
                            tmpPhase = 'All';
                          }),
                          child: const Text(
                            'Reset',
                            style: TextStyle(
                              color: _C.inkMuted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              final changed =
                                  tmpDiff != _difficulty || tmpPhase != _phase;
                              setState(() {
                                _difficulty = tmpDiff;
                                _phase = tmpPhase;
                              });
                              if (changed) _reloadFromTop();
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: _C.ink,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Show results',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _sheetLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 10.5,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.8,
      color: _C.inkMuted,
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Pinned header delegate
// ─────────────────────────────────────────────────────────────────────────────
class _PinnedBarDelegate extends SliverPersistentHeaderDelegate {
  final double height;
  final Widget child;
  _PinnedBarDelegate({required this.height, required this.child});

  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: overlapsContent ? _C.bg : Colors.transparent,
        border: Border(
          bottom: BorderSide(
            color: overlapsContent ? _C.line : Colors.transparent,
          ),
        ),
      ),
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedBarDelegate old) => true;
}

// ─────────────────────────────────────────────────────────────────────────────
// The animated pose card
//   • staggered entrance (fade + rise + scale), played once per card
//   • press: card springs down, photo zooms, arrow nudges, shadow tightens
//   • haptic tick on tap
//   • image fades in over a tonal placeholder, decoded at a small size
// ─────────────────────────────────────────────────────────────────────────────
class _PoseCard extends StatefulWidget {
  final YogaPose pose;
  final int delayMs;
  final bool animateIn;
  final VoidCallback onShown;
  final VoidCallback onTap;

  const _PoseCard({
    Key? key,
    required this.pose,
    required this.delayMs,
    required this.animateIn,
    required this.onShown,
    required this.onTap,
  }) : super(key: key);

  @override
  State<_PoseCard> createState() => _PoseCardState();
}

class _PoseCardState extends State<_PoseCard>
    with SingleTickerProviderStateMixin {
  static const int _baseMs = 520;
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
    final pose = widget.pose;
    final tone = _toneFor(pose.category.isNotEmpty ? pose.category : pose.name);
    final hasImage = pose.imageUrl != null && pose.imageUrl!.isNotEmpty;
    final phases = _phasesOf(pose);

    final card = GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? 0.965 : 1,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: tone.$2.withValues(alpha: _pressed ? 0.10 : 0.22),
                blurRadius: _pressed ? 8 : 22,
                offset: Offset(0, _pressed ? 3 : 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // tonal base (also the placeholder while the photo loads)
                Container(color: tone.$1),
                if (!hasImage)
                  Center(
                    child: Icon(
                      Icons.self_improvement_rounded,
                      size: 72,
                      color: tone.$2.withValues(alpha: 0.35),
                    ),
                  ),
                if (hasImage)
                  AnimatedScale(
                    scale: _pressed ? 1.08 : 1.0,
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    child: Image.network(
                      pose.imageUrl!,
                      fit: BoxFit.cover,
                      cacheWidth: 420,
                      filterQuality: FilterQuality.low,
                      frameBuilder: (_, child, frame, sync) => sync
                          ? child
                          : AnimatedOpacity(
                              opacity: frame == null ? 0 : 1,
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOut,
                              child: child,
                            ),
                      errorBuilder: (_, __, ___) => Center(
                        child: Icon(
                          Icons.self_improvement_rounded,
                          size: 72,
                          color: tone.$2.withValues(alpha: 0.35),
                        ),
                      ),
                    ),
                  ),
                // legibility scrim
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Color(0xE61F1A24), Color(0x001F1A24)],
                      stops: [0.0, 0.62],
                    ),
                  ),
                ),
                // difficulty pill
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x731F1A24),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _difficultyDot(pose.difficulty),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          pose.difficulty,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // open arrow
                Positioned(
                  top: 10,
                  right: 10,
                  child: AnimatedSlide(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    offset: _pressed ? const Offset(0.12, -0.12) : Offset.zero,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.north_east_rounded,
                        size: 16,
                        color: _C.ink,
                      ),
                    ),
                  ),
                ),
                // text block
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 14,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (pose.category.isNotEmpty)
                        Text(
                          pose.category.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        pose.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          height: 1.15,
                        ),
                      ),
                      if (pose.sanskrit.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          pose.sanskrit,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            size: 13,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${pose.durationSeconds}s',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11.5,
                            ),
                          ),
                          const Spacer(),
                          _phaseDots(phases),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _t,
        child: card,
        builder: (_, child) => Opacity(
          opacity: _t.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 26 * (1 - _t.value)),
            child: Transform.scale(scale: 0.94 + 0.06 * _t.value, child: child),
          ),
        ),
      ),
    );
  }

  /// Small coloured dots = the cycle phases this pose suits (same colours as
  /// the "Match your cycle" tiles at the top of the page).
  Widget _phaseDots(List<String> phases) {
    final matches = <Color>[];
    for (final m in _phaseMeta) {
      final name = m.$1.toLowerCase();
      final hit = phases.any((p) {
        final l = p.toLowerCase();
        return l.contains(name) ||
            (name == 'period' && l.contains('menstrual'));
      });
      if (hit) matches.add(m.$3);
    }
    if (matches.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final c in matches)
          Container(
            width: 9,
            height: 9,
            margin: const EdgeInsets.only(left: 4),
            decoration: BoxDecoration(
              color: c,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.2),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Skeleton card (pulsing placeholder used for first load + next page)
// ─────────────────────────────────────────────────────────────────────────────
class _SkeletonCard extends StatefulWidget {
  const _SkeletonCard();

  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Container(
        decoration: BoxDecoration(
          color: Color.lerp(
            _C.tint,
            const Color(0xFFE6DFD7),
            Curves.easeInOut.transform(_c.value),
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bar(44, 8),
                const SizedBox(height: 8),
                _bar(110, 14),
                const SizedBox(height: 6),
                _bar(70, 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bar(double w, double h) => Container(
    width: w,
    height: h,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(6),
    ),
  );
}

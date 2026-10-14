import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../state/bloom_state.dart';
import '../../state/yoga_state.dart';
import '../../models/yoga_models.dart';
import '../../models/exercise_model.dart';
import '../../utils/fertility_utils.dart';
import '../../services/analytics_service.dart';

import 'act_exercise_detail.dart';
import 'act_yoga_phase_detail.dart';
import 'act_pregnancy_yoga_program.dart';
import 'act_weekly_challenge.dart';
import 'act_pose_library.dart';
import 'act_workout_insights.dart';
import '../widgets/streak_overview_card.dart';

// ─────────────────────────────────────────────────────────────────────────────
// YOGA HOME SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class YogaHomeScreen extends StatefulWidget {
  const YogaHomeScreen({Key? key}) : super(key: key);

  @override
  State<YogaHomeScreen> createState() => _YogaHomeScreenState();
}

class _YogaHomeScreenState extends State<YogaHomeScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  int _currentPickPage = 0;
  final PageController _pickPageController = PageController();
  late TabController _categoryTabCtrl;


  static const _categories = [
    ('All', Icons.apps_rounded, Color(0xFF9D88E3)),
    ('Yoga', Icons.self_improvement, Color(0xFFFF8EC7)),
    ('Strength', Icons.fitness_center, Color(0xFFFF4D79)),
    ('Cardio', Icons.directions_run, Color(0xFFFF7043)),
    ('Pilates', Icons.sports_gymnastics, Color(0xFF26C6DA)),
    ('Core', Icons.accessibility_new, Color(0xFF66BB6A)),
    ('Meditate', Icons.spa, Color(0xFFA29BFE)),
  ];

  int _selectedCategoryIndex = 0;

  @override
  void initState() {
    super.initState();
    _categoryTabCtrl = TabController(length: _categories.length, vsync: this);
    _fetchV2Data();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _pickPageController.dispose();
    _categoryTabCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchV2Data() async {
    // V2 Supabase tables (yoga_featured_collections, yoga_goals, etc.)
    // are fetched silently; failures are ignored since they may not be provisioned yet.
    try {
      await _detectSymptomsFromPeriodLogs(Supabase.instance.client);
    } catch (_) {}
  }

  Future<List<YogaSymptom>> _detectSymptomsFromPeriodLogs(
      SupabaseClient supabase) async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) return [];
      final logsRes = await supabase
          .from('period_logs')
          .select('symptoms')
          .eq('user_id', userId)
          .gte(
              'logged_date',
              DateTime.now()
                  .subtract(const Duration(days: 3))
                  .toIso8601String()
                  .split('T')[0])
          .limit(5);
      final Set<String> trackedSymptoms = {};
      for (final log in logsRes as List) {
        final symptoms = log['symptoms'];
        if (symptoms is List) {
          trackedSymptoms.addAll(symptoms.map((s) => s.toString().toLowerCase()));
        } else if (symptoms is String && symptoms.isNotEmpty) {
          trackedSymptoms.add(symptoms.toLowerCase());
        }
      }
      if (trackedSymptoms.isEmpty) return [];
      final symptomsRes = await supabase.from('yoga_symptoms').select('*');
      final allSymptoms =
          (symptomsRes as List).map((j) => YogaSymptom.fromJson(j)).toList();
      return allSymptoms.where((s) {
        return trackedSymptoms.any((t) =>
            s.name.toLowerCase().contains(t) || t.contains(s.name.toLowerCase()));
      }).take(3).toList();
    } catch (_) {
      return [];
    }
  }

  // ── Phase helpers ─────────────────────────────────────────────────────────

  String _currentPhaseLabel(BloomState state) {
    if (state.isPregnant) {
      final start = state.pregnancyStartDate;
      if (start != null) {
        final weeks = DateTime.now().difference(start).inDays ~/ 7;
        if (weeks < 13) return 'First Trimester';
        if (weeks < 27) return 'Second Trimester';
        return 'Third Trimester';
      }
      return 'Pregnancy';
    }
    final ci = FertilityUtils.predictForDate(date: DateTime.now(), state: state);
    if (ci.status == FertilityStatus.loggedPeriod ||
        ci.status == FertilityStatus.predictedPeriod) return 'Menstrual';
    if (ci.status == FertilityStatus.high || ci.status == FertilityStatus.ovulation) {
      return 'Ovulation';
    }
    return ci.daysSinceLastPeriod < 14 ? 'Follicular' : 'Luteal';
  }

  Color _phaseColor(String phase) {
    switch (phase) {
      case 'Menstrual':       return const Color(0xFFFF6B8A);
      case 'Follicular':      return const Color(0xFF66BB6A);
      case 'Ovulation':       return const Color(0xFFFFCA57);
      case 'Luteal':          return const Color(0xFFA29BFE);
      case 'First Trimester': return const Color(0xFF81C784);
      case 'Second Trimester': return const Color(0xFFFFB74D);
      case 'Third Trimester': return const Color(0xFFE57373);
      default:               return const Color(0xFF9D88E3);
    }
  }

  List<Exercise> _filteredSessions(YogaState state) {
    if (_selectedCategoryIndex == 0) return state.exercises;
    final catName = _categories[_selectedCategoryIndex].$1;
    if (catName == 'Strength') {
      // Strength tab pulls both "Strength" and "Upper Body" categories
      return state.exercises
          .where((e) =>
              e.category.toLowerCase().contains('strength') ||
              e.category.toLowerCase().contains('upper body'))
          .toList();
    }
    return state.exercises
        .where((e) => e.category.toLowerCase().contains(catName.toLowerCase()))
        .toList();
  }

  List<Exercise> _recommendedSessions(YogaState yogaState, BloomState bloomState) {
    final phase = _currentPhaseLabel(bloomState);
    if (bloomState.isPregnant) {
      return yogaState.exercises
          .where((e) =>
              e.pregnancy.isNotEmpty &&
              (e.pregnancy['first_trimester']?.status == 'recommended' ||
               e.pregnancy['second_trimester']?.status == 'recommended'))
          .take(6)
          .toList();
    }
    final phaseKey = phase.toLowerCase();
    final withPhase = yogaState.exercises
        .where((e) =>
            e.menstrualCycle.containsKey(phaseKey) &&
            e.menstrualCycle[phaseKey]?.status == 'recommended')
        .take(6)
        .toList();
    if (withPhase.isNotEmpty) return withPhase;
    return yogaState.exercises.take(6).toList();
  }

  List<Exercise> _periodPainSessions(YogaState state) {
    return state.exercises
        .where((e) =>
            e.womenWellnessTags.any((t) =>
                t.toLowerCase().contains('period') ||
                t.toLowerCase().contains('cramp') ||
                t.toLowerCase().contains('menstrual')) ||
            (e.menstrualCycle.containsKey('period') &&
                e.menstrualCycle['period']?.status == 'recommended'))
        .take(8)
        .toList();
  }

  String _resolveImage(Exercise session) {
    if (session.imageUrl.isNotEmpty) return session.imageUrl;
    if (session.thumbnailUrl.isNotEmpty) return session.thumbnailUrl;
    final name = session.name.toLowerCase();
    if (name.contains('relax') || name.contains('sleep') || name.contains('rest')) {
      return 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600&auto=format&fit=crop';
    }
    if (name.contains('flow') || name.contains('morning') || name.contains('yoga')) {
      return 'https://images.unsplash.com/photo-1599901860904-17e6ed7083a0?q=80&w=600&auto=format&fit=crop';
    }
    if (name.contains('strength') || name.contains('core') || name.contains('hiit')) {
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
      MaterialPageRoute(builder: (_) => ExerciseDetailScreen(exercise: session)),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final yogaState = context.watch<YogaState>();
    final bloomState = context.watch<BloomState>();
    final phase = _currentPhaseLabel(bloomState);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── SliverAppBar ─────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            shadowColor: Colors.transparent,
            surfaceTintColor: Colors.white,
            automaticallyImplyLeading: false,
            title: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back, color: Colors.black87, size: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Yoga & Workout',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B))),
                    Text(
                      bloomState.isPregnant
                          ? '🤰 Pregnancy Mode'
                          : '${_phaseColorEmoji(phase)} $phase Phase',
                      style: TextStyle(
                          fontSize: 11,
                          color: _phaseColor(phase),
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WorkoutInsightsScreen()),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.bar_chart_rounded,
                        color: Color(0xFF9D88E3), size: 22),
                  ),
                ),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(52),
              child: _buildSearchBar(),
            ),
          ),

          SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: 8),

              // 1. Hero Carousel — Today's Pick
              _buildTodaysPickCarousel(yogaState, bloomState, phase),

              // 2. Quick category filter bar
              _buildCategoryFilterBar(),

              // 4. Explore Sessions (filtered by category)
              _buildExploreSection(yogaState),

              // 5. Menstrual Cycle Phases
              if (!bloomState.isPregnant) _buildCyclePhasesSection(yogaState),

              // 6. Pregnancy Trimesters
              _buildPregnancySection(),

              // 7. Weekly Challenges
              _buildWeeklyChallengesSection(yogaState),

              // 8. Recommended For You
              _buildRecommendedSection(yogaState, bloomState, phase),

              // 9. Period Pain Relief
              if (!bloomState.isPregnant) _buildPeriodPainSection(yogaState),

              // 10. Pose Library CTA
              _buildPoseLibraryCTA(),

              const SizedBox(height: 32),
            ]),
          ),
        ],
      ),
    );
  }

  String _phaseColorEmoji(String phase) {
    switch (phase) {
      case 'Menstrual': return '🩸';
      case 'Follicular': return '🌱';
      case 'Ovulation': return '✨';
      case 'Luteal': return '🍂';
      default: return '🌙';
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 0. Search Bar
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: TextField(
        controller: _searchController,
        onChanged: (q) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Search exercises, poses, workouts...',
          hintStyle: const TextStyle(color: Color(0xFFB0BAC7), fontSize: 13),
          prefixIcon: const Icon(Icons.search, color: Color(0xFFB0BAC7), size: 20),
          suffixIcon: _searchController.text.isNotEmpty
              ? GestureDetector(
                  onTap: () => setState(() => _searchController.clear()),
                  child: const Icon(Icons.close, color: Color(0xFFB0BAC7), size: 18))
              : null,
          filled: true,
          fillColor: const Color(0xFFF4F5F9),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 1. Today's Pick Hero Carousel
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildTodaysPickCarousel(
      YogaState state, BloomState bloom, String phase) {
    final sessions = state.exercises.take(4).toList();
    if (sessions.isEmpty) return const SizedBox.shrink();
    final cardHeight = (MediaQuery.of(context).size.height * 0.38).clamp(240.0, 360.0);

    return Column(
      children: [
        SizedBox(
          height: cardHeight,
          child: PageView.builder(
            controller: _pickPageController,
            onPageChanged: (i) => setState(() => _currentPickPage = i),
            itemCount: sessions.length,
            itemBuilder: (ctx, i) => _buildHeroCard(sessions[i], cardHeight, bloom, phase),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(sessions.length, (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: _currentPickPage == i ? 24 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: _currentPickPage == i
                  ? const Color(0xFFFF4D79)
                  : Colors.grey.withOpacity(0.3),
              borderRadius: BorderRadius.circular(4),
            ),
          )),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildHeroCard(
      Exercise session, double height, BloomState bloom, String phase) {
    final img = _resolveImage(session);
    final durationMin = session.durationOptionsSeconds.isNotEmpty
        ? session.durationOptionsSeconds.first ~/ 60
        : 15;
    final phaseColor = _phaseColor(phase);

    return GestureDetector(
      onTap: () => _openExercise(session),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 0),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
              child: Image.network(
                img,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [phaseColor.withOpacity(0.3), phaseColor.withOpacity(0.1)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
            ),
            // Gradient overlay
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black87, Colors.transparent],
                    stops: [0.0, 0.6],
                  ),
                ),
              ),
            ),
            // Content
            Positioned(
              left: 20,
              right: 20,
              top: 16,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white38),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, size: 12, color: Colors.white),
                        const SizedBox(width: 4),
                        const Text("TODAY'S PICK",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _chipLabel(session.category.isNotEmpty ? session.category : 'Workout',
                          phaseColor),
                      const SizedBox(width: 8),
                      _chipLabel(session.difficulty.isNotEmpty ? session.difficulty : 'Beginner',
                          Colors.white38),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(session.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          height: 1.2,
                          shadows: [
                            Shadow(color: Colors.black45, blurRadius: 8)
                          ])),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _statChip(Icons.timer_outlined, '$durationMin min'),
                          const SizedBox(width: 8),
                          _statChip(Icons.local_fire_department_outlined,
                              '~${durationMin * session.estimatedCaloriesPerMinute} kcal'),
                        ],
                      ),
                      // Play button
                      GestureDetector(
                        onTap: () => _openExercise(session),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF4D79), Color(0xFFFF8EC7)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF4D79).withValues(alpha: 0.4),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.play_circle_fill, color: Colors.white, size: 18),
                              SizedBox(width: 6),
                              Text('Start',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13)),
                            ],
                          ),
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
  }

  Widget _chipLabel(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(text,
          style: const TextStyle(
              color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _statChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white70),
          const SizedBox(width: 4),
          Text(text,
              style: const TextStyle(
                  color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 3. Category Filter Bar
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildCategoryFilterBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Browse by Category',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: const BouncingScrollPhysics(),
              itemCount: _categories.length,
              itemBuilder: (ctx, i) {
                final cat = _categories[i];
                final selected = _selectedCategoryIndex == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategoryIndex = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: selected ? cat.$3 : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                          color: selected ? cat.$3 : const Color(0xFFE2E8F0)),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                  color: cat.$3.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3))
                            ]
                          : [],
                    ),
                    child: Row(
                      children: [
                        Icon(cat.$2,
                            size: 16,
                            color: selected ? Colors.white : cat.$3),
                        const SizedBox(width: 6),
                        Text(cat.$1,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: selected ? Colors.white : const Color(0xFF475569))),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 4. Explore Sessions
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildExploreSection(YogaState state) {
    final sessions = _filteredSessions(state);
    if (sessions.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Explore Sessions',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                Text('${sessions.length} workouts',
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF94A3B8))),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 220,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: const BouncingScrollPhysics(),
              itemCount: sessions.length > 8 ? 8 : sessions.length,
              itemBuilder: (ctx, i) => _buildSessionCard(sessions[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionCard(Exercise session) {
    final img = _resolveImage(session);
    final durationMin = session.durationOptionsSeconds.isNotEmpty
        ? session.durationOptionsSeconds.first ~/ 60
        : 15;

    return GestureDetector(
      onTap: () => _openExercise(session),
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Image.network(
                    img,
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        height: 120,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF9D88E3), Color(0xFFFF4D79)],
                          ),
                          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        child: const Center(
                            child: Text('🧘', style: TextStyle(fontSize: 40)))),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('$durationMin min',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 40,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Colors.black54, Colors.transparent],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Color(0xFF1E293B)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF9D88E3).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          session.difficulty.isNotEmpty ? session.difficulty : 'Beginner',
                          style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF9D88E3),
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.play_circle_fill,
                          color: Color(0xFFFF4D79), size: 20),
                    ],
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
  // 5. Menstrual Cycle Phases
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildCyclePhasesSection(YogaState state) {
    const phases = [
      (
        'Menstrual',
        '🩸',
        'Rest & Gentle Flow',
        [Color(0xFFFF7E98), Color(0xFFFF5277)],
        'period',
        'Low Energy • Restore'
      ),
      (
        'Follicular',
        '🌱',
        'Build Energy & Flow',
        [Color(0xFF4CAF50), Color(0xFF2E7D32)],
        'follicular',
        'Rising Energy • Power'
      ),
      (
        'Ovulation',
        '✨',
        'Peak Strength & HIIT',
        [Color(0xFFFFB300), Color(0xFFF57C00)],
        'ovulation',
        'Peak Energy • High'
      ),
      (
        'Luteal',
        '🍂',
        'Calm, Stretch & Pilates',
        [Color(0xFF9D88E3), Color(0xFF6C5CE7)],
        'luteal',
        'Winding Down • Balance'
      ),
    ];

    return _buildSectionWrapper(
      title: 'Yoga by Cycle Phase',
      subtitle: 'Harmonize your movement with your hormone cycle',
      onSeeAll: null,
      child: SizedBox(
        height: 195,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          physics: const BouncingScrollPhysics(),
          itemCount: phases.length,
          itemBuilder: (ctx, i) {
            final p = phases[i];
            final phaseKey = p.$5;
            final count = state.exercises.where((s) {
              if (s.menstrualCycle.containsKey(phaseKey) &&
                  s.menstrualCycle[phaseKey]!.status != 'avoid') {
                return true;
              }
              final lowerName = s.name.toLowerCase();
              if (phaseKey == 'period' && (lowerName.contains('yin') || lowerName.contains('restorative') || lowerName.contains('stretch') || s.intensity.toLowerCase() == 'low')) {
                return true;
              }
              if (phaseKey == 'follicular' && (lowerName.contains('flow') || lowerName.contains('vinyasa') || s.intensity.toLowerCase() == 'medium')) {
                return true;
              }
              if (phaseKey == 'ovulation' && (lowerName.contains('power') || lowerName.contains('core') || s.intensity.toLowerCase() == 'high')) {
                return true;
              }
              if (phaseKey == 'luteal' && (lowerName.contains('pilates') || lowerName.contains('balance') || lowerName.contains('gentle'))) {
                return true;
              }
              return false;
            }).length;

            return GestureDetector(
              onTap: () {
                AnalyticsService.logEvent(eventType: 'click_yoga_phase', targetName: p.$1);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => YogaPhaseDetailScreen(
                      phaseTitle: '${p.$1} Phase',
                      color: p.$4[0].withOpacity(0.15),
                      allSessions: state.exercises,
                    ),
                  ),
                );
              },
              child: Container(
                width: 175,
                margin: const EdgeInsets.only(right: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: p.$4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: p.$4[0].withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -8,
                      bottom: -8,
                      child: Text(p.$2,
                          style: TextStyle(fontSize: 70, color: Colors.white.withOpacity(0.2))),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(p.$2, style: const TextStyle(fontSize: 28)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.25),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text('${count > 0 ? count : 8}+ Workouts',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(p.$1,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.white)),
                          const SizedBox(height: 2),
                          Text(p.$3,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w500)),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Explore',
                                    style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: p.$4[1])),
                                const SizedBox(width: 4),
                                Icon(Icons.arrow_forward_rounded, size: 12, color: p.$4[1]),
                              ],
                            ),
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
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 6. Pregnancy Trimesters
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildPregnancySection() {
    const trimesters = [
      (
        'First Trimester',
        'Weeks 1–12',
        'Gentle movements to ease nausea & build energy',
        [Color(0xFF81C784), Color(0xFFAED581)],
        '🌱'
      ),
      (
        'Second Trimester',
        'Weeks 13–27',
        'Strengthen & prepare as your bump grows',
        [Color(0xFFFFB74D), Color(0xFFFFD54F)],
        '🌼'
      ),
      (
        'Third Trimester',
        'Weeks 28–40',
        'Safe stretches & birth preparation',
        [Color(0xFFE57373), Color(0xFFFF8A65)],
        '🌸'
      ),
    ];

    return _buildSectionWrapper(
      title: 'Pregnancy Workouts',
      subtitle: 'Safe & trimester-specific',
      onSeeAll: null,
      child: SizedBox(
        height: 220,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          physics: const BouncingScrollPhysics(),
          itemCount: trimesters.length,
          itemBuilder: (ctx, i) {
            final t = trimesters[i];
            return GestureDetector(
              onTap: () {
                AnalyticsService.logEvent(
                    eventType: 'click_yoga_pregnancy', targetName: t.$1);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PregnancyYogaProgramScreen(trimester: t.$1),
                  ),
                );
              },
              child: Container(
                width: 240,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: t.$4,
                  ),
                  boxShadow: [
                    BoxShadow(
                        color: t.$4[0].withOpacity(0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6))
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -10,
                      bottom: -10,
                      child: Text(t.$5,
                          style: const TextStyle(fontSize: 90, height: 1)),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text('Safe & Gentle',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold)),
                          ),
                          const Spacer(),
                          Text(t.$1,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20,
                                  color: Colors.white,
                                  height: 1.1)),
                          const SizedBox(height: 4),
                          Text(t.$2,
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500)),
                          const SizedBox(height: 8),
                          Text(t.$3,
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 11),
                              maxLines: 2),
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
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 7. Weekly Challenges
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildWeeklyChallengesSection(YogaState state) {
    final challenges = state.yogaWeeklyChallenges;

    return _buildSectionWrapper(
      title: 'Weekly Challenges',
      subtitle: 'Stay consistent, earn rewards',
      onSeeAll: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => WeeklyChallengeScreen()),
      ),
      child: Column(
        children: [
          // Day-by-day challenge strip
          if (challenges.isNotEmpty) ...[
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                physics: const BouncingScrollPhysics(),
                itemCount: challenges.take(7).length,
                itemBuilder: (ctx, i) => _buildChallengeDayCard(challenges[i], state),
              ),
            ),
            const SizedBox(height: 16),
          ],
          // Feature challenge banners
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _buildChallengeBanner(
                  '🔥 7-Day Core & Strength',
                  'Build power from the inside out',
                  'Day 3/7',
                  3 / 7,
                  [const Color(0xFFFF4D79), const Color(0xFFFF8EC7)],
                ),
                const SizedBox(height: 12),
                _buildChallengeBanner(
                  '🧘 Flexibility Bootcamp',
                  'Unlock your full range of motion',
                  'Day 1/7',
                  1 / 7,
                  [const Color(0xFF9D88E3), const Color(0xFF6A5ACD)],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChallengeDayCard(YogaWeeklyChallenge day, YogaState state) {
    final isCompleted = state.yogaHistory.any((h) =>
        h.sessionId == day.sessionId &&
        h.completedAt.isAfter(DateTime.now().subtract(const Duration(hours: 24))));

    return GestureDetector(
      onTap: () {
        Exercise? session;
        final targetId = day.exerciseId ?? day.sessionId;
        if (targetId != null) {
          session = state.exercises.cast<Exercise?>().firstWhere(
              (s) => s?.id == targetId,
              orElse: () => null);
        }
        session ??= state.exercises.isNotEmpty ? state.exercises.first : null;
        if (session != null) {
          _openExercise(session);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 120,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: (isCompleted ? const Color(0xFF4CAF50) : Colors.black)
                    .withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Background Image
              if (day.imageUrl.startsWith('http'))
                Image.network(
                  day.imageUrl,
                  height: double.infinity,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isCompleted
                            ? [const Color(0xFF4CAF50), const Color(0xFF2E7D32)]
                            : [const Color(0xFF2D1250), const Color(0xFF1A0A2E)],
                      ),
                    ),
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isCompleted
                          ? [const Color(0xFF4CAF50), const Color(0xFF2E7D32)]
                          : [const Color(0xFF2D1250), const Color(0xFF1A0A2E)],
                    ),
                  ),
                ),
              // Gradient Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.2),
                      Colors.black.withOpacity(0.85),
                    ],
                  ),
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            day.dayName.substring(0, 3).toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Icon(
                          isCompleted ? Icons.check_circle : Icons.bolt,
                          color: isCompleted ? const Color(0xFF26DE81) : const Color(0xFFFFCA57),
                          size: 16,
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          day.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            height: 1.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.timer_outlined, color: Colors.white70, size: 10),
                            const SizedBox(width: 3),
                            Text(
                              '${day.durationMinutes} min',
                              style: const TextStyle(color: Colors.white70, fontSize: 10),
                            ),
                            const Spacer(),
                            Text(
                              '+${day.xp} XP',
                              style: const TextStyle(
                                  color: Color(0xFFFFCA57),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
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

  Widget _buildChallengeBanner(String title, String subtitle, String progress,
      double value, List<Color> colors) {
    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => WeeklyChallengeScreen())),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(title.split(' ')[0],
                    style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title.replaceFirst(title.split(' ')[0] + ' ', ''),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF1E293B))),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFF64748B))),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(progress,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: colors[0])),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: value,
                            minHeight: 5,
                            backgroundColor: const Color(0xFFF1F5F9),
                            valueColor: AlwaysStoppedAnimation<Color>(colors[0]),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 8. Recommended For You
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildRecommendedSection(
      YogaState state, BloomState bloom, String phase) {
    final sessions = _recommendedSessions(state, bloom);
    if (sessions.isEmpty) return const SizedBox.shrink();

    return _buildSectionWrapper(
      title: 'Recommended for You',
      subtitle: bloom.isPregnant
          ? 'Safe workouts for your trimester'
          : 'Best for your $phase phase',
      onSeeAll: null,
      child: SizedBox(
        height: 240,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          physics: const BouncingScrollPhysics(),
          itemCount: sessions.length,
          itemBuilder: (ctx, i) => _buildRecommendedCard(sessions[i], phase, bloom),
        ),
      ),
    );
  }

  Widget _buildRecommendedCard(Exercise session, String phase, BloomState bloom) {
    final img = _resolveImage(session);
    final durationMin = session.durationOptionsSeconds.isNotEmpty
        ? session.durationOptionsSeconds.first ~/ 60
        : 15;
    final phaseColor = _phaseColor(phase);

    return GestureDetector(
      onTap: () => _openExercise(session),
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 14,
                offset: const Offset(0, 5))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  child: Image.network(
                    img,
                    height: 140,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 140,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [phaseColor.withOpacity(0.3), phaseColor.withOpacity(0.1)],
                        ),
                        borderRadius:
                            const BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      child: const Center(child: Text('🧘', style: TextStyle(fontSize: 50))),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.favorite_border,
                        size: 16, color: Color(0xFFFF4D79)),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: phaseColor.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      bloom.isPregnant ? 'Pregnancy Safe' : phase,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Color(0xFF1E293B)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.timer_outlined,
                          size: 12, color: Colors.grey[400]),
                      const SizedBox(width: 4),
                      Text('$durationMin min',
                          style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                      const Spacer(),
                      Text(
                        session.difficulty.isNotEmpty ? session.difficulty : 'Beginner',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: phaseColor),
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
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 9. Period Pain Relief
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildPeriodPainSection(YogaState state) {
    final sessions = _periodPainSessions(state);
    final toShow = sessions.isNotEmpty
        ? sessions
        : state.exercises
            .where((e) =>
                e.difficulty.toLowerCase() == 'beginner' ||
                e.intensity.toLowerCase() == 'low' ||
                e.name.toLowerCase().contains('stretch') ||
                e.name.toLowerCase().contains('relax'))
            .take(6)
            .toList();

    if (toShow.isEmpty) return const SizedBox.shrink();

    const symptomChips = [
      ('🩸 Cramps', Color(0xFFFF6B8A)),
      ('🧘 Pelvic Tension', Color(0xFF9D88E3)),
      ('💆 Lower Back', Color(0xFFFF9F43)),
      ('😴 Period Fatigue', Color(0xFF54A0FF)),
    ];

    return _buildSectionWrapper(
      title: '🩸 Period & Cramp Relief',
      subtitle: 'Gentle, restorative yoga to ease menstrual pain',
      onSeeAll: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Symptom chips bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: symptomChips.map((chip) {
                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: chip.$2.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: chip.$2.withOpacity(0.25)),
                  ),
                  child: Text(
                    chip.$1,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: chip.$2,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // Relief Hero Banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFF0F3), Color(0xFFFFE3E8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFFF6B8A).withOpacity(0.25)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF6B8A).withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B8A).withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text('🩸', style: TextStyle(fontSize: 26)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cycle-Synced Cramp Care',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Color(0xFFFF3366),
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Soft, soothing movements scientifically proven to release uterine cramps & relax muscles.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Exercises List
          SizedBox(
            height: 195,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: const BouncingScrollPhysics(),
              itemCount: toShow.length,
              itemBuilder: (ctx, i) => _buildPeriodReliefCard(toShow[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodReliefCard(Exercise session) {
    final img = _resolveImage(session);
    final durationMin = session.durationOptionsSeconds.isNotEmpty
        ? session.durationOptionsSeconds.first ~/ 60
        : 15;

    return GestureDetector(
      onTap: () => _openExercise(session),
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFFF6B8A).withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF6B8A).withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
              child: Stack(
                children: [
                  Image.network(
                    img,
                    height: 105,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 105,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFFF6B8A), Color(0xFFFF4D79)],
                        ),
                      ),
                      child: const Center(
                          child: Text('🧘', style: TextStyle(fontSize: 40))),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF3366),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Gentle',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFF1E293B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.timer_outlined, size: 11, color: Colors.grey[400]),
                      const SizedBox(width: 3),
                      Text(
                        '$durationMin min',
                        style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                      ),
                      const Spacer(),
                      const Icon(Icons.favorite_rounded,
                          size: 12, color: Color(0xFFFF3366)),
                    ],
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
  // 10. Pose Library CTA
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildPoseLibraryCTA() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GestureDetector(
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => const PoseLibraryScreen())),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF9D88E3), Color(0xFF7551D4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                  color: const Color(0xFF9D88E3).withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8))
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('🧘 Pose Library',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('Browse 70+ yoga poses with detailed guidance',
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.85), fontSize: 13)),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white30),
                      ),
                      child: const Text('Explore All Poses →',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13)),
                    ),
                  ],
                ),
              ),
              const Text('🌿\n🦋\n🕊️',
                  style: TextStyle(fontSize: 30), textAlign: TextAlign.right),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Shared section wrapper
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildSectionWrapper({
    required String title,
    required String subtitle,
    required Widget child,
    VoidCallback? onSeeAll,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B))),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF94A3B8))),
                    ],
                  ),
                ),
                if (onSeeAll != null)
                  GestureDetector(
                    onTap: onSeeAll,
                    child: const Text('See All',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFFF4D79))),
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
}

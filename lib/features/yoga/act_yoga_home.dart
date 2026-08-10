import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../state/bloom_state.dart';
import '../../models/yoga_models.dart';
import '../../data/mock_yoga_data.dart';
import 'act_yoga_phase_detail.dart';
import 'act_yoga_category_detail.dart';
import 'act_pregnancy_yoga_program.dart';
import 'act_daily_workout_overview.dart';
import 'act_ai_guided_workout.dart';
import 'act_workout_timer.dart';
import 'act_guided_breathing.dart';
import 'act_daily_progress.dart';
import 'act_workout_insights.dart';
import 'act_workout_history.dart';
import 'act_saved_workouts.dart';
import 'act_pose_library.dart';
import 'act_routine_detail.dart';
import 'act_pose_detail_v2.dart';
import '../../services/analytics_service.dart';
import '../widgets/streak_overview_card.dart';

class YogaHomeScreen extends StatefulWidget {
  final BloomState state;
  const YogaHomeScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<YogaHomeScreen> createState() => _YogaHomeScreenState();
}

class _YogaHomeScreenState extends State<YogaHomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  // V2 data
  List<YogaFeaturedCollection> _featuredCollections = [];
  List<YogaRoutine> _routines = [];
  List<YogaGoal> _goals = [];
  List<YogaSymptom> _detectedSymptoms = [];
  List<YogaPose> _symptomPoses = [];
  bool _loadingV2 = true;

  @override
  void initState() {
    super.initState();
    _fetchV2Data();
  }

  Future<void> _fetchV2Data() async {
    try {
      final supabase = Supabase.instance.client;

      // Featured collections
      final featRes = await supabase.from('yoga_featured_collections').select('*').eq('is_active', true).order('sort_order');
      final featured = (featRes as List).map((j) => YogaFeaturedCollection.fromJson(j)).toList();

      // Routines
      final routRes = await supabase.from('yoga_routines').select('*').eq('is_active', true).order('title');
      final routines = (routRes as List).map((j) => YogaRoutine.fromJson(j)).toList();

      // Goals
      final goalRes = await supabase.from('yoga_goals').select('*').order('sort_order');
      final goals = (goalRes as List).map((j) => YogaGoal.fromJson(j)).toList();

      // Auto-detect symptoms from current cycle phase logs
      final detectedSymptoms = await _detectSymptomsFromPeriodLogs(supabase);

      // Fetch poses for detected symptoms
      List<YogaPose> symptomPoses = [];
      if (detectedSymptoms.isNotEmpty) {
        final poseIds = detectedSymptoms.expand((s) => s.recommendedPoseIds).toSet().take(8).toList();
        if (poseIds.isNotEmpty) {
          final posesRes = await supabase.from('yoga_poses').select('*').inFilter('id', poseIds);
          symptomPoses = (posesRes as List).map((j) => YogaPose.fromJson(j)).toList();
        }
      }

      if (mounted) {
        setState(() {
          _featuredCollections = featured;
          _routines = routines;
          _goals = goals;
          _detectedSymptoms = detectedSymptoms;
          _symptomPoses = symptomPoses;
          _loadingV2 = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingV2 = false);
    }
  }

  Future<List<YogaSymptom>> _detectSymptomsFromPeriodLogs(SupabaseClient supabase) async {
    try {
      // Look at recent period logs (last 3 days) for tracked symptoms
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) return [];

      final logsRes = await supabase
          .from('period_logs')
          .select('symptoms')
          .eq('user_id', userId)
          .gte('logged_date', DateTime.now().subtract(const Duration(days: 3)).toIso8601String().split('T')[0])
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

      // Match against yoga_symptoms table
      final symptomsRes = await supabase.from('yoga_symptoms').select('*');
      final allSymptoms = (symptomsRes as List).map((j) => YogaSymptom.fromJson(j)).toList();

      return allSymptoms.where((s) {
        return trackedSymptoms.any((t) => s.name.toLowerCase().contains(t) || t.contains(s.name.toLowerCase()));
      }).take(3).toList();
    } catch (_) {
      return [];
    }
  }

  Color _phaseColor(String phase) {
    switch (phase) {
      case 'Period':     return const Color(0xFFFF6B8A);
      case 'Follicular': return const Color(0xFFFF9F43);
      case 'Ovulation':  return const Color(0xFFFFCA57);
      case 'Luteal':     return const Color(0xFFA29BFE);
      default:           return const Color(0xFF9D88E3);
    }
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
        title: Text(
          "Yoga & Workouts",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildQuickActions(),
            _buildFeaturedCollections(),     // NEW — Featured spotlight
            _buildAnalyticsSection(),
            _buildWeeklyChallenge(),
            _buildDetectedSymptoms(),        // NEW — Auto-detected from period logs
            _buildSearchBar(),
            _buildPhaseCarousel(),
            _buildBrowseByGoal(),            // NEW — Goal-based browsing
            _buildRoutinesSection(),         // NEW — Routines
            _buildPoseLibraryLink(),         // NEW — Pose library shortcut
            _buildPregnancyCarousel(),
            _buildGeneralWorkouts(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Find your center today ✨",
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      (
        'Daily Plan',
        Icons.calendar_month_rounded,
        const [Color(0xFF9D88E3), Color(0xFF7551D4)],
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => DailyWorkoutOverviewScreen(state: widget.state))),
      ),
      (
        'AI Coach',
        Icons.auto_awesome_rounded,
        const [Color(0xFF67B2FF), Color(0xFF3581E8)],
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => AiGuidedWorkoutScreen(state: widget.state))),
      ),
      (
        'Timer',
        Icons.timer_rounded,
        const [Color(0xFFFF9E7E), Color(0xFFFF6B3D)],
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WorkoutTimerScreen())),
      ),
      (
        'Breathe',
        Icons.air_rounded,
        const [Color(0xFF7DE2D1), Color(0xFF39B49C)],
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GuidedBreathingScreen())),
      ),
      (
        'Progress',
        Icons.bar_chart_rounded,
        const [Color(0xFFFF8EC7), Color(0xFFE24395)],
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DailyProgressScreen())),
      ),
      (
        'Insights',
        Icons.lightbulb_rounded,
        const [Color(0xFFFFCF54), Color(0xFFFFAE00)],
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WorkoutInsightsScreen())),
      ),
      (
        'History',
        Icons.history_rounded,
        const [Color(0xFFA5A5A5), Color(0xFF7A7A7A)],
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => WorkoutHistoryScreen(state: widget.state))),
      ),
      (
        'Saved',
        Icons.bookmark_rounded,
        const [Color(0xFF8CA6DB), Color(0xFF567EBD)],
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => SavedWorkoutsScreen(state: widget.state))),
      ),
    ];

    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: actions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 20),
        itemBuilder: (_, i) {
          final action = actions[i];
          final title = action.$1;
          final icon = action.$2;
          final colors = action.$3;
          final onTap = action.$4;

          return GestureDetector(
            onTap: onTap,
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: colors,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors[0].withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Center(
                    child: Icon(icon, size: 28, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildWeeklyChallenge() {
    final challenges = widget.state.yogaWeeklyChallenges;
    if (challenges.isEmpty) return const SizedBox.shrink();

    // Group by week or just take the first week's days
    final currentWeek = challenges.first.weekNumber;
    final weekDays = challenges.whereType<YogaWeeklyChallenge>().where((c) => c.weekNumber == currentWeek).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Weekly Challenge",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Week $currentWeek",
                  style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 140,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: weekDays.length,
              itemBuilder: (context, index) {
                final day = weekDays[index];
                return _buildWeeklyChallengeDayCard(day);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChallengeDayCard(YogaWeeklyChallenge day) {
    // Check if completed today in history
    final isCompleted = widget.state.yogaHistory.whereType<YogaHistoryRecord>().any((h) => 
        h.sessionId == day.sessionId && 
        h.completedAt.isAfter(DateTime.now().subtract(const Duration(hours: 24))));
        
    return GestureDetector(
      onTap: () {
        if (day.sessionId == null) return;
        final session = widget.state.yogaSessions.cast<YogaSession?>().firstWhere((s) => s?.id == day.sessionId, orElse: () => null);
        if (session != null) {
          // Temporarily mock it as a YogaWorkout for the player screen
          final workout = YogaWorkout(
            id: session.id,
            title: session.name,
            durationMinutes: session.timer,
            difficulty: "Intermediate",
            calories: day.calories,
            equipment: "Yoga Mat",
            illustration: session.mediaUrl ?? "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600&auto=format&fit=crop",
            exercises: [],
            isDailyChallenge: true,
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DailyWorkoutOverviewScreen(
                state: widget.state,
                suggestedWorkout: workout,
              ),
            ),
          );
        }
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isCompleted 
                ? [const Color(0xFF4CAF50), const Color(0xFF2E7D32)]
                : [const Color(0xFF2C2C2C), const Color(0xFF1A1A1A)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: (isCompleted ? const Color(0xFF4CAF50) : Colors.black).withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  day.dayName.substring(0, 3).toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Colors.white70,
                    letterSpacing: 1.2,
                  ),
                ),
                Row(
                  children: [
                    if (!isCompleted)
                      const Padding(
                        padding: EdgeInsets.only(right: 6),
                        child: Icon(Icons.fitness_center, color: Colors.white38, size: 16),
                      ),
                    if (isCompleted)
                      const Icon(Icons.check_circle, color: Colors.white, size: 18)
                    else
                      const Icon(Icons.bolt, color: Color(0xFFFFC107), size: 18),
                  ],
                ),
              ],
            ),
            const Spacer(),
            Text(
              day.title,
              style: const TextStyle(
                fontWeight: FontWeight.bold, 
                fontSize: 14,
                color: Colors.white,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.timer, size: 14, color: Colors.white70),
                const SizedBox(width: 4),
                Text(
                  "${day.durationMinutes}m",
                  style: const TextStyle(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Text(
                  "${day.calories} kcal",
                  style: const TextStyle(fontSize: 10, color: Color(0xFFFFC107), fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: "Search yoga poses, workouts, breathing...",
          hintStyle: TextStyle(color: Colors.grey),
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
      ),
    );
  }

  Widget _buildPhaseCarousel() {
    final phases = [
      {
        'title': 'Menstrual Phase',
        'desc': 'Gentle stretching & rest',
        'color': const Color(0xFFFFD1D9),
        'icon': '🩸',
      },
      {
        'title': 'Follicular Phase',
        'desc': 'Energy building flow',
        'color': const Color(0xFFDCEFD3),
        'icon': '🌱',
      },
      {
        'title': 'Ovulation Phase',
        'desc': 'High energy power yoga',
        'color': const Color(0xFFD9C7F0),
        'icon': '✨',
      },
      {
        'title': 'Luteal Phase',
        'desc': 'Calming & restorative',
        'color': const Color(0xFFFBE4D6),
        'icon': '🍂',
      },
    ];

    return _buildSection(
      title: "Yoga by Menstrual Cycle Phase",
      child: SizedBox(
        height: 160,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: phases.length,
          itemBuilder: (context, index) {
            final phase = phases[index];
            return GestureDetector(
              onTap: () {
                AnalyticsService.logEvent(
                  eventType: 'click_yoga_phase',
                  targetName: phase['title'] as String,
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => YogaPhaseDetailScreen(
                      phaseTitle: phase['title'] as String,
                      color: phase['color'] as Color,
                      allSessions: widget.state.yogaSessions,
                    ),
                  ),
                );
              },
              child: Container(
                width: 140,
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: phase['color'] as Color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      phase['icon'] as String,
                      style: const TextStyle(fontSize: 32),
                    ),
                    const Spacer(),
                    Text(
                      phase['title'] as String,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      phase['desc'] as String,
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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

  Widget _buildPregnancyCarousel() {
    return _buildSection(
      title: "Pregnancy Workouts",
      child: SizedBox(
        height: 150,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 3,
          itemBuilder: (context, index) {
            final trimesters = [
              'First Trimester',
              'Second Trimester',
              'Third Trimester',
            ];
            final colors = [
              const [Color(0xFF81C784), Color(0xFFAED581)],
              const [Color(0xFFFFB74D), Color(0xFFFFD54F)],
              const [Color(0xFFE57373), Color(0xFFFF8A65)],
            ];
            return GestureDetector(
              onTap: () {
                AnalyticsService.logEvent(
                  eventType: 'click_yoga_pregnancy',
                  targetName: trimesters[index],
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PregnancyYogaProgramScreen(
                      trimester: trimesters[index],
                      state: widget.state,
                    ),
                  ),
                );
              },
              child: Container(
                width: 260,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: colors[index],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colors[index][0].withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -20,
                      bottom: -20,
                      child: Icon(
                        Icons.favorite,
                        size: 120,
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              "Safe & Gentle",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            trimesters[index],
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "Tailored for you and your baby",
                            style: TextStyle(fontSize: 12, color: Colors.white),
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

  Widget _buildGeneralWorkouts() {
    final categories = widget.state.yogaCategories;

    return _buildSection(
      title: "General & Categorized Yoga",
      child: SizedBox(
        height: 120,
        child: categories.isEmpty
            ? const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text("No categories available yet."),
              )
            : ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  // Find sessions for this category by name
                  final sessions = widget.state.yogaSessions.where((s) => s.category == cat.title).toList();

                  return GestureDetector(
                    onTap: () {
                      AnalyticsService.logEvent(
                        eventType: 'click_yoga_category',
                        targetName: cat.title,
                      );
                      
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => YogaCategoryDetailScreen(
                            category: cat,
                            customSessions: sessions,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      width: 240,
                      margin: const EdgeInsets.only(right: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF0E6),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(
                              child: Text(cat.illustration.isNotEmpty ? cat.illustration : "🧘", style: const TextStyle(fontSize: 30)),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  cat.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "${sessions.length} Workouts",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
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
  Widget _buildAnalyticsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StreakOverviewCard(state: widget.state),
          SizedBox(height: 12),
          const Text(
            "Your Activity",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            color: Color(0xFF9059C3),
                          ),
                          Icon(
                            Icons.tune,
                            color: Colors.grey.withOpacity(0.5),
                            size: 16,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "${widget.state.yogaHistory.fold<int>(0, (sum, record) => sum + record.durationMinutes)}",
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Total minutes",
                        style: TextStyle(color: Colors.black54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Icon(
                            Icons.local_fire_department_outlined,
                            color: Color(0xFF9059C3),
                          ),
                          Icon(
                            Icons.tune,
                            color: Colors.grey.withOpacity(0.5),
                            size: 16,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "12",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Sessions done",
                        style: TextStyle(color: Colors.black54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildMonthHeatmap(DateTime monthDate) {
    final firstDay = DateTime(monthDate.year, monthDate.month, 1);
    final startOffset = firstDay.weekday - 1;
    final daysInMonth = DateTime(monthDate.year, monthDate.month + 1, 0).day;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          _monthName(monthDate.month),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(5, (weekIndex) {
            return Padding(
              padding: const EdgeInsets.only(right: 6.0),
              child: Column(
                children: List.generate(7, (dayIndex) {
                  final dayNumber =
                      (weekIndex * 7) + dayIndex - startOffset + 1;
                  bool isDone = false;
                  bool isValidDay = dayNumber > 0 && dayNumber <= daysInMonth;

                  if (isValidDay) {
                    final date = DateTime(
                      monthDate.year,
                      monthDate.month,
                      dayNumber,
                    );
                    isDone = widget.state.yogaHistory.any(
                      (h) =>
                          h.completedAt.year == date.year &&
                          h.completedAt.month == date.month &&
                          h.completedAt.day == date.day,
                    );
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 6.0),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: !isValidDay
                          ? Colors.transparent
                          : (isDone
                                ? const Color(0xFF9059C3)
                                : const Color(0xFFF0F0F0)),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
            );
          }),
        ),
      ],
    );
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  "See All",
                  style: TextStyle(
                    color: const Color(0xFFB07FD4),
                    fontWeight: FontWeight.bold,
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

  // ─────────────────────────────────────────────────────────────────────────
  // NEW V2 SECTION BUILDERS
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildFeaturedCollections() {
    if (_loadingV2) return const SizedBox.shrink();
    if (_featuredCollections.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text('Featured Collections', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          SizedBox(
            height: 130,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _featuredCollections.length,
              itemBuilder: (ctx, i) {
                final col = _featuredCollections[i];
                final color = col.color;
                return GestureDetector(
                  onTap: () {
                    // Show routines in this collection
                    final colRoutines = _routines.where((r) => col.routineIds.contains(r.id)).toList();
                    if (colRoutines.isNotEmpty) {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => RoutineDetailScreen(routine: colRoutines.first)));
                    }
                  },
                  child: Container(
                    width: 180,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [color.withOpacity(0.8), color], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(col.emoji, style: const TextStyle(fontSize: 32)),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(col.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1),
                            if (col.subtitle.isNotEmpty)
                              Text(col.subtitle, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 11), maxLines: 1),
                          ],
                        ),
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

  Widget _buildDetectedSymptoms() {
    if (_detectedSymptoms.isEmpty || _symptomPoses.isEmpty) return const SizedBox.shrink();
    final symptomNames = _detectedSymptoms.map((s) => '${s.emoji} ${s.name}').join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('💊 Feeling Better', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: const Color(0xFFFF6B8A).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: const Text('From your logs', style: TextStyle(color: Color(0xFFFF6B8A), fontSize: 10, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('Poses for $symptomNames', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          const SizedBox(height: 12),
          SizedBox(
            height: 130,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _symptomPoses.length,
              itemBuilder: (ctx, i) {
                final pose = _symptomPoses[i];
                return GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PoseDetailV2Screen(pose: pose))),
                  child: Container(
                    width: 100,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(pose.emoji, style: const TextStyle(fontSize: 32)),
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(pose.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600), textAlign: TextAlign.center, maxLines: 2),
                        ),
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

  Widget _buildBrowseByGoal() {
    if (_goals.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text('Browse by Goal', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _goals.take(12).map((g) {
                return GestureDetector(
                  onTap: () {
                    // Filter routines by goal and push first one
                    final goalRoutines = _routines.where((r) => r.goal == g.name).toList();
                    if (goalRoutines.isNotEmpty) {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => RoutineDetailScreen(routine: goalRoutines.first)));
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF9D88E3).withOpacity(0.3)),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(g.emoji, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 6),
                        Text(g.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoutinesSection() {
    if (_routines.isEmpty) return const SizedBox.shrink();
    // Show featured or all routines
    final display = _routines.where((r) => r.isFeatured).take(6).toList();
    final toShow = display.isEmpty ? _routines.take(6).toList() : display;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                const Text('Routines', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PoseLibraryScreen())),
                  child: const Text('See all', style: TextStyle(color: Color(0xFF9D88E3), fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 160,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: toShow.length,
              itemBuilder: (ctx, i) {
                final r = toShow[i];
                return GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RoutineDetailScreen(routine: r))),
                  child: Container(
                    width: 160,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 80,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [const Color(0xFF9D88E3).withOpacity(0.15), const Color(0xFFFF6B8A).withOpacity(0.1)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                          ),
                          child: Center(child: Text(r.emoji, style: const TextStyle(fontSize: 36))),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text('${r.durationMinutes} min · ${r.difficulty}', style: TextStyle(fontSize: 11, color: Colors.grey[500])),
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
        ],
      ),
    );
  }

  Widget _buildPoseLibraryLink() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PoseLibraryScreen())),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF9D88E3), Color(0xFF7551D4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🧘 Pose Library', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Browse all 70+ yoga poses', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                    child: const Text('Explore →', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                  ),
                ],
              ),
              const Spacer(),
              const Text('🌿\n🕊️\n🦋', style: TextStyle(fontSize: 28), textAlign: TextAlign.right),
            ],
          ),
        ),
      ),
    );
  }
}

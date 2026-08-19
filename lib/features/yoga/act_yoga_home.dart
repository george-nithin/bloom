import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../state/bloom_state.dart';
import '../../state/yoga_state.dart';
import '../../models/yoga_models.dart';
import '../../models/exercise_model.dart';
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
import '../../utils/fertility_utils.dart';
import 'act_weekly_challenge.dart';
import 'package:provider/provider.dart';

class YogaHomeScreen extends StatefulWidget {
  const YogaHomeScreen({Key? key}) : super(key: key);

  @override
  State<YogaHomeScreen> createState() => _YogaHomeScreenState();
}

class _YogaHomeScreenState extends State<YogaHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _currentPickPage = 0;
  final PageController _pickPageController = PageController();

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
      final state = context.watch<YogaState>();
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8.0, top: 8.0, bottom: 8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTodaysPickCarousel(),
            _buildHorizontalScrollCards(),
            _buildBrowseByCategories(),
            _buildPregnancyCarousel(),
            _buildPhaseCarousel(),
            _buildWeeklyChallengeSection(),
            _buildRecommendedSection(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    String greeting = "Find your center today ✨";
    
    if (context.read<BloomState>().isPregnant) {
      greeting = "You are currently in your Pregnancy Phase 🌸";
    } else {
      final ci = FertilityUtils.predictForDate(date: DateTime.now(), state: context.read<BloomState>());
      String phaseName = "";
      if (ci.status == FertilityStatus.loggedPeriod || ci.status == FertilityStatus.predictedPeriod) {
        phaseName = "Menstrual";
      } else if (ci.status == FertilityStatus.high || ci.status == FertilityStatus.ovulation) {
        phaseName = "Ovulation";
      } else {
        // Simple heuristic for follicular vs luteal if not in fertile window
        phaseName = ci.daysSinceLastPeriod < 14 ? "Follicular" : "Luteal";
      }
      greeting = "You are currently in your $phaseName Phase ✨";
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF9059C3)),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildTodaysPickCarousel() {
    final sessions = context.read<BloomState>().exercises.take(3).toList();
    if (sessions.isEmpty) return const SizedBox.shrink();

    final screenHeight = MediaQuery.of(context).size.height;
    final cardHeight = (screenHeight * 0.44).clamp(280.0, 420.0);

    return Column(
      children: [
        SizedBox(
          height: cardHeight,
          child: PageView.builder(
            controller: _pickPageController,
            onPageChanged: (index) => setState(() => _currentPickPage = index),
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final session = sessions[index];
              return _buildTodaysPickCard(session, cardHeight);
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            sessions.length,
            (index) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentPickPage == index ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _currentPickPage == index ? const Color(0xFFFF4D79) : Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildTodaysPickCard(Exercise session, double cardHeight) {
    String displayImage = session.imageUrl.isNotEmpty ? session.imageUrl : session.thumbnailUrl;
    if (displayImage.isEmpty) {
      // Provide a nice yoga fallback image based on the session name
      if (session.name.toLowerCase().contains('relax') || session.name.toLowerCase().contains('sleep')) {
        displayImage = "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop";
      } else if (session.name.toLowerCase().contains('flow') || session.name.toLowerCase().contains('morning')) {
        displayImage = "https://images.unsplash.com/photo-1599901860904-17e6ed7083a0?q=80&w=800&auto=format&fit=crop";
      } else {
        displayImage = "https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=800&auto=format&fit=crop";
      }
    }
    final int durationMinutes = session.durationOptionsSeconds.isNotEmpty ? session.durationOptionsSeconds.first ~/ 60 : 0;
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFDF0F3),
            const Color(0xFFFDE6E9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        image: true ? DecorationImage(
          image: NetworkImage(displayImage),
          alignment: Alignment.centerRight,
          fit: BoxFit.cover,
        ) : null,
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFDF0F3).withValues(alpha: 0.95),
                  const Color(0xFFFDF0F3).withValues(alpha: 0.7),
                  Colors.transparent,
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: const [0.4, 0.6, 1.0],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_border, size: 14, color: Color(0xFFFF4D79)),
                          const SizedBox(width: 4),
                          const Text(
                            "TODAY'S PICK",
                            style: TextStyle(
                              color: Color(0xFFFF4D79),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.bookmark_border, size: 18, color: Colors.black87),
                    ),
                  ],
                ),
                const Spacer(),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.6,
                  child: Text(
                    session.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1E293B),
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.timer_outlined, size: 14, color: Color(0xFFFF4D79)),
                        const SizedBox(width: 4),
                        Text(
                          "$durationMinutes min",
                          style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.signal_cellular_alt, size: 14, color: Color(0xFFFF4D79)),
                        const SizedBox(width: 4),
                        Text(
                          session.difficulty.isNotEmpty ? session.difficulty : "Beginner",
                          style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.fitness_center_outlined, size: 14, color: Color(0xFFFF4D79)),
                        const SizedBox(width: 4),
                        SizedBox(
                          width: 100, // Constrain width to avoid overflow
                          child: Text(
                            session.equipmentRequired ? session.equipment.join(", ") : "No Equipment",
                            style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.6,
                  child: Text(
                    session.instructions.isNotEmpty ? session.instructions : "A quick full body routine to energize your body and boost your mood.",
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF475569),
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    final workout = YogaWorkout(
                      id: session.id,
                      title: session.name,
                      durationMinutes: durationMinutes,
                      difficulty: session.difficulty.isNotEmpty ? session.difficulty : "Beginner",
                      calories: 120,
                      equipment: session.equipmentRequired ? session.equipment.join(", ") : "No Equipment",
                      illustration: true ? displayImage : "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600&auto=format&fit=crop",
                      exercises: [],
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DailyWorkoutOverviewScreen(
                          suggestedWorkout: workout,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF4D79),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF4D79).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.play_circle_fill, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text(
                          "Start Workout",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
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

  Widget _buildQuickActions() {
    final actions = [
      (
        'Daily Plan',
        Icons.calendar_month_rounded,
        const [Color(0xFF9D88E3), Color(0xFF7551D4)],
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => DailyWorkoutOverviewScreen())),
      ),
      (
        'Breathe',
        Icons.air_rounded,
        const [Color(0xFF7DE2D1), Color(0xFF39B49C)],
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GuidedBreathingScreen())),
      ),
      (
        'Timer',
        Icons.timer_rounded,
        const [Color(0xFFFF9E7E), Color(0xFFFF6B3D)],
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WorkoutTimerScreen())),
      ),
      (
        'Balance',
        Icons.self_improvement_rounded,
        const [Color(0xFFFFCF54), Color(0xFFFFAE00)],
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WorkoutInsightsScreen())), // Hormone Balance mapped to Insights for now
      ),
      (
        'History',
        Icons.history_rounded,
        const [Color(0xFFA5A5A5), Color(0xFF7A7A7A)],
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => WorkoutHistoryScreen())),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WeeklyChallengeScreen(),
            ),
          );
        },
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFE94E5E), Color(0xFFC0392B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE94E5E).withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Weekly Challenge",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      "Build your streak by completing daily challenges!",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyChallengeDayCard(YogaWeeklyChallenge day) {
    // Check if completed today in history
    final isCompleted = context.read<BloomState>().yogaHistory.whereType<YogaHistoryRecord>().any((h) => 
        h.sessionId == day.sessionId && 
        h.completedAt.isAfter(DateTime.now().subtract(const Duration(hours: 24))));
        
    return GestureDetector(
      onTap: () {
        if (day.sessionId == null) return;
        final session = context.read<BloomState>().exercises.cast<Exercise?>().firstWhere((s) => s?.id == day.sessionId, orElse: () => null);
        if (session != null) {
          String displayImage = session.imageUrl.isNotEmpty ? session.imageUrl : session.thumbnailUrl;
    if (displayImage.isEmpty) {
      // Provide a nice yoga fallback image based on the session name
      if (session.name.toLowerCase().contains('relax') || session.name.toLowerCase().contains('sleep')) {
        displayImage = "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop";
      } else if (session.name.toLowerCase().contains('flow') || session.name.toLowerCase().contains('morning')) {
        displayImage = "https://images.unsplash.com/photo-1599901860904-17e6ed7083a0?q=80&w=800&auto=format&fit=crop";
      } else {
        displayImage = "https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=800&auto=format&fit=crop";
      }
    }
          final int durationMinutes = session.durationOptionsSeconds.isNotEmpty ? session.durationOptionsSeconds.first ~/ 60 : 0;
          // Temporarily mock it as a YogaWorkout for the player screen
          final workout = YogaWorkout(
            id: session.id,
            title: session.name,
            durationMinutes: durationMinutes,
            difficulty: session.difficulty.isNotEmpty ? session.difficulty : "Intermediate",
            calories: day.calories,
            equipment: session.equipmentRequired ? session.equipment.join(", ") : "Yoga Mat",
            illustration: true ? displayImage : "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600&auto=format&fit=crop",
            exercises: [],
            isDailyChallenge: true,
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DailyWorkoutOverviewScreen(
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
        'icon': '🩸'},
      {
        'title': 'Follicular Phase',
        'desc': 'Energy building flow',
        'color': const Color(0xFFDCEFD3),
        'icon': '🌱'},
      {
        'title': 'Ovulation Phase',
        'desc': 'High energy power yoga',
        'color': const Color(0xFFD9C7F0),
        'icon': '✨'},
      {
        'title': 'Luteal Phase',
        'desc': 'Calming & restorative',
        'color': const Color(0xFFFBE4D6),
        'icon': '🍂'},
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
                      allSessions: context.read<BloomState>().exercises,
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
    final categories = context.read<BloomState>().yogaCategories;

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
                  final sessions = context.read<BloomState>().exercises.where((s) => s.category == cat.title).toList();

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
  int _calculateCurrentStreak(List<DateTime> sortedDatesDesc) {
    if (sortedDatesDesc.isEmpty) return 0;
    
    final today = DateTime.now();
    final todayStr = today.toIso8601String().split('T')[0];
    final yesterdayStr = today.subtract(const Duration(days: 1)).toIso8601String().split('T')[0];
    
    final datesStr = sortedDatesDesc.map((d) => d.toIso8601String().split('T')[0]).toList();
    
    if (!datesStr.contains(todayStr) && !datesStr.contains(yesterdayStr)) {
      return 0;
    }
    
    int streak = 0;
    DateTime currentCheck = datesStr.contains(todayStr) ? today : today.subtract(const Duration(days: 1));
    
    while (true) {
      final checkStr = currentCheck.toIso8601String().split('T')[0];
      if (datesStr.contains(checkStr)) {
        streak++;
        currentCheck = currentCheck.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  Widget _buildHorizontalScrollCards() {
    final sessions = context.read<BloomState>().exercises;
    if (sessions.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Explore Sessions",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  "See All",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFFF4D79),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: sessions.length > 5 ? 5 : sessions.length,
              itemBuilder: (context, index) {
                final session = sessions[index];
                return _buildHorizontalCard(session);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalCard(Exercise session) {
    String displayImage = session.imageUrl.isNotEmpty ? session.imageUrl : session.thumbnailUrl;
    if (displayImage.isEmpty) {
      // Provide a nice yoga fallback image based on the session name
      if (session.name.toLowerCase().contains('relax') || session.name.toLowerCase().contains('sleep')) {
        displayImage = "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop";
      } else if (session.name.toLowerCase().contains('flow') || session.name.toLowerCase().contains('morning')) {
        displayImage = "https://images.unsplash.com/photo-1599901860904-17e6ed7083a0?q=80&w=800&auto=format&fit=crop";
      } else {
        displayImage = "https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=800&auto=format&fit=crop";
      }
    }
    final durationMinutes = session.durationOptionsSeconds.isNotEmpty 
        ? session.durationOptionsSeconds.first ~/ 60 
        : 15;

    return GestureDetector(
      onTap: () {
        final workout = YogaWorkout(
          id: session.id,
          title: session.name,
          durationMinutes: durationMinutes,
          difficulty: session.difficulty.isNotEmpty ? session.difficulty : "Beginner",
          calories: 100,
          equipment: session.equipmentRequired ? session.equipment.join(", ") : "None",
          illustration: displayImage,
          exercises: [],
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DailyWorkoutOverviewScreen(
              suggestedWorkout: workout,
            ),
          ),
        );
      },
      child: Container(
        width: 160,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(
                displayImage,
                height: 110,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 110,
                    color: Colors.grey.withValues(alpha: 0.1),
                    child: const Icon(Icons.fitness_center, color: Colors.grey),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.schedule, size: 12, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        "$durationMinutes min",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.flash_on, size: 12, color: Color(0xFFFF4D79)),
                      const SizedBox(width: 2),
                      Text(
                        session.difficulty,
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFFF4D79),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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

  Widget _buildBrowseByCategories() {
    final categories = [
      ('Strength', Icons.fitness_center, const Color(0xFFFF4D79)),
      ('Yoga', Icons.self_improvement, const Color(0xFFFF8EC7)),
      ('Cardio', Icons.directions_run, const Color(0xFFFF4D79)),
      ('Pilates', Icons.sports_gymnastics, const Color(0xFFFF4D79)),
      ('Stretching', Icons.accessibility_new, const Color(0xFFFF8EC7)),
      ('Meditation', Icons.spa, const Color(0xFFFF8EC7)),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Browse by Category",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                ),
                const Text(
                  "View All",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFFF4D79)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                return GestureDetector(
                  onTap: () {
                    final matchingSessions = context.read<BloomState>().exercises.where((s) => s.category.toLowerCase().contains(cat.$1.toLowerCase())).toList();
                    final categoryObj = context.read<BloomState>().yogaCategories.firstWhere(
                      (c) => c.title.toLowerCase() == cat.$1.toLowerCase(),
                      orElse: () => YogaCategory(id: cat.$1, title: cat.$1, description: '', illustration: '✨', benefits: ''),
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => YogaCategoryDetailScreen(
                          category: categoryObj,
                          customSessions: matchingSessions.isEmpty ? context.read<BloomState>().exercises.take(5).toList() : matchingSessions,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: cat.$3.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(cat.$2, color: cat.$3, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          cat.$1, 
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: cat.$3),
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
                    isDone = context.read<BloomState>().yogaHistory.any(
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
  Widget _buildPregnancyAndCycleSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Left Card: Pregnancy
            Expanded(
              child: GestureDetector(
                onTap: () {}, // Navigate to pregnancy
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Pregnancy Workouts",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B), height: 1.2),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Safe & effective workouts for every trimester.",
                        style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                      const Spacer(),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          "Explore",
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          _buildMiniTag("1st Trimester"),
                          _buildMiniTag("2nd Trimester"),
                          _buildMiniTag("3rd Trimester"),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Right Card: Cycle
            Expanded(
              child: GestureDetector(
                onTap: () {}, // Navigate to cycle
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF0F3),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Yoga by Menstrual Cycle",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B), height: 1.2),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Practice in sync with your body & feel your best.",
                        style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                      const Spacer(),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildPhaseIcon(Icons.water_drop, const Color(0xFFFF4D79)),
                          _buildPhaseIcon(Icons.spa, const Color(0xFF38BDF8)),
                          _buildPhaseIcon(Icons.wb_sunny, const Color(0xFFFBBF24)),
                          _buildPhaseIcon(Icons.nightlight_round, const Color(0xFFA78BFA)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: const TextStyle(fontSize: 9, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildPhaseIcon(IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 4),
        Container(
          width: 16,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(1.5),
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyChallengeSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Weekly Challenges",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                ),
                const Text(
                  "View All",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFFF4D79)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 2,
              itemBuilder: (context, index) {
                final isFirst = index == 0;
                final challengeName = isFirst ? "7-Day Core Challenge" : "Flexibility Bootcamp";
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(title: Text(challengeName)),
                          body: const Center(child: Text("Challenge details coming soon...")),
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: 280,
                    margin: const EdgeInsets.only(right: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isFirst ? const Color(0xFFFDF0F3) : const Color(0xFFF1F5F9),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isFirst ? Icons.local_fire_department : Icons.accessibility_new, 
                                color: isFirst ? const Color(0xFFFF4D79) : const Color(0xFF38BDF8),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    challengeName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isFirst ? "Build strength & stability" : "Improve your range of motion",
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Text(
                              isFirst ? "Day 3 / 7" : "Day 1 / 7",
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: isFirst ? 3 / 7 : 1 / 7,
                                  minHeight: 6,
                                  backgroundColor: const Color(0xFFF1F5F9),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isFirst ? const Color(0xFFFF4D79) : const Color(0xFF38BDF8)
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendedSection() {
    final sessions = context.read<BloomState>().exercises.where((s) => s.category.toLowerCase() == 'strength').take(3).toList();
    if (sessions.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Recommended for You",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                ),
                const Text(
                  "View All",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFFF4D79)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: sessions.length,
              itemBuilder: (context, index) {
                final session = sessions[index];
                final int durationMinutes = session.durationOptionsSeconds.isNotEmpty ? session.durationOptionsSeconds.first ~/ 60 : 0;
                final bool hasImage = session.imageUrl.isNotEmpty || session.thumbnailUrl.isNotEmpty;
                String displayImage = session.imageUrl.isNotEmpty ? session.imageUrl : session.thumbnailUrl;
                if (displayImage.isEmpty) {
                  // Provide a nice yoga fallback image based on the session name
                  if (session.name.toLowerCase().contains('relax') || session.name.toLowerCase().contains('sleep')) {
                    displayImage = "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop";
                  } else if (session.name.toLowerCase().contains('flow') || session.name.toLowerCase().contains('morning')) {
                    displayImage = "https://images.unsplash.com/photo-1599901860904-17e6ed7083a0?q=80&w=800&auto=format&fit=crop";
                  } else {
                    displayImage = "https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=800&auto=format&fit=crop";
                  }
                }
                
                return GestureDetector(
                  onTap: () {
                    final workout = YogaWorkout(
                      id: session.id,
                      title: session.name,
                      durationMinutes: durationMinutes,
                      difficulty: session.difficulty.isNotEmpty ? session.difficulty : "Intermediate",
                      calories: 150,
                      equipment: session.equipmentRequired ? session.equipment.join(", ") : "None",
                      illustration: true ? displayImage : "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600&auto=format&fit=crop",
                      exercises: [],
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DailyWorkoutOverviewScreen(
                          suggestedWorkout: workout,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: 240,
                    margin: const EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image part
                        Expanded(
                          flex: 3,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                                child: hasImage 
                                  ? Image.network(displayImage, fit: BoxFit.cover)
                                  : Container(color: const Color(0xFFFDF0F3)),
                              ),
                              Positioned(
                                top: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.favorite_border, size: 16, color: Color(0xFFFF4D79)),
                                ),
                              ),
                              Positioned(
                                bottom: 12,
                                left: 12,
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.6),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text("Strength", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.6),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text("${session.durationOptionsSeconds.isNotEmpty ? session.durationOptionsSeconds.first ~/ 60 : 0} min", style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Text part
                        Expanded(
                          flex: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  session.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Text("Intermediate", style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.signal_cellular_alt, size: 12, color: Color(0xFF64748B)),
                                  ],
                                ),
                              ],
                            ),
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
}

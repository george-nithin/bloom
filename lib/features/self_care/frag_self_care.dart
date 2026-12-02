import '../../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../state/bloom_state.dart';
import '../../models/reminder.dart';
import '../../models/self_care_log.dart';
import '../../models/wellness_profile.dart';
import '../../widgets/generic_modals.dart';
import '../../widgets/self_care_dialog.dart';
import '../hydration/screens/hydration_dashboard_screen.dart';
import '../yoga/act_yoga_home.dart';
import '../yoga/act_guided_breathing.dart';
import '../cycle/act_mood_checkin.dart';
import '../journal/frag_journal.dart';
import '../insights/act_self_assessment.dart';
import '../reminders/act_reminders.dart';
import 'widgets/cycle_wellness_cards.dart';
import 'widgets/wellness_profile_section.dart';
import 'package:provider/provider.dart';

class SelfCareTab extends StatefulWidget {

  const SelfCareTab({Key? key}) : super(key: key);

  @override
  State<SelfCareTab> createState() => _SelfCareTabState();
}

class _SelfCareTabState extends State<SelfCareTab> {
  int _activeSegment = 0; // 0 = Habits, 1 = Reminders, 2 = Skin Care Shop
  String _activeCategory = 'all'; // 'all', 'skin', 'hair', 'period', 'body'
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _parseHexColor(String hexStr) {
    final hex = hexStr.replaceFirst('#', '');
    return Color(int.parse("FF$hex", radix: 16));
  }

  IconData _mapIcon(String name) {
    switch (name) {
      case 'spa': return Icons.spa;
      case 'favorite':
      case 'heart': return Icons.favorite;
      case 'directions_walk':
      case 'walk': return Icons.directions_walk;
      case 'movie':
      case 'film': return Icons.movie;
      case 'restaurant':
      case 'mug-hot': return Icons.restaurant;
      case 'soap': return Icons.soap;
      case 'auto_awesome': return Icons.auto_awesome;
      case 'face_retouching_natural': return Icons.face_retouching_natural;
      case 'style': return Icons.style;
      case 'weekend': return Icons.weekend;
      case 'menu_book': return Icons.menu_book;
      case 'phonelink_erase': return Icons.phonelink_erase;
      default: return Icons.star;
    }
  }

  IconData _mapReminderIcon(String category) {
    switch (category) {
      case 'water': return Icons.local_drink_outlined;
      case 'medicine': return Icons.medical_services_outlined;
      case 'self_care': return Icons.spa_outlined;
      case 'exercise': return Icons.directions_run_outlined;
      default: return Icons.alarm_on_outlined;
    }
  }

  Color _getReminderColor(String category) {
    switch (category) {
      case 'water': return const Color(0xFF6B9FD4);
      case 'medicine': return const Color(0xFFD94F4F);
      case 'self_care': return BloomColors.primary;
      case 'exercise': return const Color(0xFF6BCB9B);
      default: return const Color(0xFFA89B94);
    }
  }

  Color _getReminderBg(String category) {
    switch (category) {
      case 'water': return const Color(0xFFE8F0F8);
      case 'medicine': return const Color(0xFFFDE8E8);
      case 'self_care': return const Color(0xFFFFE4EC);
      case 'exercise': return const Color(0xFFE6F5F0);
      default: return const Color(0xFFF0ECE8);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();

    // Segment widgets: 0 = Wellness Hub, 1 = Daily Habits, 2 = Reminders
    Widget activeView;
    if (_activeSegment == 0) {
      activeView = _buildSelfCareHubView(state);
    } else if (_activeSegment == 1) {
      activeView = _buildHabitsView(state);
    } else {
      activeView = _buildRemindersView(state);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Segmented Control Header
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF0E0DA).withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                _buildSegmentBtn(0, "Wellness Hub"),
                _buildSegmentBtn(1, "Daily Habits"),
                _buildSegmentBtn(2, "Reminders"),
              ],
            ),
          ),

          // Active Content View
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 24),
              child: activeView,
            ),
          ),
        ],
      ),
    );
  }

  void _openToolkitTarget(BloomState state, SelfCareToolkitTarget target) {
    switch (target) {
      case SelfCareToolkitTarget.hydration:
        final hydration = state.hydrationState;
        if (hydration != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => HydrationDashboardScreen(hydrationState: hydration),
            ),
          );
        }
        break;
      case SelfCareToolkitTarget.yoga:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const YogaHomeScreen()),
        );
        break;
      case SelfCareToolkitTarget.breathing:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const GuidedBreathingScreen()),
        );
        break;
      case SelfCareToolkitTarget.mood:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MoodCheckinScreen()),
        );
        break;
      case SelfCareToolkitTarget.assessments:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ActSelfAssessment()),
        );
        break;
      case SelfCareToolkitTarget.reminders:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => RemindersScreen()),
        );
        break;
    }
  }

  /// Consolidated Self-Care Hub uniting Hydration, Yoga, Breathing, Mood, Journal,
  /// Reminders, and Wellness Assessments in one place.
  Widget _buildSelfCareHubView(BloomState state) {
    final hydration = state.hydrationState;
    final intakeMl = hydration?.today.actualConsumedMl ?? 0;
    final goalMl = hydration?.today.personalGoalMl ?? 2000;
    final hydrationPct = hydration?.today.completionPercentage ?? 0.0;
    final journalCount = state.journal.length;
    final moodCount = state.moods.length;
    final activeReminders = state.reminders.where((r) => r.is_active).length;
    final recommendedTools = WellnessInsightEngine.recommendedTools(
      state.wellnessProfile,
      isPregnant: state.isPregnant,
      tryingToConceive: state.tryingToConceive,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progressive, non-overwhelming personalization & insights section
        WellnessProfileSection(
          state: state,
          onOpenTool: (target) => _openToolkitTarget(state, target),
        ),

        // Hydration live summary card
        GestureDetector(
          onTap: () {
            if (hydration != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HydrationDashboardScreen(hydrationState: hydration),
                ),
              );
            }
          },
          child: Container(
            padding: const EdgeInsets.all(18),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE8F4FD), Color(0xFFF3F9FE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: recommendedTools.contains(SelfCareToolkitTarget.hydration)
                    ? const Color(0xFF4A90D9)
                    : const Color(0xFFC8E3F8),
                width: recommendedTools.contains(SelfCareToolkitTarget.hydration)
                    ? 1.5
                    : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.water_drop_rounded, color: Color(0xFF4A90D9), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Flexible(
                                child: Text(
                                  "Hydration Tracker",
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: BloomColors.textDark,
                                  ),
                                ),
                              ),
                              if (recommendedTools.contains(SelfCareToolkitTarget.hydration)) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF4A90D9).withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    "For you",
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF2F6DB3),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            "$intakeMl / $goalMl ml today",
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B5E59),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Color(0xFF4A90D9)),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: hydrationPct,
                    minHeight: 7,
                    backgroundColor: Colors.white,
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4A90D9)),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Self-Care Toolkit Grid
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.08,
          children: [
            _buildHubTile(
              icon: Icons.self_improvement_rounded,
              title: "Yoga & Flow",
              subtitle: "Phase-synced stretches",
              color: const Color(0xFFB07FD4),
              bg: const Color(0xFFF3EBFA),
              isRecommended: recommendedTools.contains(SelfCareToolkitTarget.yoga),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const YogaHomeScreen()),
              ),
            ),
            _buildHubTile(
              icon: Icons.air_rounded,
              title: "Guided Breathing",
              subtitle: "Calm mind & stress",
              color: const Color(0xFF4EB89B),
              bg: const Color(0xFFE7F6F1),
              isRecommended: recommendedTools.contains(SelfCareToolkitTarget.breathing),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GuidedBreathingScreen()),
              ),
            ),
            _buildHubTile(
              icon: Icons.mood_rounded,
              title: "Mood Check-In",
              subtitle: moodCount == 0 ? "Log how you feel" : "$moodCount check-ins logged",
              color: const Color(0xFFF4A261),
              bg: const Color(0xFFFFF2E6),
              isRecommended: recommendedTools.contains(SelfCareToolkitTarget.mood),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MoodCheckinScreen()),
              ),
            ),
            _buildHubTile(
              icon: Icons.menu_book_rounded,
              title: "My Diary",
              subtitle: journalCount == 0 ? "Write a reflection" : "$journalCount entries saved",
              color: const Color(0xFFE85D75),
              bg: const Color(0xFFFFE8EE),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => Scaffold(
                    appBar: AppBar(
                      backgroundColor: Colors.white,
                      elevation: 0,
                      leading: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                      title: const Text(
                        "My Diary",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: BloomColors.textDark,
                        ),
                      ),
                    ),
                    body: JournalTab(),
                  ),
                ),
              ),
            ),
            _buildHubTile(
              icon: Icons.health_and_safety_outlined,
              title: "Self-Assessments",
              subtitle: "PCOS, PMDD & wellness",
              color: const Color(0xFF7367F0),
              bg: const Color(0xFFEFEDFD),
              isRecommended: recommendedTools.contains(SelfCareToolkitTarget.assessments),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ActSelfAssessment()),
              ),
            ),
            _buildHubTile(
              icon: Icons.notifications_active_outlined,
              title: "Self-Care Alerts",
              subtitle: "$activeReminders active reminders",
              color: const Color(0xFFF9388F),
              bg: const Color(0xFFFFEBF4),
              isRecommended: recommendedTools.contains(SelfCareToolkitTarget.reminders),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => RemindersScreen()),
              ),
            ),
          ],
        ),

        // Cycle Health Tools & Clinical Self-Assessments
        if (!state.isPregnant) ...[
          const SizedBox(height: 18),
          const IrregularCycleCard(),
          const SizedBox(height: 16),
          const EventAnalysisCard(),
        ],
        const SizedBox(height: 18),
        const HealthAssessmentsSection(),
      ],
    );
  }

  Widget _buildHubTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color bg,
    bool isRecommended = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isRecommended
                ? color.withValues(alpha: 0.55)
                : color.withValues(alpha: 0.18),
            width: isRecommended ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const Spacer(),
                if (isRecommended)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "For you",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF7A6D68),
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentBtn(int idx, String label) {
    final isSelected = _activeSegment == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _activeSegment = idx;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    )
                  ]
                : [],
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              color: isSelected ? BloomColors.primary : const Color(0xFFA89B94),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHabitsView(BloomState state) {
    final todayStr = DateTime.now().toIso8601String().split('T')[0];
    int activeCount = 0;
    int totalCount = CARE_HABITS.length;
    for (var habit in CARE_HABITS) {
      if (state.sc[habit.id] == true) {
        activeCount++;
      }
    }
    
    final completedRoutines = state.selfCareLogs.where((s) => s.lastDone == todayStr).length;
    final totalRoutines = state.selfCareLogs.length;
    
    final completedTotal = activeCount + completedRoutines;
    final grandTotal = totalCount + totalRoutines;
    
    final pct = grandTotal > 0 ? ((completedTotal / grandTotal) * 100).round() : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFF0E0DA)),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2D1B14).withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Self-Care Progress",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D1B14),
                    ),
                  ),
                  Text(
                    "$pct%",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: grandTotal > 0 ? completedTotal / grandTotal : 0.0,
                  backgroundColor: const Color(0xFFF0E0DA),
                  valueColor: const AlwaysStoppedAnimation<Color>(BloomColors.primary),
                  minHeight: 5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Core Habits Section Header
        const Text(
          "DAILY TRACKERS",
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Color(0xFFA89B94),
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),

        // Core Habits list
        AnimationLimiter(
          child: ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: CARE_HABITS.length,
            itemBuilder: (context, idx) {
              final c = CARE_HABITS[idx];
              final todayStr = DateTime.now().toIso8601String().split('T')[0];
              final isToggled = state.sc[c.id]?.contains(todayStr) ?? false;
              final streak = state.getHabitStreak(c.id);
              final iconBgColor = _parseHexColor(c.bg);
              final iconColor = _parseHexColor(c.color);

              return AnimationConfiguration.staggeredList(
                position: idx,
                duration: const Duration(milliseconds: 350),
                child: SlideAnimation(
                  verticalOffset: 30.0,
                  child: FadeInAnimation(
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFF0E0DA)),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: iconBgColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _mapIcon(c.icon),
                      color: iconColor,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D1B14),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              c.freq,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFFA89B94),
                              ),
                            ),
                            if (streak > 0) ...[
                              const SizedBox(width: 8),
                              const Icon(Icons.local_fire_department, size: 10, color: BloomColors.primary),
                              const SizedBox(width: 2),
                              Text(
                                "$streak streak",
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: BloomColors.primary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  GestureDetector(
                    onTap: () => state.toggleHabit(c.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 26,
                      decoration: BoxDecoration(
                        color: isToggled ? BloomColors.primary : const Color(0xFFF0E0DA),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      padding: const EdgeInsets.all(3),
                      child: AnimatedAlign(
                        duration: const Duration(milliseconds: 200),
                        alignment: isToggled ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 3,
                                offset: Offset(0, 1),
                              )
                            ]
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  ),
),
        const SizedBox(height: 20),

        // Custom Routines Header Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "MY SELF-CARE ROUTINES",
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFFA89B94),
                letterSpacing: 1.2,
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => AddSelfCareDialog(),
                );
              },
              icon: const Icon(Icons.add, size: 12),
              label: const Text("Add Routine", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                minimumSize: Size.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (state.selfCareLogs.isEmpty) ...[
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32.0),
              child: Column(
                children: const [
                  Text("🌸", style: TextStyle(fontSize: 32)),
                  SizedBox(height: 10),
                  Text(
                    "No custom routines scheduled yet.\nTap 'Add Routine' to start tracking streak rewards!",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: Color(0xFFA89B94)),
                  ),
                ],
              ),
            ),
          ),
        ] else ...[
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.selfCareLogs.length,
            itemBuilder: (context, idx) {
              final log = state.selfCareLogs[idx];
              final doneToday = log.lastDone == todayStr;

              IconData catIcon = Icons.star;
              Color catColor = BloomColors.primary;
              Color catBg = const Color(0xFFFFE4EC);

              if (log.category == 'face') {
                catIcon = Icons.face_retouching_natural;
                catColor = BloomColors.primary;
                catBg = const Color(0xFFFFE4EC);
              } else if (log.category == 'hair') {
                catIcon = Icons.spa;
                catColor = BloomColors.gradientBottom;
                catBg = const Color(0xFFFFF0E6);
              } else if (log.category == 'nail') {
                catIcon = Icons.brush;
                catColor = const Color(0xFFB07FD4);
                catBg = const Color(0xFFF0E6FF);
              } else if (log.category == 'body') {
                catIcon = Icons.bathtub;
                catColor = const Color(0xFF6BCB9B);
                catBg = const Color(0xFFE6F5F0);
              } else if (log.category == 'workout') {
                catIcon = Icons.directions_run;
                catColor = const Color(0xFF6B9FD4);
                catBg = const Color(0xFFE8F0F8);
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFF0E0DA)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: catBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(catIcon, color: catColor, size: 16),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            log.activityName,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Every ${log.frequencyDays} days  •  Next due: ${log.nextDue}",
                            style: const TextStyle(fontSize: 10, color: Color(0xFFA89B94)),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        doneToday ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: BloomColors.primary,
                        size: 20,
                      ),
                      onPressed: () {
                        if (doneToday) return;
                        
                        final freq = log.frequencyDays;
                        final nextDueStr = DateTime.now().add(Duration(days: freq)).toIso8601String().split('T')[0];
                        
                        final updated = SelfCareLog(
                          id: log.id,
                          activityName: log.activityName,
                          category: log.category,
                          lastDone: todayStr,
                          nextDue: nextDueStr,
                          frequencyDays: freq,
                          photoUrls: log.photoUrls,
                          notes: log.notes,
                        );
                        
                        state.addOrUpdateSelfCareLog(updated);
                        state.gainXP(10);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Streak kept! Gained +10 XP! 🌟")),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Color(0xFFA89B94), size: 18),
                      onPressed: () => state.deleteSelfCareLog(log.id),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildRemindersView(BloomState state) {
    final List<Reminder> list = state.reminders;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Add Button Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Today's Agenda",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D1B14),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => AddReminderDialog(),
                );
              },
              icon: const Icon(Icons.add, size: 14),
              label: const Text("Add New"),
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        if (list.isEmpty) ...[
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 48.0),
              child: Column(
                children: [
                  Icon(Icons.checklist, size: 48, color: const Color(0xFFF0E0DA)),
                  const SizedBox(height: 14),
                  const Text(
                    "All reminders cleared!\nSchedule tasks to sync with your phases.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.6,
                      color: Color(0xFFA89B94),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ] else ...[
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            itemBuilder: (context, idx) {
              final r = list[idx];
              final iconColor = _getReminderColor(r.category);
              final iconBg = _getReminderBg(r.category);
              
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFF0E0DA)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: iconBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _mapReminderIcon(r.category),
                        color: iconColor,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 12),
                    
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              decoration: r.completed ? TextDecoration.lineThrough : null,
                              color: r.completed ? const Color(0xFFA89B94) : const Color(0xFF2D1B14),
                            ),
                          ),
                          if (r.description != null && r.description!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              r.description!,
                              style: TextStyle(
                                fontSize: 10,
                                decoration: r.completed ? TextDecoration.lineThrough : null,
                                color: const Color(0xFFA89B94),
                              ),
                            ),
                          ],
                          const SizedBox(height: 2),
                          Text(
                            "${r.repeat_interval.toUpperCase()}  •  ${r.scheduled_time.substring(0, 5)}",
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: BloomColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    IconButton(
                      icon: Icon(
                        r.completed ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: BloomColors.primary,
                        size: 20,
                      ),
                      onPressed: () => state.toggleReminder(r.id),
                    ),
                    
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFFA89B94),
                        size: 18,
                      ),
                      onPressed: () => state.deleteReminder(r.id),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  // ─── Illustrated icon mapper for product categories ───
  Widget _buildProductIllustration(String imagePath, Color accent, Color bg, {double size = 72}) {
    if (imagePath.startsWith('http') || imagePath.startsWith('https')) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.network(
            imagePath,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildFallbackIcon(imagePath, accent, bg, size),
          ),
        ),
      );
    }
    return _buildFallbackIcon(imagePath, accent, bg, size);
  }

  Widget _buildFallbackIcon(String imagePath, Color accent, Color bg, double size) {
    final iconData = _mapIcon(imagePath);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Icon(iconData, color: accent, size: size),
        ),
      ),
    );
  }

  Widget _buildSkincareShopView() {
    final filteredProducts = context.read<BloomState>().productsDb.where((p) {
      final matchesCategory = _activeCategory == 'all' || p.category == _activeCategory;
      final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                            p.brand.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                            p.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    // Category data for the grid tabs at top
    final categoryTabs = [
      {"id": "all",    "label": "All",         "icon": Icons.grid_view_rounded},
      {"id": "skin",   "label": "Skin Care",   "icon": Icons.face_retouching_natural},
      {"id": "hair",   "label": "Hair Care",   "icon": Icons.dry_cleaning},
      {"id": "period", "label": "Period Care", "icon": Icons.water_drop_rounded},
      {"id": "body",   "label": "Body & Bath", "icon": Icons.bathtub_rounded},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Pink Header Banner ──
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFC5C82), Color(0xFFFF8FAB)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Bloom Guide ✨",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          "Cycle-synced picks curated for your phase",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.88),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.22),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.auto_awesome, color: Colors.white, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Search Bar inside header
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: const TextStyle(fontSize: 13, color: Color(0xFF2D1B14)),
                  decoration: InputDecoration(
                    hintText: "Search products…",
                    hintStyle: const TextStyle(color: Color(0xFFD0C0C0), fontSize: 13),
                    prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFFFC5C82)),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 16, color: Color(0xFFA89B94)),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Horizontal Category Chips ──
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: categoryTabs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final cat = categoryTabs[i];
              final sel = _activeCategory == cat['id'];
              return GestureDetector(
                onTap: () => setState(() => _activeCategory = cat['id'] as String),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                  decoration: BoxDecoration(
                    color: sel ? const Color(0xFFFC5C82) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: sel ? const Color(0xFFFC5C82) : const Color(0xFFF0E0DA),
                      width: 1.5,
                    ),
                    boxShadow: sel ? [
                      BoxShadow(color: const Color(0xFFFC5C82).withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 3)),
                    ] : [],
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        cat['icon'] as IconData,
                        size: 16,
                        color: sel ? Colors.white : const Color(0xFF2D1B14),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        cat['label'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: sel ? Colors.white : const Color(0xFF2D1B14),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // ── Products Grid ──
        if (filteredProducts.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 56),
              child: Column(
                children: [
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE4EC),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.inventory_2_outlined, size: 32, color: Color(0xFFFC5C82)),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    "No products found",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF2D1B14)),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Try a different category or search term",
                    style: TextStyle(fontSize: 12, color: Color(0xFFA89B94)),
                  ),
                ],
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.72,
            ),
            itemCount: filteredProducts.length,
            itemBuilder: (context, idx) {
              final p = filteredProducts[idx];

              // Phase → color
              Color accent = const Color(0xFFFC5C82);
              Color bg     = const Color(0xFFFFE4EC);
              if (p.phase == 'follicular') { accent = const Color(0xFFE8834A); bg = const Color(0xFFFFF0E6); }
              else if (p.phase == 'ovulation') { accent = const Color(0xFF6BCB9B); bg = const Color(0xFFE6F5EF); }
              else if (p.phase == 'luteal') { accent = const Color(0xFFB07FD4); bg = const Color(0xFFF0E6FF); }

              return GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (ctx) => ProductDetailsDialog(product: p, ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFC5C82).withOpacity(0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Illustration Box
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                          child: _buildProductIllustration(p.imagePath, accent, bg),
                        ),
                      ),

                      // Product Info
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Brand
                            Text(
                              p.brand.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: Color(0xFFA89B94),
                              ),
                            ),
                            const SizedBox(height: 3),
                            // Name
                            Text(
                              p.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF2D1B14),
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Price row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  p.price,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: accent,
                                  ),
                                ),
                                Container(
                                  width: 28, height: 28,
                                  decoration: BoxDecoration(
                                    color: accent,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(color: accent.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2)),
                                    ],
                                  ),
                                  child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 14),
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
        const SizedBox(height: 24),
      ],
    );
  }

}

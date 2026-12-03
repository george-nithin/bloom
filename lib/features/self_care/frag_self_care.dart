import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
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
import 'widgets/sc_ui.dart';
import 'widgets/wellness_profile_section.dart';

class SelfCareTab extends StatefulWidget {
  const SelfCareTab({Key? key}) : super(key: key);

  @override
  State<SelfCareTab> createState() => _SelfCareTabState();
}

class _Segment {
  final IconData icon;
  final String label;
  const _Segment(this.icon, this.label);
}

class _SelfCareTabState extends State<SelfCareTab> {
  int _activeSegment = 0; // 0 = Wellness hub, 1 = Daily habits, 2 = Reminders

  static const List<_Segment> _segments = [
    _Segment(Icons.spa_rounded, 'Wellness hub'),
    _Segment(Icons.local_fire_department_rounded, 'Daily habits'),
    _Segment(Icons.notifications_active_rounded, 'Reminders'),
  ];

  // ─── Helpers ───────────────────────────────────────────────────────────────

  IconData _mapIcon(String name) {
    switch (name) {
      case 'spa':
        return Icons.spa_rounded;
      case 'favorite':
      case 'heart':
        return Icons.favorite_rounded;
      case 'directions_walk':
      case 'walk':
        return Icons.directions_walk_rounded;
      case 'movie':
      case 'film':
        return Icons.movie_rounded;
      case 'restaurant':
      case 'mug-hot':
        return Icons.restaurant_rounded;
      case 'soap':
        return Icons.soap_rounded;
      case 'auto_awesome':
        return Icons.auto_awesome_rounded;
      case 'face_retouching_natural':
        return Icons.face_retouching_natural_rounded;
      case 'style':
        return Icons.style_rounded;
      case 'weekend':
        return Icons.weekend_rounded;
      case 'menu_book':
        return Icons.menu_book_rounded;
      case 'phonelink_erase':
        return Icons.phonelink_erase_rounded;
      default:
        return Icons.star_rounded;
    }
  }

  IconData _mapReminderIcon(String category) {
    switch (category) {
      case 'water':
        return Icons.water_drop_rounded;
      case 'medicine':
        return Icons.medication_rounded;
      case 'self_care':
        return Icons.spa_rounded;
      case 'exercise':
        return Icons.directions_run_rounded;
      default:
        return Icons.alarm_on_rounded;
    }
  }

  String _reminderLabel(String category) {
    switch (category) {
      case 'water':
        return 'Hydration';
      case 'medicine':
        return 'Medicine';
      case 'self_care':
        return 'Self-care';
      case 'exercise':
        return 'Movement';
      default:
        return 'Reminder';
    }
  }

  ScTone _reminderTone(String category) {
    switch (category) {
      case 'water':
        return ScTone.rose;
      case 'medicine':
        return ScTone.plum;
      case 'self_care':
        return ScTone.berry;
      case 'exercise':
        return ScTone.coral;
      default:
        return ScTone.neutral;
    }
  }

  MapEntry<IconData, ScTone> _routineVisual(String category) {
    switch (category) {
      case 'face':
        return const MapEntry(
          Icons.face_retouching_natural_rounded,
          ScTone.rose,
        );
      case 'hair':
        return const MapEntry(Icons.spa_rounded, ScTone.coral);
      case 'nail':
        return const MapEntry(Icons.brush_rounded, ScTone.plum);
      case 'body':
        return const MapEntry(Icons.bathtub_rounded, ScTone.berry);
      case 'workout':
        return const MapEntry(Icons.directions_run_rounded, ScTone.rose);
      default:
        return const MapEntry(Icons.star_rounded, ScTone.rose);
    }
  }

  String _cap(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1).toLowerCase()}';

  bool _isHabitDone(BloomState state, String id, String todayStr) =>
      state.sc[id]?.contains(todayStr) ?? false;

  void _showXpSnack() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ScColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Row(
          children: [
            const Icon(
              Icons.local_fire_department_rounded,
              color: ScColors.roseSoft,
              size: 18,
            ),
            const SizedBox(width: 10),
            Text('Streak kept! +10 XP', style: scText(13, color: Colors.white)),
          ],
        ),
      ),
    );
  }

  // ─── Shell ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();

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
          _buildSegmentedControl(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 24),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: KeyedSubtree(
                  key: ValueKey<int>(_activeSegment),
                  child: activeView,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedControl() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: ScColors.petal,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ScColors.line),
      ),
      child: Row(
        children: List.generate(_segments.length, (i) {
          final seg = _segments[i];
          final selected = _activeSegment == i;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _activeSegment = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  vertical: 11,
                  horizontal: 6,
                ),
                decoration: BoxDecoration(
                  gradient: selected ? ScGradients.rose : null,
                  borderRadius: BorderRadius.circular(17),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: ScColors.rose.withValues(alpha: 0.28),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      seg.icon,
                      size: 16,
                      color: selected ? Colors.white : ScColors.inkSoft,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        seg.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: scText(
                          11.5,
                          weight: selected ? FontWeight.w800 : FontWeight.w600,
                          color: selected ? Colors.white : ScColors.inkSoft,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ─── Navigation ────────────────────────────────────────────────────────────

  void _openToolkitTarget(BloomState state, SelfCareToolkitTarget target) {
    switch (target) {
      case SelfCareToolkitTarget.hydration:
        final hydration = state.hydrationState;
        if (hydration != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  HydrationDashboardScreen(hydrationState: hydration),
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

  void _openDiary() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          backgroundColor: ScColors.mist,
          appBar: AppBar(
            backgroundColor: ScColors.mist,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: ScColors.ink),
              onPressed: () => Navigator.pop(ctx),
            ),
            title: Text('My diary', style: scText(18, weight: FontWeight.w800)),
          ),
          body: JournalTab(),
        ),
      ),
    );
  }

  // ─── Wellness hub ──────────────────────────────────────────────────────────

  Widget _buildSelfCareHubView(BloomState state) {
    final hydration = state.hydrationState;
    final intakeMl = hydration?.today.actualConsumedMl ?? 0;
    final goalMl = hydration?.today.personalGoalMl ?? 2000;
    final hydrationPct = (hydration?.today.completionPercentage ?? 0.0)
        .clamp(0.0, 1.0)
        .toDouble();
    final journalCount = state.journal.length;
    final moodCount = state.moods.length;
    final activeReminders = state.reminders.where((r) => r.is_active).length;
    final recommended = WellnessInsightEngine.recommendedTools(
      state.wellnessProfile,
      isPregnant: state.isPregnant,
      tryingToConceive: state.tryingToConceive,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WellnessProfileSection(
          state: state,
          onOpenTool: (target) => _openToolkitTarget(state, target),
        ),

        _buildHydrationCard(
          intakeMl: intakeMl,
          goalMl: goalMl,
          pct: hydrationPct,
          recommended: recommended.contains(SelfCareToolkitTarget.hydration),
          onTap: () =>
              _openToolkitTarget(state, SelfCareToolkitTarget.hydration),
        ),
        const SizedBox(height: 22),

        const ScSectionHeader(
          icon: Icons.grid_view_rounded,
          title: 'Your toolkit',
        ),
        const SizedBox(height: 12),

        // Staggered two-column layout: mirrored heights so both columns end level.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  _toolTile(
                    height: 190,
                    icon: Icons.self_improvement_rounded,
                    title: 'Yoga & flow',
                    subtitle: 'Phase-synced stretches',
                    surface: ScSurface.rose,
                    radius: ScRadius.leaf,
                    recommended: recommended.contains(
                      SelfCareToolkitTarget.yoga,
                    ),
                    onTap: () =>
                        _openToolkitTarget(state, SelfCareToolkitTarget.yoga),
                  ),
                  const SizedBox(height: 12),
                  _toolTile(
                    height: 136,
                    icon: Icons.mood_rounded,
                    title: 'Mood check-in',
                    subtitle: moodCount == 0
                        ? 'Log how you feel'
                        : '$moodCount check-ins logged',
                    surface: ScSurface.blush,
                    radius: ScRadius.softAlt,
                    recommended: recommended.contains(
                      SelfCareToolkitTarget.mood,
                    ),
                    onTap: () =>
                        _openToolkitTarget(state, SelfCareToolkitTarget.mood),
                  ),
                  const SizedBox(height: 12),
                  _toolTile(
                    height: 150,
                    icon: Icons.fact_check_rounded,
                    title: 'Self-assessments',
                    subtitle: 'PCOS, PMDD & wellness',
                    surface: ScSurface.white,
                    radius: ScRadius.leafAlt,
                    recommended: recommended.contains(
                      SelfCareToolkitTarget.assessments,
                    ),
                    onTap: () => _openToolkitTarget(
                      state,
                      SelfCareToolkitTarget.assessments,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                children: [
                  _toolTile(
                    height: 136,
                    icon: Icons.air_rounded,
                    title: 'Guided breathing',
                    subtitle: 'Calm mind & stress',
                    surface: ScSurface.white,
                    radius: ScRadius.leafAlt,
                    recommended: recommended.contains(
                      SelfCareToolkitTarget.breathing,
                    ),
                    onTap: () => _openToolkitTarget(
                      state,
                      SelfCareToolkitTarget.breathing,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _toolTile(
                    height: 190,
                    icon: Icons.menu_book_rounded,
                    title: 'My diary',
                    subtitle: journalCount == 0
                        ? 'Write a reflection'
                        : '$journalCount entries saved',
                    surface: ScSurface.plum,
                    radius: ScRadius.soft,
                    onTap: _openDiary,
                  ),
                  const SizedBox(height: 12),
                  _toolTile(
                    height: 150,
                    icon: Icons.notifications_active_rounded,
                    title: 'Self-care alerts',
                    subtitle: '$activeReminders active reminders',
                    surface: ScSurface.coral,
                    radius: ScRadius.leaf,
                    recommended: recommended.contains(
                      SelfCareToolkitTarget.reminders,
                    ),
                    onTap: () => _openToolkitTarget(
                      state,
                      SelfCareToolkitTarget.reminders,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        if (!state.isPregnant) ...[
          const SizedBox(height: 24),
          const IrregularCycleCard(),
          const SizedBox(height: 16),
          const EventAnalysisCard(),
        ],
        const SizedBox(height: 24),
        const HealthAssessmentsSection(),
      ],
    );
  }

  Widget _buildHydrationCard({
    required int intakeMl,
    required int goalMl,
    required double pct,
    required bool recommended,
    required VoidCallback onTap,
  }) {
    const drops = 8;
    final filled = (pct * drops).floor();

    return ScCard(
      surface: ScSurface.rose,
      radius: ScRadius.leaf,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      watermark: Icons.water_drop_rounded,
      watermarkAlignment: Alignment.bottomRight,
      watermarkShift: const Offset(30, 34),
      watermarkSize: 150,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ScPill(
                label: 'Hydration',
                icon: Icons.water_drop_rounded,
                background: Color(0x2EFFFFFF),
                foreground: Colors.white,
              ),
              if (recommended) ...[
                const SizedBox(width: 8),
                const ScPill(
                  label: 'For you',
                  icon: Icons.auto_awesome_rounded,
                  background: Colors.white,
                  foreground: ScColors.rose,
                  fontSize: 10,
                ),
              ],
              const Spacer(),
              const Icon(Icons.chevron_right_rounded, color: Colors.white),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$intakeMl',
                            style: scText(
                              38,
                              weight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.05,
                            ),
                          ),
                          TextSpan(
                            text: '  of $goalMl ml',
                            style: scText(
                              13,
                              weight: FontWeight.w600,
                              color: const Color(0xE6FFFFFF),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'consumed today',
                      style: scText(
                        12,
                        weight: FontWeight.w500,
                        color: const Color(0xD9FFFFFF),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 72,
                height: 72,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 72,
                      height: 72,
                      child: CircularProgressIndicator(
                        value: pct,
                        strokeWidth: 7,
                        backgroundColor: const Color(0x38FFFFFF),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      '${(pct * 100).round()}%',
                      style: scText(
                        15,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(drops, (i) {
              final on = i < filled;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Icon(
                  on ? Icons.water_drop_rounded : Icons.water_drop_outlined,
                  size: 18,
                  color: on ? Colors.white : const Color(0x8CFFFFFF),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _toolTile({
    required double height,
    required IconData icon,
    required String title,
    required String subtitle,
    required ScSurface surface,
    required BorderRadius radius,
    required VoidCallback onTap,
    bool recommended = false,
  }) {
    final tall = height >= 170;
    return ScCard(
      surface: surface,
      radius: radius,
      height: height,
      padding: const EdgeInsets.all(14),
      watermark: icon,
      watermarkSize: tall ? 120 : 84,
      watermarkShift: const Offset(24, 24),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ScIconBadge(
                icon: icon,
                size: 40,
                background: surface.chipBg,
                foreground: surface.chipFg,
              ),
              const Spacer(),
              if (recommended)
                ScPill(
                  label: 'For you',
                  icon: Icons.auto_awesome_rounded,
                  background: surface.chipBg,
                  foreground: surface.chipFg,
                  fontSize: 10,
                ),
            ],
          ),
          const Spacer(),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: scText(
              15.5,
              weight: FontWeight.w800,
              color: surface.fg,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: scText(
              11.5,
              weight: FontWeight.w500,
              color: surface.sub,
              height: 1.25,
            ),
          ),
          if (tall) ...[
            const SizedBox(height: 12),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: surface.chipBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: surface.chipFg,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Daily habits ──────────────────────────────────────────────────────────

  Widget _buildHabitsView(BloomState state) {
    final todayStr = DateTime.now().toIso8601String().split('T')[0];

    int doneHabits = 0;
    for (final habit in CARE_HABITS) {
      if (_isHabitDone(state, habit.id, todayStr)) doneHabits++;
    }

    final completedRoutines = state.selfCareLogs
        .where((s) => s.lastDone == todayStr)
        .length;
    final completedTotal = doneHabits + completedRoutines;
    final grandTotal = CARE_HABITS.length + state.selfCareLogs.length;
    final ratio = grandTotal > 0 ? completedTotal / grandTotal : 0.0;
    final pct = (ratio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ScCard(
          surface: ScSurface.rose,
          radius: ScRadius.leaf,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
          watermark: Icons.local_fire_department_rounded,
          watermarkAlignment: Alignment.topRight,
          watermarkShift: const Offset(26, -30),
          watermarkSize: 140,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScPill(
                label: 'Today',
                icon: Icons.today_rounded,
                background: Color(0x2EFFFFFF),
                foreground: Colors.white,
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$pct',
                    style: scText(
                      48,
                      weight: FontWeight.w800,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6, left: 2),
                    child: Text(
                      '%',
                      style: scText(
                        20,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '$completedTotal of $grandTotal self-care items done',
                style: scText(
                  12.5,
                  weight: FontWeight.w500,
                  color: const Color(0xE6FFFFFF),
                ),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  backgroundColor: const Color(0x38FFFFFF),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        const ScSectionHeader(
          icon: Icons.checklist_rounded,
          title: 'Daily trackers',
        ),
        const SizedBox(height: 12),

        AnimationLimiter(
          child: ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: CARE_HABITS.length,
            itemBuilder: (context, idx) {
              final c = CARE_HABITS[idx];
              return AnimationConfiguration.staggeredList(
                position: idx,
                duration: const Duration(milliseconds: 350),
                child: SlideAnimation(
                  verticalOffset: 30.0,
                  child: FadeInAnimation(
                    child: _buildHabitTile(
                      state: state,
                      idx: idx,
                      id: c.id,
                      name: c.name,
                      freq: c.freq,
                      iconName: c.icon,
                      done: _isHabitDone(state, c.id, todayStr),
                      streak: state.getHabitStreak(c.id),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 22),

        Row(
          children: [
            const Expanded(
              child: ScSectionHeader(
                icon: Icons.event_repeat_rounded,
                title: 'My routines',
              ),
            ),
            GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => AddSelfCareDialog(),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: ScGradients.rose,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Add routine',
                      style: scText(
                        11.5,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (state.selfCareLogs.isEmpty)
          const ScCard(
            surface: ScSurface.blush,
            radius: ScRadius.leafAlt,
            padding: EdgeInsets.zero,
            child: ScEmptyState(
              icon: Icons.spa_rounded,
              title: 'No routines yet',
              message: 'Add a routine to start building streaks and earn XP.',
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.selfCareLogs.length,
            itemBuilder: (context, idx) => _buildRoutineTile(
              state,
              state.selfCareLogs[idx],
              idx,
              todayStr,
            ),
          ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildHabitTile({
    required BloomState state,
    required int idx,
    required String id,
    required String name,
    required String freq,
    required String iconName,
    required bool done,
    required int streak,
  }) {
    final tone = ScTone.at(idx);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: done ? ScColors.petal : Colors.white,
        borderRadius: idx.isEven ? ScRadius.tileA : ScRadius.tileB,
        border: Border.all(
          color: done ? ScColors.rose.withValues(alpha: 0.35) : ScColors.line,
        ),
      ),
      child: Row(
        children: [
          ScIconBadge(
            icon: _mapIcon(iconName),
            size: 46,
            background: tone.bg,
            foreground: tone.fg,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: scText(14, weight: FontWeight.w800)),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      freq,
                      style: scText(
                        11,
                        weight: FontWeight.w500,
                        color: ScColors.inkSoft,
                      ),
                    ),
                    if (streak > 0)
                      ScPill(
                        label: '$streak-day streak',
                        icon: Icons.local_fire_department_rounded,
                        fontSize: 10,
                      ),
                  ],
                ),
              ],
            ),
          ),
          ScCheckDot(done: done, onTap: () => state.toggleHabit(id)),
        ],
      ),
    );
  }

  Widget _buildRoutineTile(
    BloomState state,
    SelfCareLog log,
    int idx,
    String todayStr,
  ) {
    final doneToday = log.lastDone == todayStr;
    final visual = _routineVisual(log.category);
    final tone = visual.value;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      decoration: BoxDecoration(
        color: doneToday ? ScColors.petal : Colors.white,
        borderRadius: idx.isEven ? ScRadius.tileB : ScRadius.tileA,
        border: Border.all(
          color: doneToday
              ? ScColors.rose.withValues(alpha: 0.35)
              : ScColors.line,
        ),
      ),
      child: Row(
        children: [
          ScIconBadge(
            icon: visual.key,
            size: 44,
            background: tone.bg,
            foreground: tone.fg,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.activityName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: scText(14, weight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    ScPill(
                      label: 'Every ${log.frequencyDays} days',
                      icon: Icons.repeat_rounded,
                      background: tone.bg,
                      foreground: tone.fg,
                      fontSize: 10,
                    ),
                    ScPill(
                      label: 'Due ${log.nextDue}',
                      icon: Icons.event_rounded,
                      background: ScColors.petal,
                      foreground: ScColors.inkSoft,
                      fontSize: 10,
                    ),
                  ],
                ),
              ],
            ),
          ),
          ScCheckDot(
            done: doneToday,
            onTap: () {
              if (doneToday) return;
              final freq = log.frequencyDays;
              final nextDueStr = DateTime.now()
                  .add(Duration(days: freq))
                  .toIso8601String()
                  .split('T')[0];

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
              _showXpSnack();
            },
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: ScColors.inkSoft,
              size: 20,
            ),
            onPressed: () => state.deleteSelfCareLog(log.id),
          ),
        ],
      ),
    );
  }

  // ─── Reminders ─────────────────────────────────────────────────────────────

  Widget _buildRemindersView(BloomState state) {
    final List<Reminder> list = state.reminders;
    final openCount = list.where((r) => !r.completed).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ScCard(
          surface: ScSurface.blush,
          radius: ScRadius.leafAlt,
          padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
          watermark: Icons.notifications_active_rounded,
          watermarkAlignment: Alignment.centerRight,
          watermarkShift: const Offset(24, 0),
          watermarkSize: 120,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Today's agenda",
                      style: scText(19, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      list.isEmpty
                          ? 'Nothing scheduled'
                          : '$openCount of ${list.length} still to do',
                      style: scText(
                        12,
                        weight: FontWeight.w500,
                        color: ScColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => AddReminderDialog(),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: ScGradients.rose,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: ScColors.rose.withValues(alpha: 0.28),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.add_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Add new',
                        style: scText(
                          12.5,
                          weight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (list.isEmpty)
          const ScEmptyState(
            icon: Icons.checklist_rounded,
            title: 'All reminders cleared',
            message:
                'Schedule a reminder to sync tasks with your cycle phases.',
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            itemBuilder: (context, idx) =>
                _buildReminderTile(state, list[idx], idx),
          ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildReminderTile(BloomState state, Reminder r, int idx) {
    final tone = _reminderTone(r.category);
    final done = r.completed;
    final hasDescription = r.description != null && r.description!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: idx.isEven ? ScRadius.tileA : ScRadius.tileB,
        border: Border.all(color: ScColors.line),
      ),
      child: ClipRRect(
        borderRadius: idx.isEven ? ScRadius.tileA : ScRadius.tileB,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Time block
              Container(
                width: 70,
                color: done ? ScTone.neutral.bg : tone.bg,
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _mapReminderIcon(r.category),
                      size: 20,
                      color: done ? ScTone.neutral.fg : tone.fg,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      r.scheduled_time.substring(0, 5),
                      style: scText(
                        14,
                        weight: FontWeight.w800,
                        color: done ? ScTone.neutral.fg : tone.fg,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        r.title,
                        style:
                            scText(
                              14,
                              weight: FontWeight.w800,
                              color: done ? ScColors.inkSoft : ScColors.ink,
                            ).copyWith(
                              decoration: done
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                      ),
                      if (hasDescription) ...[
                        const SizedBox(height: 2),
                        Text(
                          r.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: scText(
                            11.5,
                            weight: FontWeight.w500,
                            color: ScColors.inkSoft,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          ScPill(
                            label: _reminderLabel(r.category),
                            background: tone.bg,
                            foreground: tone.fg,
                            fontSize: 10,
                          ),
                          ScPill(
                            label: _cap(r.repeat_interval),
                            icon: Icons.repeat_rounded,
                            background: ScColors.petal,
                            foreground: ScColors.inkSoft,
                            fontSize: 10,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScCheckDot(
                    done: done,
                    onTap: () => state.toggleReminder(r.id),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: ScColors.inkSoft,
                      size: 20,
                    ),
                    onPressed: () => state.deleteReminder(r.id),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

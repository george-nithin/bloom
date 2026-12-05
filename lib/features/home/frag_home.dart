import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/cycle.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../utils/fertility_utils.dart';
import '../cycle/act_cycle_insights.dart';
import '../cycle/act_mood_checkin.dart';
import '../yoga/act_yoga_home.dart';
import '../guides/act_article_view.dart';
import '../guides/act_article_list.dart';
import '../cycle/act_phase_intro.dart';
import '../../services/analytics_service.dart';
import '../postpartum/act_postpartum_hub.dart';
import 'components/hero_header.dart';
import 'components/bloom_impact_comparison_card.dart';
import 'components/daily_stories_section.dart';
import 'components/home_quick_actions_row.dart';
import 'components/pregnancy_home_section.dart';
import 'components/postpartum_hero_header.dart';
import 'components/cycle_phases_row.dart';
import 'components/partner_status_widget.dart';
import '../cycle/act_conception_prep.dart';
import '../cycle/act_conception_tips.dart';
import 'sessions/postpartum_session_card.dart';
import 'sessions/daily_check_in.dart';
import 'package:bloom/features/widgets/yoga_widget.dart';
import '../../intelligence/health_intelligence_service.dart';
import '../../intelligence/models/health_data_snapshot.dart';
import '../cycle/act_fertility_chances.dart';
import '../cycle/dialogs/confirmation_dialog.dart';
import '../cycle/dialogs/log_period_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

const List<String> _monthAbbr = [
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

String _fmtDate(DateTime d) => '${d.day} ${_monthAbbr[d.month - 1]}';

class HomeTab extends StatefulWidget {
  final Function(int) onTabSelect;

  const HomeTab({Key? key, required this.onTabSelect}) : super(key: key);

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  bool _periodConfirmationDismissed = false;
  String _todayKey = '';

  @override
  void initState() {
    super.initState();
    _todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _loadPromptDismissState();
  }

  Future<void> _loadPromptDismissState() async {
    final prefs = await SharedPreferences.getInstance();
    final confDismissed = prefs.getString('period_confirmation_dismissed_date');
    if (mounted && confDismissed == _todayKey) {
      setState(() => _periodConfirmationDismissed = true);
    }
  }

  Future<void> _dismissPeriodConfirmation() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('period_confirmation_dismissed_date', _todayKey);
    if (mounted) setState(() => _periodConfirmationDismissed = true);
  }

  bool _shouldShowPeriodConfirmation(BloomState state, Cycle? activePeriod) {
    if (_periodConfirmationDismissed) return false;
    if (state.isPregnant || state.isPostpartum) return false;
    if (activePeriod != null) return false;
    final next = state.getNextPredictedPeriodDate();
    if (next == null) return false;
    final today = DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);
    final nextNorm = DateTime(next.year, next.month, next.day);
    final diff = nextNorm.difference(todayNorm).inDays;
    return diff >= 0 && diff <= 2;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    Cycle? activePeriod;
    final todayDateStr = DateTime.now().toIso8601String().split('T')[0];
    for (var p in state.cycles) {
      if (p.endDate == null ||
          (p.startDate.compareTo(todayDateStr) <= 0 &&
              (p.endDate ?? '').compareTo(todayDateStr) >= 0)) {
        activePeriod = p;
        break;
      }
    }

    final ci = FertilityUtils.predictForDate(
      date: DateTime.now(),
      state: state,
    );

    final snapshot = HealthDataSnapshot.fromBloomState(state);
    final intelligenceService = HealthIntelligenceService.fromSnapshot(
      snapshot,
    );

    // ── Shared cycle-date math, used by both the hero header and the
    // phase cards below, so both reflect the exact same phase windows. ──
    DateTime cycleStart;
    if (activePeriod != null) {
      cycleStart = DateTime.parse(activePeriod.startDate);
    } else if (state.cycles.isEmpty) {
      cycleStart = DateTime.now();
    } else {
      final lastRealStart = DateTime.parse(state.cycles.first.startDate);
      final daysSince = DateTime.now().difference(lastRealStart).inDays;
      final len = state.cyLen > 0 ? state.cyLen : 28;
      if (daysSince >= len) {
        cycleStart = lastRealStart.add(
          Duration(days: (daysSince ~/ len) * len),
        );
      } else {
        cycleStart = lastRealStart;
      }
    }

    final menstruationStart = cycleStart;
    final menstruationEnd = cycleStart.add(Duration(days: state.pLen - 1));
    final ovulationStart = cycleStart.add(const Duration(days: 13));
    final ovulationEnd = cycleStart.add(const Duration(days: 14));
    final follicularStart = menstruationEnd.add(const Duration(days: 1));
    final follicularEnd = ovulationStart.subtract(const Duration(days: 1));
    final lutealStart = ovulationEnd.add(const Duration(days: 1));
    final lutealEnd = cycleStart.add(Duration(days: state.cyLen - 1));

    final today = DateTime.now();
    bool inRange(DateTime s, DateTime e) =>
        !today.isBefore(DateTime(s.year, s.month, s.day)) &&
        !today.isAfter(DateTime(e.year, e.month, e.day));

    final menstruationActive =
        activePeriod != null || inRange(menstruationStart, menstruationEnd);
    final follicularActive =
        !menstruationActive && inRange(follicularStart, follicularEnd);
    final ovulationActive = inRange(ovulationStart, ovulationEnd);
    final lutealActive = inRange(lutealStart, lutealEnd);

    final cycleDayNumber = today.difference(cycleStart).inDays + 1;
    final nextPeriodStart = cycleStart.add(Duration(days: state.cyLen));
    final daysUntilPeriod = nextPeriodStart.difference(today).inDays;

    String phaseLabel;
    if (menstruationActive) {
      phaseLabel = "MENSTRUAL PHASE";
    } else if (follicularActive) {
      phaseLabel = "FOLLICULAR PHASE";
    } else if (ovulationActive) {
      phaseLabel = "OVULATION PHASE";
    } else if (lutealActive) {
      final lutealMidpoint = lutealStart.add(
        Duration(days: lutealEnd.difference(lutealStart).inDays ~/ 2),
      );
      phaseLabel = today.isBefore(lutealMidpoint)
          ? "EARLY LUTEAL PHASE"
          : "LATE LUTEAL PHASE";
    } else {
      phaseLabel = "${ci.status.name.toUpperCase()} PHASE";
    }

    String phaseDateRange = "";
    if (menstruationActive) {
      phaseDateRange =
          "${_fmtDate(menstruationStart)} - ${_fmtDate(menstruationEnd)}";
    } else if (follicularActive) {
      phaseDateRange =
          "${_fmtDate(follicularStart)} - ${_fmtDate(follicularEnd)}";
    } else if (ovulationActive) {
      phaseDateRange =
          "${_fmtDate(ovulationStart)} - ${_fmtDate(ovulationEnd)}";
    } else if (lutealActive) {
      phaseDateRange = "${_fmtDate(lutealStart)} - ${_fmtDate(lutealEnd)}";
    }

    String pregnancyChanceLabel;
    if (ovulationActive) {
      pregnancyChanceLabel = "High chance of pregnancy";
    } else if (follicularActive &&
        ovulationStart.difference(today).inDays <= 3) {
      pregnancyChanceLabel = "Moderate chance of pregnancy";
    } else {
      pregnancyChanceLabel = "Low chance of pregnancy";
    }

    String phaseDescription;
    if (menstruationActive) {
      phaseDescription = "Time to rest and reflect.";
    } else if (follicularActive) {
      phaseDescription = "Energy levels are rising.";
    } else if (ovulationActive) {
      phaseDescription = "Peak fertility and energy.";
    } else if (lutealActive) {
      phaseDescription = "Winding down, focus on self-care.";
    } else {
      phaseDescription = "Track your daily symptoms.";
    }

    final todayStr = DateFormat('yyyy-MM-dd').format(today);
    final todayMoods = state.moods.where(
      (m) => m.date.split('T')[0] == todayStr,
    );
    final String? selectedMood = todayMoods.isNotEmpty
        ? todayMoods.first.mood
        : null;

    void _navigateWithIntro(
      Widget targetScreen,
      String pName,
      String daysLeftText,
    ) {
      if (state.shouldShowPhaseIntro) {
        state.markPhaseIntroShown();

        String symptoms = "None Logged";
        String mood = "Calm";

        final todayStr = DateTime.now().toIso8601String().split('T')[0];
        final todayLogs = state.dailyLogs.values.where(
          (l) => l.date.split('T')[0] == todayStr,
        );
        if (todayLogs.isNotEmpty && todayLogs.first.symptoms.isNotEmpty) {
          symptoms = todayLogs.first.symptoms.first;
        }
        final todayMoods = state.moods.where(
          (m) => m.date.split('T')[0] == todayStr,
        );
        if (todayMoods.isNotEmpty) mood = todayMoods.first.mood;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PhaseIntroScreen(
              nextScreen: targetScreen,
              phaseName: pName,
              daysLeftText: daysLeftText,
              symptomsText: symptoms,
              moodText: mood,
            ),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => targetScreen),
        );
      }
    }

    String _getGreeting() {
      final hour = DateTime.now().hour;
      if (hour < 12) return "Morning";
      if (hour < 17) return "Afternoon";
      return "Evening";
    }

    final publishedArticles = state.articles
        .where((a) => a.isPublished)
        .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.only(top: 0, bottom: 24),
        children: [
          // ── Top Session: Mode-specific hero header ──
          if (state.isPregnant) ...[
            PregnancyHomeSection(),
          ] else if (state.isPostpartum) ...[
            PostpartumHeroHeader(
              onTap: () {
                AnalyticsService.logEvent(eventType: 'open_postpartum_hub');
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        PostpartumHubScreen(onTabSelect: widget.onTabSelect),
                  ),
                );
              },
            ),
          ] else ...[
            HeroHeader(
              userInitials: _initialsFor(state),
              userName: state.name.isNotEmpty ? state.name : null,
              phaseLabel: phaseLabel,
              daysUntilPeriod: daysUntilPeriod,
              cycleDayNumber: cycleDayNumber,
              pregnancyChanceLabel: pregnancyChanceLabel,
              daysUntilOvulation: ovulationStart.difference(today).inDays,
              phaseDescription: phaseDescription,
              tryingToConceive: state.tryingToConceive,
              onPhaseTap: () {
                _navigateWithIntro(
                  CycleInsightsScreen(
                    dayNumber: cycleDayNumber,
                    phase: phaseLabel,
                    phaseDateRange: phaseDateRange,
                    pregnancyChanceLabel: pregnancyChanceLabel,
                  ),
                  phaseLabel,
                  daysUntilPeriod == 0
                      ? "Period Today"
                      : "$daysUntilPeriod Days Left",
                );
              },
            ),
            const SizedBox(height: 20),

            // ── Integrated Period Confirmation Card ──
            if (_shouldShowPeriodConfirmation(state, activePeriod)) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: PeriodConfirmationCard(
                  onDismiss: _dismissPeriodConfirmation,
                  onConfirm: () {
                    showLogPeriodDialog(context, state, () {});
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Cycle Phases question strip (only shown in cycle tracking mode)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Text(
                    "Your Cycle Phases",
                    style: GoogleFonts.roboto(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D1B14),
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(width: 6),
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [
                        BloomColors.primary,
                        Color(0xFF8C5CF2),
                        Color(0xFF4FA8E8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ).createShader(bounds),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 19,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Compact Horizontal Question Strip
            CyclePhasesRow(
              today: today,
              cycleStart: cycleStart,
              menstruationStart: menstruationStart,
              follicularStart: follicularStart,
              ovulationStart: ovulationStart,
              lutealStart: lutealStart,
              menstruationActive: menstruationActive,
              follicularActive: follicularActive,
              ovulationActive: ovulationActive,
              lutealActive: lutealActive,
              daysUntilPeriod: daysUntilPeriod,
              onNavigateWithIntro: _navigateWithIntro,
            ),
          ],
          const SizedBox(height: 18),

          // Quick-log actions row (Log period, Symptoms, Sex, Test) — hidden in pregnancy mode
          if (!state.isPregnant) ...[
            const HomeQuickActionsRow(),
            const SizedBox(height: 22),
          ],

          // Daily Stories strip (synced from Calendar)
          const DailyStoriesSection(),
          const SizedBox(height: 20),

          // Cycle Phases section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              "Your Mind & Body",
              style: GoogleFonts.roboto(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D1B14),
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Greeting Header + Workout Card Row ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: MorningMoodHeader(
                    greeting: _getGreeting(),
                    selectedMood: selectedMood,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MoodCheckinScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (state.isPostpartum) {
                        return SizedBox(
                          height: 190,
                          child: PostpartumSessionCard(
                            onTap: () {
                              AnalyticsService.logEvent(
                                eventType: 'open_postpartum_hub',
                              );
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PostpartumHubScreen(
                                    onTabSelect: widget.onTabSelect,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      } else {
                        return WorkoutPlanCard(
                          onTap: () {
                            AnalyticsService.logEvent(
                              eventType: 'open_yoga_home',
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => YogaHomeScreen(),
                              ),
                            );
                          },
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Partner sharing status card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: PartnerStatusWidget(),
          ),

          // ── Trying-to-Conceive guide cards (cycle mode only) ──────────
          if (state.tryingToConceive &&
              !state.isPregnant &&
              !state.isPostpartum) ...[
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ConceptionReadyCard(),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ConceptionTipsCard(),
            ),
          ],

          const SizedBox(height: 22),

          // Bloom Impact Comparison Card at the bottom of the homepage
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: BloomImpactComparisonCard(
              isPregnant: state.isPregnant,
              tryingToConceive: state.tryingToConceive,
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  String _initialsFor(BloomState state) {
    // Falls back to a friendly placeholder if there's no name on the user yet.
    try {
      final dynamic user = state.currentUser;
      final String? name = user?.userMetadata?['name'] ?? user?.email;
      if (name == null || name.isEmpty) return "B";
      final parts = name.trim().split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        return (parts[0][0] + parts[1][0]).toUpperCase();
      }
      return name.substring(0, name.length.clamp(0, 2)).toUpperCase();
    } catch (_) {
      return "B";
    }
  }
}

Widget _articleCardPlaceholder() {
  return Container(
    height: 110,
    width: double.infinity,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFFFF7E98), Color(0xFFB07FD4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: const Center(
      child: Icon(Icons.article_outlined, color: Colors.white, size: 32),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────
// HERO HEADER — "Today" script title + big "Period in N days" card
// with a horizontally scrolling row of superpower/insight pills that
// peek out from the bottom edge of the gradient card.
// ─────────────────────────────────────────────────────────────────

// A single insight/superpower chip. When [label] is null it renders as a
// compact circular icon badge; when provided, it expands into a labeled
// pill card — matching the mixed row of shapes in the reference design.

// ─────────────────────────────────────────────────────────────────
// PHASE CARD — cycle phase with date, subtle idle animation
// ─────────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────────
// PETAL FLOWER — decorative translucent watermark graphic
// ─────────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────────
// PARTNER PROMO CARD — placeholder UI only, not wired to a real
// partner-sharing feature yet.
// ─────────────────────────────────────────────────────────────────

// A simple plush-toy-style blob mascot built from primitives, echoing the
// squishy character illustration in the reference design.

// ─────────────────────────────────────────────────────────────────
// DAILY CARDIO CARD — placeholder UI, no real workout data model yet.
// ─────────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────────
// MOOD BLOB ICON — cute sticker-style faces for the Daily Check-in
// card, matching the "how are you feeling today" mood picker.
// ─────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/cycle.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../utils/fertility_utils.dart';
import '../cycle/act_cycle_insights.dart';
import '../cycle/act_mood_checkin.dart';
import '../pregnancy/act_pregnancy_hub.dart';
import '../yoga/act_yoga_home.dart';
import '../guides/act_article_view.dart';
import '../guides/act_article_list.dart';
import '../cycle/act_phase_intro.dart';
import '../../services/analytics_service.dart';
import '../postpartum/act_postpartum_hub.dart';
import 'components/hero_header.dart';
import 'components/cycle_phases_row.dart';
import 'components/partner_status_widget.dart';
import 'sessions/pregnancy_session_card.dart';
import 'sessions/postpartum_session_card.dart';
import 'sessions/daily_check_in.dart';
import 'package:bloom/features/widgets/yoga_widget.dart';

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

class HomeTab extends StatelessWidget {
  final BloomState state;
  final Function(int) onTabSelect;

  const HomeTab({Key? key, required this.state, required this.onTabSelect})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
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
      cycles: state.cycles,
      averageCycleLength: state.cyLen,
      averagePeriodLength: state.pLen,
      isLoggedPeriodDay: activePeriod != null,
    );

    // ── Shared cycle-date math, used by both the hero header and the
    // phase cards below, so both reflect the exact same phase windows. ──
    final DateTime cycleStart = activePeriod != null
        ? DateTime.parse(activePeriod.startDate)
        : (state.cycles.isEmpty
              ? DateTime.now()
              : DateTime.parse(state.cycles.first.startDate));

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

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.only(top: 0, bottom: 24),
        children: [
          // ── Header + hero "Period in N days" card ──
          HeroHeader(
            userInitials: _initialsFor(state),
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
                  state: state,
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
          const SizedBox(height: 44),

          // // Decorative Separator
          // Padding(
          //   padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          //   child: Row(
          //     children: [
          //       Expanded(
          //         child: Container(
          //           height: 2,
          //           decoration: BoxDecoration(
          //             gradient: LinearGradient(
          //               colors: [
          //                 BloomColors.primary.withValues(alpha: 0.0),
          //                 BloomColors.primary.withValues(alpha: 0.5),
          //               ],
          //             ),
          //             borderRadius: BorderRadius.circular(2),
          //           ),
          //         ),
          //       ),
          //       Padding(
          //         padding: const EdgeInsets.symmetric(horizontal: 12),
          //         child: Icon(
          //           Icons.favorite_rounded,
          //           size: 16,
          //           color: BloomColors.primary,
          //         ),
          //       ),
          //       Expanded(
          //         child: Container(
          //           height: 2,
          //           decoration: BoxDecoration(
          //             gradient: LinearGradient(
          //               colors: [
          //                 BloomColors.primary.withValues(alpha: 0.5),
          //                 BloomColors.primary.withValues(alpha: 0.0),
          //               ],
          //             ),
          //             borderRadius: BorderRadius.circular(2),
          //           ),
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
          // const SizedBox(height: 24),

          // Cycle Phases section (always visible)
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                "Your Cycle Phases",
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D1B14),
                  letterSpacing: -0.5,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Horizontal Phase Cards
            CyclePhasesRow(
              state: state,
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
            const SizedBox(height: 30),

          // Decorative Separator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          BloomColors.primary.withValues(alpha: 0.0),
                          BloomColors.primary.withValues(alpha: 0.5),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(
                    Icons.favorite_rounded,
                    size: 16,
                    color: BloomColors.primary,
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          BloomColors.primary.withValues(alpha: 0.5),
                          BloomColors.primary.withValues(alpha: 0.0),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Cycle Phases section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              "Your Mind & Body",
              style: GoogleFonts.inter(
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
                          builder: (context) => MoodCheckinScreen(state: state),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (state.isPregnant) {
                        return SizedBox(
                          height: 300,
                          child: PregnancySessionCard(
                            isPregnant: state.isPregnant,
                            startDate: state.pregnancyStartDate,
                            onTap: () {
                              AnalyticsService.logEvent(
                                eventType: 'open_pregnancy_hub',
                              );
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      PregnancyHubScreen(state: state),
                                ),
                              );
                            },
                          ),
                        );
                      } else if (state.isPostpartum) {
                        return SizedBox(
                          height: 300,
                          child: PostpartumSessionCard(
                            onTap: () {
                              AnalyticsService.logEvent(
                                eventType: 'open_postpartum_hub',
                              );
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PostpartumHubScreen(
                                    state: state,
                                    onTabSelect: onTabSelect,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      } else {
                        return WorkoutPlanCard(
                          completed: 0,
                          onTap: () {
                            AnalyticsService.logEvent(
                              eventType: 'open_yoga_home',
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    YogaHomeScreen(state: state),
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

          // Smart Hydration Companion Card


          // Partner sharing status card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: PartnerStatusWidget(state: state),
          ),

          const SizedBox(height: 30),

          // Articles section
          if (state.articles.where((a) => a.isPublished).isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "For You",
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ArticleListScreen(state: state),
                      ),
                    ),
                    child: Text(
                      'See all →',
                      style: GoogleFonts.inter(
                        color: const Color(0xFFFF7E98),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 220,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: state.articles.where((a) => a.isPublished).length,
                itemBuilder: (context, index) {
                  final article = state.articles
                      .where((a) => a.isPublished)
                      .toList()[index];
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ArticleViewScreen(article: article),
                      ),
                    ),
                    child: Container(
                      width: 200,
                      margin: const EdgeInsets.only(right: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Hero image or gradient placeholder
                          article.heroImageUrl != null
                              ? Image.network(
                                  article.heroImageUrl!,
                                  height: 110,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      _articleCardPlaceholder(),
                                )
                              : _articleCardPlaceholder(),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFFFF7E98,
                                    ).withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    article.category,
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFFFF7E98),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  article.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF2D1B14),
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Read →',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFFFC5C82),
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
            const SizedBox(height: 30),
          ],

          // Educational Guides section (legacy)
          if (state.educationalGuides.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                "Educational Guides",
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2D1B14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: state.educationalGuides.length,
                itemBuilder: (context, index) {
                  final guide = state.educationalGuides[index];
                  return Container(
                    width: 220,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ArticleViewScreen(guide: guide),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFFF7E98,
                                  ).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  guide.category,
                                  style: GoogleFonts.inter(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFFF7E98),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                guide.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF2D1B14),
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Read more →',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFFFC5C82),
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
            const SizedBox(height: 30),
          ],

          // Reminders section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              "Upcoming Reminders",
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2D1B14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: state.reminders.length,
            itemBuilder: (context, index) {
              final reminder = state.reminders[index];

              // Parse HH:MM:SS
              final parts = reminder.scheduled_time.split(':');
              final hourStr = parts.isNotEmpty ? parts[0] : "00";
              final minStr = parts.length > 1 ? parts[1] : "00";
              final timeLabel = "$hourStr:$minStr";

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF0E0DA)),
                ),
                child: ListTile(
                  title: Text(
                    reminder.title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                  trailing: Text(
                    timeLabel,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFFA89B94),
                    ),
                  ),
                ),
              );
            },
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
// WORKOUT PLAN CARD — placeholder UI, no real workout data model yet.
// ─────────────────────────────────────────────────────────────────
class _WorkoutPlanCard extends StatelessWidget {
  final VoidCallback onTap;
  const _WorkoutPlanCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF6F0), // Light peach background
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Early Morning\nYoga",
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    height: 1.15,
                    color: const Color(0xFF2D1B14),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "30 mins Daily",
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF2D1B14).withOpacity(0.6),
                  ),
                ),
                const Spacer(),
                // Streak badge
                Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFFFF9A8B), Color(0xFFFF6A88)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.bolt, color: Colors.white, size: 28),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Streak 4",
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFFF6A88),
                  ),
                ),
              ],
            ),
            // Decorative yoga person placeholder
            Positioned(
              right: -10,
              bottom: -10,
              child: Icon(
                Icons.self_improvement,
                size: 100,
                color: const Color(0xFFFF9A8B).withOpacity(0.3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// DAILY CARDIO CARD — placeholder UI, no real workout data model yet.
// ─────────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────────
// MOOD BLOB ICON — cute sticker-style faces for the Daily Check-in
// card, matching the "how are you feeling today" mood picker.
// ─────────────────────────────────────────────────────────────────

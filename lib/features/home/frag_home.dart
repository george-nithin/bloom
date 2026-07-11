import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/cycle.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../utils/fertility_utils.dart';
import '../../widgets/journal_dialog.dart';
import '../cycle/act_cycle_insights.dart';
import '../cycle/act_mood_checkin.dart';
import '../pregnancy/act_pregnancy_hub.dart';
import '../yoga/act_yoga_home.dart';
import '../guides/act_article_view.dart';
import '../guides/act_article_list.dart';
import '../cycle/act_phase_intro.dart';
import '../../models/article.dart';
import '../partner/act_partner_landing.dart';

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

    // Reflects whatever was picked on the "How are you feeling today?"
    // screen, so the Daily Check-in card always shows today's mood.
    final String? latestMood = state
        .getDailyLog(todayDateStr)
        .mood
        ?.toLowerCase();
    final String? latestMoodLabel = _moodLabels[latestMood];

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

    void _navigateWithIntro(Widget targetScreen, String pName, String daysLeftText) {
      if (state.shouldShowPhaseIntro) {
        state.markPhaseIntroShown();

        String symptoms = "None Logged";
        String mood = "Calm";
        
        final todayStr = DateTime.now().toIso8601String().split('T')[0];
        final todayLogs = state.dailyLogs.values.where((l) => l.date.split('T')[0] == todayStr);
        if (todayLogs.isNotEmpty && todayLogs.first.symptoms.isNotEmpty) {
            symptoms = todayLogs.first.symptoms.first;
        }
        final todayMoods = state.moods.where((m) => m.date.split('T')[0] == todayStr);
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
        Navigator.push(context, MaterialPageRoute(builder: (context) => targetScreen));
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.only(top: 0, bottom: 24),
        children: [
          // ── Header + hero "Period in N days" card ──
          _HeroHeader(
            userInitials: _initialsFor(state),
            phaseLabel: phaseLabel,
            daysUntilPeriod: daysUntilPeriod,
            cycleDayNumber: cycleDayNumber,
            pregnancyChanceLabel: pregnancyChanceLabel,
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
                daysUntilPeriod == 0 ? "Period Today" : "$daysUntilPeriod Days Left",
              );
            },
          ),
          const SizedBox(height: 44),

          // Cycle Phases section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              "Your Cycle Phases",
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D1B14),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Horizontal Phase Cards
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _PhaseCard(
                  title: "Menstruation",
                  icon: "🩸",
                  dateLabel: _fmtDate(menstruationStart),
                  desc: menstruationActive
                      ? "Day ${today.difference(menstruationStart).inDays + 1} of ${state.pLen}"
                      : "${state.pLen} days",
                  gradientColors: const [Color(0xFFFFD7D2), Color(0xFFFFF1EE)],
                  accentColor: const Color(0xFFE85D75),
                  isActive: menstruationActive,
                  onTap: () {
                    _navigateWithIntro(
                      CycleInsightsScreen(
                        state: state,
                        dayNumber: today.difference(cycleStart).inDays + 1,
                        phase: "Menstruation",
                      ),
                      "Menstruation",
                      menstruationActive 
                          ? "${state.pLen - (today.difference(menstruationStart).inDays + 1) + 1} Days Left"
                          : "${state.pLen} days",
                    );
                  },
                ),
                _PhaseCard(
                  title: "Follicular Phase",
                  icon: "🌱",
                  dateLabel: _fmtDate(follicularStart),
                  desc: "Energy rising",
                  gradientColors: const [Color(0xFFDCEFD3), Color(0xFFF1F8EC)],
                  accentColor: const Color(0xFF6BAA5C),
                  isActive: follicularActive,
                  onTap: () {
                    _navigateWithIntro(
                      CycleInsightsScreen(
                        state: state,
                        dayNumber: today.difference(cycleStart).inDays + 1,
                        phase: "Follicular Phase",
                      ),
                      "Follicular Phase",
                      follicularActive
                          ? "${ovulationStart.difference(today).inDays} Days to Ovulation"
                          : "Energy rising",
                    );
                  },
                ),
                _PhaseCard(
                  title: "Ovulation",
                  icon: "✨",
                  dateLabel: _fmtDate(ovulationStart),
                  desc: "Peak fertility",
                  gradientColors: const [Color(0xFFD9C7F0), Color(0xFFF1E9FA)],
                  accentColor: const Color(0xFF7B5EA7),
                  isActive: ovulationActive,
                  onTap: () {
                    _navigateWithIntro(
                      CycleInsightsScreen(
                        state: state,
                        dayNumber: today.difference(cycleStart).inDays + 1,
                        phase: "Ovulation",
                      ),
                      "Ovulation",
                      ovulationActive
                          ? "${lutealStart.difference(today).inDays} Days Left"
                          : "Peak fertility",
                    );
                  },
                ),
                _PhaseCard(
                  title: "Luteal Phase",
                  icon: "🌙",
                  dateLabel: _fmtDate(lutealStart),
                  desc: "Winding down",
                  gradientColors: const [Color(0xFFCFE3E6), Color(0xFFEFF6F7)],
                  accentColor: const Color(0xFF4E8B93),
                  isActive: lutealActive,
                  onTap: () {
                    _navigateWithIntro(
                      CycleInsightsScreen(
                        state: state,
                        dayNumber: today.difference(cycleStart).inDays + 1,
                        phase: "Luteal Phase",
                      ),
                      "Luteal Phase",
                      lutealActive
                          ? "$daysUntilPeriod Days to Next Period"
                          : "Winding down",
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // Daily Check-in
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MoodCheckinScreen(state: state),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFF0E0DA)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    _MoodBlobIcon(mood: latestMood, size: 44),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Daily Check-in",
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2D1B14),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            latestMoodLabel != null
                                ? "You're feeling $latestMoodLabel today"
                                : "How are you feeling today, bestie?",
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              color: const Color(0xFFA89B94),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Color(0xFFA89B94)),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Action Grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.15,
              children: [
                _ActionCard(
                  title: "Log Period",
                  icon: "🩸",
                  color: const Color(0xFFFFF0F0),
                  onTap: () {
                    onTabSelect(1); // Navigate to Cycle Tab
                  },
                ),
                _ActionCard(
                  title: "Journal",
                  icon: "📝",
                  color: const Color(0xFFF0E6FF),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => JournalDialog(state: state),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Add Partner promo — placeholder, not wired up to any real
          // partner-sharing feature yet.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: _PartnerPromoCard(
              onAddPartner: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (ctx) => PartnerModeScreen(state: state),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // Workout Plan + Daily Cardio — placeholder UI only, no real
          // workout data model behind these yet.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              height: 210,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _WorkoutPlanCard(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => YogaHomeScreen(state: state),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PregnancyCard(
                      isPregnant: state.isPregnant,
                      startDate: state.pregnancyStartDate,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PregnancyHubScreen(state: state),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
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
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ArticleListScreen(state: state))
                    ),
                    child: Text('See all →', style: GoogleFonts.outfit(color: const Color(0xFFFF7E98), fontWeight: FontWeight.bold, fontSize: 13)),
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
                  final article = state.articles.where((a) => a.isPublished).toList()[index];
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ArticleViewScreen(article: article)),
                    ),
                    child: Container(
                      width: 200,
                      margin: const EdgeInsets.only(right: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Hero image or gradient placeholder
                          article.heroImageUrl != null
                              ? Image.network(
                                  article.heroImageUrl!,
                                  height: 110, width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => _articleCardPlaceholder(),
                                )
                              : _articleCardPlaceholder(),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF7E98).withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    article.category,
                                    style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w600, color: const Color(0xFFFF7E98)),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  article.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14), height: 1.3),
                                ),
                                const SizedBox(height: 6),
                                Text('Read →', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w500, color: const Color(0xFFFC5C82))),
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
                style: GoogleFonts.outfit(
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
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => ArticleViewScreen(guide: guide)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: const Color(0xFFFF7E98).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                                child: Text(guide.category, style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w600, color: const Color(0xFFFF7E98))),
                              ),
                              const Spacer(),
                              Text(guide.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14), height: 1.2)),
                              const SizedBox(height: 4),
                              Text('Read more →', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w500, color: const Color(0xFFFC5C82))),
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
              style: GoogleFonts.outfit(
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
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                  trailing: Text(
                    timeLabel,
                    style: GoogleFonts.outfit(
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
    height: 110, width: double.infinity,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFFFF7E98), Color(0xFFB07FD4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: const Center(child: Icon(Icons.article_outlined, color: Colors.white, size: 32)),
  );
}

// ─────────────────────────────────────────────────────────────────
// HERO HEADER — "Today" script title + big "Period in N days" card
// with a horizontally scrolling row of superpower/insight pills that
// peek out from the bottom edge of the gradient card.
// ─────────────────────────────────────────────────────────────────
class _HeroHeader extends StatelessWidget {
  final String userInitials;
  final String phaseLabel;
  final int daysUntilPeriod;
  final int cycleDayNumber;
  final String pregnancyChanceLabel;
  final VoidCallback onPhaseTap;

  const _HeroHeader({
    required this.userInitials,
    required this.phaseLabel,
    required this.daysUntilPeriod,
    required this.cycleDayNumber,
    required this.pregnancyChanceLabel,
    required this.onPhaseTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bottomColor;
    Color middleColor;
    List<Color> gradientColors;
    IconData phaseIcon;

    if (phaseLabel.contains("Menstrual")) {
      bottomColor = const Color(0xFFFCAE68);
      middleColor = const Color(0xFFE47C98);
      phaseIcon = Icons.water_drop;
    } else if (phaseLabel.contains("Follicular")) {
      bottomColor = const Color(0xFF8ED4B6);
      middleColor = const Color(0xFF6EC6A1);
      phaseIcon = Icons.eco;
    } else if (phaseLabel.contains("Ovulation")) {
      bottomColor = const Color(0xFF90C2F9);
      middleColor = const Color(0xFF6FAEF5);
      phaseIcon = Icons.wb_sunny;
    } else {
      // Luteal
      bottomColor = const Color(0xFFD4B4F9);
      middleColor = const Color(0xFFB48FF5);
      phaseIcon = Icons.nightlight_round;
    }
    
    gradientColors = const [Color(0xFFFF7155), Color(0xFFE47C98), Color(0xFFB48FF5)];

    final bool inPeriod = phaseLabel.contains("Menstrual");
    final String mainText = inPeriod ? "Period Day $cycleDayNumber" : "Period in";
    final String subText = inPeriod ? "Log your symptoms" : "$daysUntilPeriod days";

    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 8, bottom: 16),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // Bottom layer
          Positioned(
            top: 0,
            left: 32,
            right: 32,
            bottom: 16,
            child: Container(
              decoration: BoxDecoration(
                color: bottomColor,
                borderRadius: BorderRadius.circular(32),
              ),
            ),
          ),
          // Middle layer
          Positioned(
            top: 8,
            left: 24,
            right: 24,
            bottom: 8,
            child: Container(
              decoration: BoxDecoration(
                color: middleColor,
                borderRadius: BorderRadius.circular(32),
              ),
            ),
          ),
          // Top layer (determines height)
          Container(
            margin: const EdgeInsets.only(left: 12, right: 12, top: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                )
              ],
            ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(phaseIcon, color: Colors.white, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  phaseLabel,
                                  style: GoogleFonts.outfit(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withOpacity(0.5), width: 1),
                          ),
                          child: Text(
                            "Cycle Day $cycleDayNumber",
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Score / Main text
                    Text(
                      mainText,
                      style: GoogleFonts.outfit(
                        fontSize: inPeriod ? 42 : 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subText,
                      style: GoogleFonts.outfit(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Aura insights - Pregnancy Chance
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4A3F55).withOpacity(0.85),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: gradientColors,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              pregnancyChanceLabel,
                              style: GoogleFonts.outfit(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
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

// A single insight/superpower chip. When [label] is null it renders as a
// compact circular icon badge; when provided, it expands into a labeled
// pill card — matching the mixed row of shapes in the reference design.
class _SuperpowerPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String? label;
  final String? superpowerText;

  const _SuperpowerPill({
    required this.icon,
    required this.iconColor,
    this.label,
    this.superpowerText,
  });

  @override
  Widget build(BuildContext context) {
    final iconBadge = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: iconColor.withOpacity(0.15),
      ),
      child: Icon(icon, color: iconColor, size: 20),
    );

    if (label == null) {
      return Container(
        width: 64,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: iconBadge,
      );
    }

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          iconBadge,
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (superpowerText != null)
                Text(
                  superpowerText!,
                  style: GoogleFonts.outfit(
                    fontSize: 10,
                    color: const Color(0xFFA89B94),
                  ),
                ),
              Text(
                label!,
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D1B14),
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// PHASE CARD — cycle phase with date, subtle idle animation
// ─────────────────────────────────────────────────────────────────
class _PhaseCard extends StatefulWidget {
  final String title;
  final String icon;
  final String dateLabel;
  final String desc;
  final List<Color> gradientColors;
  final Color accentColor;
  final bool isActive;
  final VoidCallback? onTap;

  const _PhaseCard({
    required this.title,
    required this.icon,
    required this.dateLabel,
    required this.desc,
    required this.gradientColors,
    required this.accentColor,
    this.isActive = false,
    this.onTap,
  });

  @override
  State<_PhaseCard> createState() => _PhaseCardState();
}

class _PhaseCardState extends State<_PhaseCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: 158,
        height: 190,
        margin: const EdgeInsets.only(right: 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Background gradient
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: widget.gradientColors,
                    ),
                  ),
                ),
              ),

              // Decorative slowly-rotating petal flower, bleeding off the corner
              Positioned(
                right: -34,
                bottom: -34,
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, child) => Transform.rotate(
                    angle: _ctrl.value * 2 * math.pi,
                    child: child,
                  ),
                  child: _PetalFlower(
                    color: Colors.white.withOpacity(0.30),
                    size: 118,
                  ),
                ),
              ),

              // Small floating sparkle dot for a subtle living feel
              Positioned(
                left: 20,
                top: 78,
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, child) {
                    final dy = math.sin(_ctrl.value * 2 * math.pi) * 4;
                    final op = 0.4 + 0.3 * math.sin(_ctrl.value * 2 * math.pi);
                    return Transform.translate(
                      offset: Offset(0, dy),
                      child: Opacity(opacity: op, child: child),
                    );
                  },
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 34,
                top: 92,
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, child) {
                    final t = (_ctrl.value + 0.4) % 1.0;
                    final dy = math.sin(t * 2 * math.pi) * 3;
                    final op = 0.3 + 0.25 * math.sin(t * 2 * math.pi);
                    return Transform.translate(
                      offset: Offset(0, dy),
                      child: Opacity(opacity: op, child: child),
                    );
                  },
                  child: Container(
                    width: 3.5,
                    height: 3.5,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.75),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            widget.icon,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                        const Spacer(),
                        if (widget.isActive)
                          AnimatedBuilder(
                            animation: _ctrl,
                            builder: (context, child) {
                              final pulse =
                                  0.85 +
                                  0.15 *
                                      math.sin(_ctrl.value * 2 * math.pi * 3);
                              return Transform.scale(
                                scale: pulse,
                                child: child,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.65),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Now',
                                style: GoogleFonts.outfit(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: widget.accentColor,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Small decorative progress dot, echoing the reference design.
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      widget.title,
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: widget.accentColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.dateLabel,
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.desc,
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        color: const Color(0xFF2D1B14).withOpacity(0.6),
                      ),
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
}

// ─────────────────────────────────────────────────────────────────
// PETAL FLOWER — decorative translucent watermark graphic
// ─────────────────────────────────────────────────────────────────
class _PetalFlower extends StatelessWidget {
  final Color color;
  final double size;
  const _PetalFlower({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ...List.generate(6, (i) {
            final angle = (i * 60) * math.pi / 180;
            return Transform.rotate(
              angle: angle,
              child: Align(
                alignment: Alignment.center,
                child: Transform.translate(
                  offset: Offset(0, -size * 0.28),
                  child: Container(
                    width: size * 0.32,
                    height: size * 0.5,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(size * 0.3),
                    ),
                  ),
                ),
              ),
            );
          }),
          Container(
            width: size * 0.22,
            height: size * 0.22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.65),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// PARTNER PROMO CARD — placeholder UI only, not wired to a real
// partner-sharing feature yet.
// ─────────────────────────────────────────────────────────────────
class _PartnerPromoCard extends StatelessWidget {
  final VoidCallback onAddPartner;
  const _PartnerPromoCard({required this.onAddPartner});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFAEE0FF), Color(0xFFDCF0FF)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Add your partner to this",
                  style: GoogleFonts.outfit(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                    color: const Color(0xFF1D3A4A),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "they can track and monitor\nyour health, menstrual dates",
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: const Color(0xFF1D3A4A).withOpacity(0.65),
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: onAddPartner,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF9AAE), Color(0xFFB98CE0)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      "Add Partner",
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const _PartnerBlobMascot(size: 92),
        ],
      ),
    );
  }
}

// A simple plush-toy-style blob mascot built from primitives, echoing the
// squishy character illustration in the reference design.
class _PartnerBlobMascot extends StatefulWidget {
  final double size;
  const _PartnerBlobMascot({required this.size});

  @override
  State<_PartnerBlobMascot> createState() => _PartnerBlobMascotState();
}

class _PartnerBlobMascotState extends State<_PartnerBlobMascot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final wobble = math.sin(_ctrl.value * math.pi) * 0.03;
        return Transform.rotate(angle: wobble, child: child);
      },
      child: SizedBox(
        width: s,
        height: s,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Cross/blob body made from overlapping rounded rects.
            Container(
              width: s * 0.55,
              height: s,
              decoration: BoxDecoration(
                color: const Color(0xFF4FC3E8),
                borderRadius: BorderRadius.circular(s * 0.28),
              ),
            ),
            Container(
              width: s,
              height: s * 0.55,
              decoration: BoxDecoration(
                color: const Color(0xFF4FC3E8),
                borderRadius: BorderRadius.circular(s * 0.28),
              ),
            ),
            // Eyes
            Positioned(
              top: s * 0.38,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _eye(s),
                  SizedBox(width: s * 0.12),
                  _eye(s),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _eye(double s) {
    return Container(
      width: s * 0.22,
      height: s * 0.22,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Container(
        width: s * 0.1,
        height: s * 0.1,
        decoration: const BoxDecoration(
          color: Color(0xFF2D1B14),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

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
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    height: 1.15,
                    color: const Color(0xFF2D1B14),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "30 mins Daily",
                  style: GoogleFonts.outfit(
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
                  style: GoogleFonts.outfit(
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
class _PregnancyCard extends StatelessWidget {
  final bool isPregnant;
  final DateTime? startDate;
  final VoidCallback onTap;

  const _PregnancyCard({
    required this.isPregnant,
    this.startDate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (!isPregnant) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE2F4C5), Color(0xFFBBE5F1)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Pregnancy\nTracker",
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  height: 1.15,
                  color: const Color(0xFF2D1B14),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "If you are pregnant click here",
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  color: const Color(0xFF2D1B14).withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "Learn More",
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D1B14),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Pregnant state
    final weeks = startDate != null
        ? (DateTime.now().difference(startDate!).inDays / 7).floor()
        : 0;
    
    // Calculate progress (0.0 to 1.0) assuming ~40 weeks
    final progress = (weeks / 40.0).clamp(0.0, 1.0);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF1E9FA), // light purple background
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          children: [
            // Pregnant woman placeholder
            Positioned(
              right: -10,
              top: 0,
              bottom: 40,
              child: Icon(
                Icons.pregnant_woman,
                size: 110,
                color: const Color(0xFFB07FD4).withOpacity(0.15),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite_border, size: 16, color: Colors.grey),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Pregnancy\nTimeline",
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D1B14),
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _weekLabel("12W"),
                    _weekLabel("16W"),
                    _weekLabel("20W"),
                    _weekLabel("24W"),
                    _weekLabel("28W"),
                  ],
                ),
                const SizedBox(height: 8),
                // Custom progress bar
                Container(
                  height: 24,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width * 0.4 * progress, // approximate width filler
                        decoration: BoxDecoration(
                          color: const Color(0xFFB07FD4),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      Positioned(
                        left: (MediaQuery.of(context).size.width * 0.4 * progress - 12).clamp(0.0, 1000.0),
                        top: 0,
                        bottom: 0,
                        child: Container(
                          width: 24,
                          decoration: BoxDecoration(
                            color: const Color(0xFFB07FD4),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Center(
                            child: Text(
                              "$weeks",
                              style: GoogleFonts.outfit(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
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
    );
  }

  Widget _weekLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.outfit(
        fontSize: 10,
        color: const Color(0xFF2D1B14).withOpacity(0.6),
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFF0E0DA)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Center(
                child: Text(icon, style: const TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2D1B14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// MOOD BLOB ICON — cute sticker-style faces for the Daily Check-in
// card, matching the "how are you feeling today" mood picker.
// ─────────────────────────────────────────────────────────────────
const Map<String, String> _moodLabels = {
  'happy': 'Happy',
  'calm': 'Calm',
  'loving': 'Loving',
  'energetic': 'Energetic',
  'focused': 'Focused',
  'sad': 'Sad',
  'anxious': 'Anxious',
  'sleepy': 'Sleepy',
};

class _MoodBlobIcon extends StatelessWidget {
  final String? mood;
  final double size;
  const _MoodBlobIcon({required this.mood, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SizedBox.expand(
        child: CustomPaint(painter: _MoodBlobPainter(mood: mood ?? 'calm')),
      ),
    );
  }
}

class _MoodBlobPainter extends CustomPainter {
  final String mood;
  _MoodBlobPainter({required this.mood});

  static const Color _face = Color(0xFFB39DDB);
  static const Color _feature = Color(0xFF4A3B7A);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final center = Offset(w / 2, h / 2);

    canvas.drawCircle(center, w / 2, Paint()..color = _face);

    final strokePaint = Paint()
      ..color = _feature
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.07
      ..strokeCap = StrokeCap.round;
    final dotPaint = Paint()..color = _feature;

    final leftEye = Offset(w * 0.36, h * 0.46);
    final rightEye = Offset(w * 0.64, h * 0.46);

    switch (mood) {
      case 'happy':
        canvas.drawCircle(leftEye, w * 0.055, dotPaint);
        canvas.drawCircle(rightEye, w * 0.055, dotPaint);
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.34, h * 0.60)
            ..quadraticBezierTo(w * 0.5, h * 0.74, w * 0.66, h * 0.60),
          strokePaint,
        );
        _drawStar(
          canvas,
          Offset(w * 0.82, h * 0.20),
          w * 0.14,
          const Color(0xFFFFC94D),
        );
        break;

      case 'calm':
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.30, h * 0.48)
            ..quadraticBezierTo(w * 0.36, h * 0.40, w * 0.42, h * 0.48),
          strokePaint,
        );
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.58, h * 0.48)
            ..quadraticBezierTo(w * 0.64, h * 0.40, w * 0.70, h * 0.48),
          strokePaint,
        );
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.38, h * 0.62)
            ..quadraticBezierTo(w * 0.5, h * 0.70, w * 0.62, h * 0.62),
          strokePaint,
        );
        _drawSquiggle(
          canvas,
          Offset(w * 0.86, h * 0.52),
          w * 0.16,
          strokePaint,
        );
        break;

      case 'loving':
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.30, h * 0.48)
            ..quadraticBezierTo(w * 0.36, h * 0.40, w * 0.42, h * 0.48),
          strokePaint,
        );
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.58, h * 0.48)
            ..quadraticBezierTo(w * 0.64, h * 0.40, w * 0.70, h * 0.48),
          strokePaint,
        );
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.38, h * 0.62)
            ..quadraticBezierTo(w * 0.5, h * 0.70, w * 0.62, h * 0.62),
          strokePaint,
        );
        _drawHeart(
          canvas,
          Offset(w * 0.84, h * 0.78),
          w * 0.18,
          const Color(0xFFFF6FA5),
        );
        break;

      case 'energetic':
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.30, h * 0.46)
            ..quadraticBezierTo(w * 0.36, h * 0.40, w * 0.42, h * 0.46),
          strokePaint,
        );
        canvas.drawCircle(rightEye, w * 0.055, dotPaint);
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.34, h * 0.58)
            ..quadraticBezierTo(w * 0.5, h * 0.72, w * 0.66, h * 0.58)
            ..quadraticBezierTo(w * 0.5, h * 0.66, w * 0.34, h * 0.58)
            ..close(),
          Paint()..color = _feature,
        );
        _drawBolt(
          canvas,
          Offset(w * 0.82, h * 0.22),
          w * 0.18,
          const Color(0xFFFFD54F),
        );
        break;

      case 'focused':
        _drawGlasses(canvas, size, strokePaint);
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.40, h * 0.66)
            ..lineTo(w * 0.60, h * 0.66),
          strokePaint,
        );
        break;

      case 'sad':
        canvas.drawCircle(leftEye, w * 0.05, dotPaint);
        canvas.drawCircle(rightEye, w * 0.05, dotPaint);
        canvas.drawArc(
          Rect.fromCircle(center: Offset(w * 0.36, h * 0.36), radius: w * 0.06),
          math.pi * 0.1,
          math.pi * 0.5,
          false,
          strokePaint,
        );
        canvas.drawArc(
          Rect.fromCircle(center: Offset(w * 0.64, h * 0.36), radius: w * 0.06),
          math.pi * 0.4,
          math.pi * 0.5,
          false,
          strokePaint,
        );
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.36, h * 0.68)
            ..quadraticBezierTo(w * 0.5, h * 0.58, w * 0.64, h * 0.68),
          strokePaint,
        );
        _drawDrop(
          canvas,
          Offset(w * 0.82, h * 0.20),
          w * 0.11,
          const Color(0xFF7CB5FF),
        );
        break;

      case 'anxious':
        canvas.drawCircle(leftEye, w * 0.06, dotPaint);
        canvas.drawCircle(rightEye, w * 0.06, dotPaint);
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.34, h * 0.62)
            ..quadraticBezierTo(w * 0.42, h * 0.68, w * 0.5, h * 0.62)
            ..quadraticBezierTo(w * 0.58, h * 0.56, w * 0.66, h * 0.62),
          strokePaint,
        );
        _drawSquiggle(
          canvas,
          Offset(w * 0.84, h * 0.28),
          w * 0.16,
          strokePaint,
        );
        break;

      case 'sleepy':
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.30, h * 0.46)
            ..lineTo(w * 0.42, h * 0.46),
          strokePaint,
        );
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.58, h * 0.46)
            ..lineTo(w * 0.70, h * 0.46),
          strokePaint,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.64),
            width: w * 0.16,
            height: h * 0.11,
          ),
          dotPaint,
        );
        _drawMoon(
          canvas,
          Offset(w * 0.82, h * 0.20),
          w * 0.13,
          const Color(0xFFCBC8FF),
        );
        break;

      default:
        canvas.drawCircle(leftEye, w * 0.05, dotPaint);
        canvas.drawCircle(rightEye, w * 0.05, dotPaint);
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.38, h * 0.62)
            ..lineTo(w * 0.62, h * 0.62),
          strokePaint,
        );
    }
  }

  void _drawStar(Canvas canvas, Offset c, double r, Color color) {
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final outerAngle = (-math.pi / 2) + i * (2 * math.pi / 5);
      final innerAngle = outerAngle + math.pi / 5;
      final outer = Offset(
        c.dx + r * math.cos(outerAngle),
        c.dy + r * math.sin(outerAngle),
      );
      final inner = Offset(
        c.dx + r * 0.45 * math.cos(innerAngle),
        c.dy + r * 0.45 * math.sin(innerAngle),
      );
      if (i == 0) {
        path.moveTo(outer.dx, outer.dy);
      } else {
        path.lineTo(outer.dx, outer.dy);
      }
      path.lineTo(inner.dx, inner.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawHeart(Canvas canvas, Offset c, double s, Color color) {
    final path = Path();
    path.moveTo(c.dx, c.dy + s * 0.35);
    path.cubicTo(
      c.dx - s * 0.6,
      c.dy - s * 0.25,
      c.dx - s * 0.25,
      c.dy - s * 0.75,
      c.dx,
      c.dy - s * 0.3,
    );
    path.cubicTo(
      c.dx + s * 0.25,
      c.dy - s * 0.75,
      c.dx + s * 0.6,
      c.dy - s * 0.25,
      c.dx,
      c.dy + s * 0.35,
    );
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawBolt(Canvas canvas, Offset c, double s, Color color) {
    final path = Path();
    path.moveTo(c.dx - s * 0.15, c.dy - s * 0.55);
    path.lineTo(c.dx + s * 0.2, c.dy - s * 0.55);
    path.lineTo(c.dx - s * 0.05, c.dy);
    path.lineTo(c.dx + s * 0.25, c.dy);
    path.lineTo(c.dx - s * 0.2, c.dy + s * 0.55);
    path.lineTo(c.dx, c.dy + s * 0.05);
    path.lineTo(c.dx - s * 0.3, c.dy + s * 0.05);
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawDrop(Canvas canvas, Offset c, double s, Color color) {
    final path = Path();
    path.moveTo(c.dx, c.dy - s);
    path.cubicTo(
      c.dx + s,
      c.dy - s * 0.1,
      c.dx + s * 0.6,
      c.dy + s,
      c.dx,
      c.dy + s,
    );
    path.cubicTo(
      c.dx - s * 0.6,
      c.dy + s,
      c.dx - s,
      c.dy - s * 0.1,
      c.dx,
      c.dy - s,
    );
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawMoon(Canvas canvas, Offset c, double r, Color color) {
    final base = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    final cut = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(c.dx + r * 0.45, c.dy - r * 0.25),
          radius: r * 0.85,
        ),
      );
    canvas.drawPath(
      Path.combine(PathOperation.difference, base, cut),
      Paint()..color = color,
    );
  }

  void _drawSquiggle(Canvas canvas, Offset c, double s, Paint basePaint) {
    final paint = Paint()
      ..color = basePaint.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = basePaint.strokeWidth * 0.6
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(c.dx - s * 0.5, c.dy)
      ..quadraticBezierTo(c.dx - s * 0.25, c.dy - s * 0.5, c.dx, c.dy)
      ..quadraticBezierTo(
        c.dx + s * 0.25,
        c.dy + s * 0.5,
        c.dx + s * 0.5,
        c.dy,
      );
    canvas.drawPath(path, paint);
  }

  void _drawGlasses(Canvas canvas, Size size, Paint strokePaint) {
    final w = size.width, h = size.height;
    final lensPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final ringPaint = Paint()
      ..color = _feature
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045;

    final leftCenter = Offset(w * 0.36, h * 0.46);
    final rightCenter = Offset(w * 0.64, h * 0.46);
    final radius = w * 0.13;

    canvas.drawCircle(leftCenter, radius, lensPaint);
    canvas.drawCircle(leftCenter, radius, ringPaint);
    canvas.drawCircle(rightCenter, radius, lensPaint);
    canvas.drawCircle(rightCenter, radius, ringPaint);
    canvas.drawLine(
      Offset(leftCenter.dx + radius, leftCenter.dy),
      Offset(rightCenter.dx - radius, rightCenter.dy),
      ringPaint,
    );
    canvas.drawCircle(leftCenter, w * 0.025, Paint()..color = _feature);
    canvas.drawCircle(rightCenter, w * 0.025, Paint()..color = _feature);
  }

  @override
  bool shouldRepaint(covariant _MoodBlobPainter old) => old.mood != mood;
}

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../../theme/bloom_theme.dart';
import '../../utils/fertility_utils.dart';
import 'act_cycle_insights.dart';
import '../../models/daily_log.dart';
import 'act_daily_health_log.dart';
import '../../intelligence/health_intelligence_service.dart';
import '../../intelligence/models/health_data_snapshot.dart';
import 'act_fertility_chances.dart';
import 'package:provider/provider.dart';

class DayDetailsScreen extends StatelessWidget {
  final String dateStr;

  const DayDetailsScreen({Key? key, required this.dateStr}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final date = DateTime.parse(dateStr);
    final log = state.getDailyLog(dateStr);
    final prediction = FertilityUtils.predictForDate(date: date, state: state);

    final snapshot = HealthDataSnapshot.fromBloomState(state);
    final intelligenceService = HealthIntelligenceService.fromSnapshot(
      snapshot,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFFAF7FC),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF6EEFC), Color(0xFFFCF9FE), Color(0xFFFAF7FC)],
            stops: [0.0, 0.25, 1.0],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Soft decorative glow behind the header — subtle, not literal blur-on-content
              Positioned(
                top: -60,
                right: -40,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        BloomColors.primary.withOpacity(0.16),
                        BloomColors.primary.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopBar(context),
                    const SizedBox(height: 20),
                    _buildHeader(context, prediction, state),
                    const SizedBox(height: 24),
                    if (!state.isPregnant) _buildFertilityCard(prediction),
                    if (state.isPregnant) _buildPregnancyCard(),
                    const SizedBox(height: 16),
                    Center(child: _buildInsightsChip(context)),
                    const SizedBox(height: 28),
                    _buildMorningTimeline(log, state),
                    const SizedBox(height: 14),
                    _buildAfternoonTimeline(log, state),
                    const SizedBox(height: 14),
                    _buildEveningTimeline(log, state),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildEditLogButton(context, date),
    );
  }

  // ---------- Top bar ----------

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        _GlassCircleButton(
          icon: Icons.arrow_back,
          onTap: () => Navigator.pop(context),
        ),
      ],
    );
  }

  String _formatHeaderDate(DateTime date) {
    final months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    final days = [
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
      "Sunday",
    ];
    return "${days[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}";
  }

  // ---------- Header ----------

  Widget _buildHeader(
    BuildContext context,
    FertilityPrediction prediction,
    BloomState state,
  ) {
    final date = DateTime.parse(dateStr);
    String phaseText = "Unknown Phase";
    if (prediction.status == FertilityStatus.loggedPeriod ||
        prediction.status == FertilityStatus.predictedPeriod) {
      phaseText = state.tryingToConceive
          ? "Low Fertility Window"
          : "Menstrual Phase";
    } else if (prediction.status == FertilityStatus.high ||
        prediction.status == FertilityStatus.ovulation) {
      phaseText = "Ovulation Window";
    } else if (prediction.cycleDay != null && prediction.cycleDay! < 14) {
      phaseText = state.tryingToConceive
          ? "Pre-Ovulation Window"
          : "Follicular Phase";
    } else if (prediction.cycleDay != null && prediction.cycleDay! > 14) {
      phaseText = state.tryingToConceive
          ? "Post-Ovulation Window"
          : "Luteal Phase";
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _formatHeaderDate(date),
          style: GoogleFonts.roboto(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: BloomColors.textMuted,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 6),
        if (prediction.cycleDay != null)
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [BloomColors.primary, const Color(0xFFB98BE0)],
            ).createShader(bounds),
            child: Text(
              "Cycle Day ${prediction.cycleDay}",
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: Colors.white, // masked by gradient
                letterSpacing: -0.5,
              ),
            ),
          ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () {
            if (prediction.cycleDay != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CycleInsightsScreen(
                    dayNumber: prediction.cycleDay!,
                    phase: phaseText,
                  ),
                ),
              );
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white, width: 1),
              boxShadow: [
                BoxShadow(
                  color: BloomColors.primary.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  phaseText,
                  style: GoogleFonts.roboto(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: BloomColors.textDark,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: BloomColors.primary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------- Fertility card ----------

  Widget _buildFertilityCard(FertilityPrediction prediction) {
    List<Color> gradient = const [Color(0xFFFFE3D0), Color(0xFFFFF3EA)];
    Color accent = const Color(0xFFE8935A);
    String statusTitle = "Low Fertility";
    String ovulPrediction = "";
    IconData statusIcon = Icons.eco_outlined;

    switch (prediction.status) {
      case FertilityStatus.low:
        gradient = const [Color(0xFFDCEBFF), Color(0xFFEFF6FF)];
        accent = const Color(0xFF5B8DEF);
        statusIcon = Icons.water_drop_outlined;
        break;
      case FertilityStatus.medium:
        gradient = const [Color(0xFFFFE7C2), Color(0xFFFFF6E6)];
        accent = const Color(0xFFE0A22C);
        statusTitle = "Medium Fertility";
        statusIcon = Icons.brightness_5_outlined;
        break;
      case FertilityStatus.high:
        gradient = const [Color(0xFFFFD9B0), Color(0xFFFFF0DE)];
        accent = const Color(0xFFE87F3A);
        statusTitle = "High Fertility";
        ovulPrediction = "Estimated Ovulation Soon";
        statusIcon = Icons.local_fire_department_outlined;
        break;
      case FertilityStatus.ovulation:
        gradient = const [Color(0xFFCFF3DE), Color(0xFFEFFBF3)];
        accent = const Color(0xFF3FAE6A);
        statusTitle = "Ovulation Day";
        ovulPrediction = "Highest Chance of Pregnancy";
        statusIcon = Icons.egg_alt_outlined;
        break;
      case FertilityStatus.loggedPeriod:
      case FertilityStatus.predictedPeriod:
      case FertilityStatus.irregularPeriod:
        gradient = const [Color(0xFFFFD7DD), Color(0xFFFFF0F2)];
        accent = const Color(0xFFE0607A);
        statusTitle = "Menstrual Period";
        statusIcon = Icons.favorite_border_rounded;
        break;
      case FertilityStatus.unknown:
        break;
    }

    if (prediction.expectedOvulation != null &&
        prediction.status != FertilityStatus.ovulation &&
        prediction.status != FertilityStatus.loggedPeriod &&
        prediction.status != FertilityStatus.predictedPeriod) {
      final daysToOvulation = prediction.expectedOvulation!
          .difference(DateTime.parse(dateStr))
          .inDays;
      if (daysToOvulation > 0) {
        ovulPrediction = "Estimated Ovulation in $daysToOvulation days";
      } else if (daysToOvulation == 0) {
        ovulPrediction = "Estimated Ovulation Today";
      } else {
        ovulPrediction = "Ovulation Passed";
      }
    }

    return _GradientPanel(
      colors: gradient,
      shadowColor: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconBadge(icon: statusIcon, color: accent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  statusTitle,
                  style: GoogleFonts.roboto(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          if (ovulPrediction.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              ovulPrediction,
              style: GoogleFonts.roboto(
                fontSize: 13.5,
                color: BloomColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 18),
          _buildCardRow("Pregnancy Chance", prediction.pregnancyChance),
          if (prediction.daysUntilNextPeriod > 0)
            _buildCardRow(
              "Days until next period",
              "${prediction.daysUntilNextPeriod}",
            ),
          if (prediction.daysSinceLastPeriod >= 0)
            _buildCardRow(
              "Days since last period started",
              "${prediction.daysSinceLastPeriod}",
            ),
          const SizedBox(height: 14),
          Container(height: 1, color: Colors.white.withOpacity(0.6)),
          const SizedBox(height: 14),
          Text(
            "Predictions are based on your logged menstrual cycle history. These predictions should not be used as a substitute for medical advice or as a reliable method of contraception.",
            style: GoogleFonts.roboto(
              fontSize: 11,
              color: Colors.black.withOpacity(0.45),
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 13.5,
              color: BloomColors.textDark.withOpacity(0.75),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.roboto(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Pregnancy card ----------

  Widget _buildPregnancyCard() {
    return _GradientPanel(
      colors: const [Color(0xFFEBD9FB), Color(0xFFF6EEFC)],
      shadowColor: const Color(0xFF9B6BC7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconBadge(
                icon: Icons.pregnant_woman_rounded,
                color: const Color(0xFF9B6BC7),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Pregnancy Details",
                  style: GoogleFonts.roboto(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "Week 22, Day 4",
            style: GoogleFonts.roboto(
              fontSize: 13.5,
              color: BloomColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          _buildCardRow("Baby Size", "Papaya"),
          _buildCardRow("Trimester", "2nd Trimester"),
          const SizedBox(height: 14),
          Container(height: 1, color: Colors.white.withOpacity(0.6)),
          const SizedBox(height: 14),
          Text(
            "Baby is practicing breathing movements and their hearing is getting much better!",
            style: GoogleFonts.roboto(
              fontSize: 12.5,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Insights chip (glassmorphism) ----------

  Widget _buildInsightsChip(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FertilityChancesScreen()),
        );
      },
      borderRadius: BorderRadius.circular(24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  BloomColors.primary.withOpacity(0.16),
                  const Color(0xFFB98BE0).withOpacity(0.16),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withOpacity(0.5),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('✨', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 8),
                Text(
                  'Tap for AI Insights',
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF6D3FA0),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: Color(0xFF6D3FA0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Timelines ----------

  Widget _buildMorningTimeline(DailyLog log, BloomState state) {
    if (state.isPregnant) {
      return _buildTimelineBlock(
        "Morning",
        Icons.wb_sunny_rounded,
        const Color(0xFFF3A65A),
        [
          "Baby Development: Hearing improving",
          "Symptoms: Mild back pain",
          "Weight: Not logged today",
        ],
      );
    }
    return _buildTimelineBlock(
      "Morning",
      Icons.wb_sunny_rounded,
      const Color(0xFFF3A65A),
      [
        "Symptoms: ${log.symptoms.isNotEmpty ? log.symptoms.join(', ') : 'None logged'}",
        "Mood: ${log.mood ?? 'Not logged'}",
        "Flow: ${log.flow ?? 'Not logged'}",
        "Pain: ${(log.painLevel != null && log.painLevel! > 0) ? log.painLevel.toString() : 'None'}",
      ],
    );
  }

  Widget _buildAfternoonTimeline(DailyLog log, BloomState state) {
    if (state.isPregnant) {
      return _buildTimelineBlock(
        "Afternoon",
        Icons.wb_cloudy_rounded,
        const Color(0xFF5B8DEF),
        [
          "Supplements: Prenatal Vitamins",
          "Water: 1.5L logged",
          "Exercise: 30m Walk",
        ],
      );
    }
    return _buildTimelineBlock(
      "Afternoon",
      Icons.wb_cloudy_rounded,
      const Color(0xFF5B8DEF),
      [
        "Medication: ${log.medicines.isNotEmpty ? log.medicines.join(', ') : 'None'}",
        "Exercise: ${log.activity ?? 'Not logged'}",
        "Water: ${log.waterIntake ?? 0}ml",
      ],
    );
  }

  Widget _buildEveningTimeline(DailyLog log, BloomState state) {
    if (state.isPregnant) {
      return _buildTimelineBlock(
        "Evening",
        Icons.nights_stay_rounded,
        const Color(0xFF8B6BC7),
        [
          "Kick Count: 10 kicks in 30m",
          "Mood: Happy",
          "Sleep: Not logged yet",
          "Notes: Feeling great today!",
        ],
      );
    }
    return _buildTimelineBlock(
      "Evening",
      Icons.nights_stay_rounded,
      const Color(0xFF8B6BC7),
      [
        "Notes: ${log.notes.isNotEmpty ? log.notes.map((n) => n.text).join(' | ') : 'None'}",
        "Sleep: ${log.sleep ?? 'Not logged'}",
      ],
    );
  }

  Widget _buildTimelineBlock(
    String title,
    IconData icon,
    Color accent,
    List<String> details,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: BloomColors.textDark.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconBadge(icon: icon, color: accent, size: 34, iconSize: 17),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.roboto(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: BloomColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...details.map(
            (d) => Padding(
              padding: const EdgeInsets.only(bottom: 9.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6, right: 10),
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      d,
                      style: GoogleFonts.roboto(
                        fontSize: 13.5,
                        color: Colors.black87,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- FAB ----------

  Widget _buildEditLogButton(BuildContext context, DateTime date) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          colors: [BloomColors.primary, const Color(0xFFB98BE0)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(30),
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DailyHealthLogScreen(initialDate: date),
              ),
            ).then((_) {
              (context as Element).markNeedsBuild();
            });
          },
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 22, vertical: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Text(
                  "Edit Log",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared pieces
// ---------------------------------------------------------------------------

/// Frosted circular icon button used for the back button, floated over the
/// gradient header with a soft blur so it stays legible on any background.
class _GlassCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _GlassCircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: Colors.white.withOpacity(0.55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.white.withOpacity(0.6)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(icon, color: BloomColors.textDark, size: 20),
            ),
          ),
        ),
      ),
    );
  }
}

/// A rounded gradient panel with a soft, color-matched shadow — used for the
/// fertility and pregnancy summary cards.
class _GradientPanel extends StatelessWidget {
  final List<Color> colors;
  final Color shadowColor;
  final Widget child;

  const _GradientPanel({
    required this.colors,
    required this.shadowColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withOpacity(0.16),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Small rounded-square icon badge with a soft tinted background, used to
/// replace plain Material icons throughout the screen.
class _IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;

  const _IconBadge({
    required this.icon,
    required this.color,
    this.size = 40,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(size * 0.35),
      ),
      child: Icon(icon, color: color, size: iconSize),
    );
  }
}

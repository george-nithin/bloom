import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../state/bloom_state.dart';
import '../../../theme/bloom_theme.dart';
import '../../cycle/act_cycle_insights.dart';

/// Compact horizontal question-pill strip for the 4 cycle phases,
/// keeping the periods homescreen clean and low-profile while letting
/// the user tap any question to explore that phase in detail.
class CyclePhasesRow extends StatelessWidget {
  final DateTime today;
  final DateTime cycleStart;
  final DateTime menstruationStart;
  final DateTime follicularStart;
  final DateTime ovulationStart;
  final DateTime lutealStart;
  final bool menstruationActive;
  final bool follicularActive;
  final bool ovulationActive;
  final bool lutealActive;
  final int daysUntilPeriod;
  final Function(Widget, String, String) onNavigateWithIntro;

  const CyclePhasesRow({
    super.key,
    required this.today,
    required this.cycleStart,
    required this.menstruationStart,
    required this.follicularStart,
    required this.ovulationStart,
    required this.lutealStart,
    required this.menstruationActive,
    required this.follicularActive,
    required this.ovulationActive,
    required this.lutealActive,
    required this.daysUntilPeriod,
    required this.onNavigateWithIntro,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();

    final items = <_PhaseQuestionChipData>[
      _PhaseQuestionChipData(
        question: 'What is Menstruation?',
        isActive: menstruationActive,
        bgColors: const [Color(0xFFFFF2F7), Color(0xFFFFEBF3)],
        textGradient: const [Color(0xFFE93A8A), Color(0xFFD95B7A)],
        onTap: () {
          onNavigateWithIntro(
            CycleInsightsScreen(
              dayNumber: menstruationActive
                  ? today.difference(cycleStart).inDays + 1
                  : menstruationStart.difference(cycleStart).inDays + 1,
              phase: 'Menstruation',
            ),
            'Menstruation',
            menstruationActive
                ? '${state.pLen - (today.difference(menstruationStart).inDays + 1) + 1} Days Left'
                : '${state.pLen} days',
          );
        },
      ),
      _PhaseQuestionChipData(
        question: 'What is the Follicular Phase?',
        isActive: follicularActive,
        bgColors: const [Color(0xFFFFF4F8), Color(0xFFF3F4FE)],
        textGradient: const [Color(0xFFD94A8C), Color(0xFF5D7CF0)],
        onTap: () {
          onNavigateWithIntro(
            CycleInsightsScreen(
              dayNumber: follicularActive
                  ? today.difference(cycleStart).inDays + 1
                  : follicularStart.difference(cycleStart).inDays + 3,
              phase: 'Follicular Phase',
            ),
            'Follicular Phase',
            follicularActive
                ? '${ovulationStart.difference(today).inDays} Days to Ovulation'
                : 'Energy rising',
          );
        },
      ),
      _PhaseQuestionChipData(
        question: 'What happens at Ovulation?',
        isActive: ovulationActive,
        bgColors: const [Color(0xFFFFF3F7), Color(0xFFF4EEFE)],
        textGradient: const [Color(0xFFE8438A), Color(0xFF8C5CF2)],
        onTap: () {
          onNavigateWithIntro(
            CycleInsightsScreen(
              dayNumber: ovulationActive
                  ? today.difference(cycleStart).inDays + 1
                  : ovulationStart.difference(cycleStart).inDays + 1,
              phase: 'Ovulation',
            ),
            'Ovulation',
            ovulationActive
                ? '${lutealStart.difference(today).inDays} Days Left'
                : 'Peak fertility',
          );
        },
      ),
      _PhaseQuestionChipData(
        question: 'What is the Luteal Phase?',
        isActive: lutealActive,
        bgColors: const [Color(0xFFFFF4F6), Color(0xFFEEF6FA)],
        textGradient: const [Color(0xFFD94A8C), Color(0xFF4F9EB8)],
        onTap: () {
          onNavigateWithIntro(
            CycleInsightsScreen(
              dayNumber: lutealActive
                  ? today.difference(cycleStart).inDays + 1
                  : lutealStart.difference(cycleStart).inDays + 5,
              phase: 'Luteal Phase',
            ),
            'Luteal Phase',
            lutealActive
                ? '$daysUntilPeriod Days to Next Period'
                : 'Winding down',
          );
        },
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: items.asMap().entries.map((entry) {
          final isLast = entry.key == items.length - 1;
          return Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : 10),
            child: _PhaseQuestionPill(data: entry.value),
          );
        }).toList(),
      ),
    );
  }
}

class _PhaseQuestionChipData {
  final String question;
  final bool isActive;
  final List<Color> bgColors;
  final List<Color> textGradient;
  final VoidCallback onTap;

  const _PhaseQuestionChipData({
    required this.question,
    required this.isActive,
    required this.bgColors,
    required this.textGradient,
    required this.onTap,
  });
}

class _PhaseQuestionPill extends StatelessWidget {
  final _PhaseQuestionChipData data;

  const _PhaseQuestionPill({required this.data});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        data.onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: data.bgColors,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: data.isActive
                ? BloomColors.primary.withValues(alpha: 0.45)
                : const Color(0xFFF3E4EC),
            width: data.isActive ? 1.4 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: BloomColors.primary.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (data.isActive) ...[
              Container(
                width: 7,
                height: 7,
                margin: const EdgeInsets.only(right: 8),
                decoration: const BoxDecoration(
                  color: BloomColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
            ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: data.textGradient,
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ).createShader(
                Rect.fromLTWH(0, 0, bounds.width, bounds.height),
              ),
              child: Text(
                data.question,
                style: GoogleFonts.roboto(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

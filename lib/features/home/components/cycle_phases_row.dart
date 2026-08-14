import 'package:flutter/material.dart';
import '../../../state/bloom_state.dart';
import '../../cycle/act_cycle_insights.dart';
import 'phase_card.dart';

class CyclePhasesRow extends StatelessWidget {
  final BloomState state;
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
    required this.state,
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

  String _fmtDate(DateTime d) {
    const months = [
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
    return "${months[d.month - 1]} ${d.day}";
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          PhaseCard(
            title: "Menstruation",
            icon: Icons.water_drop,
            dateLabel: _fmtDate(menstruationStart),
            desc: menstruationActive
                ? "Day ${today.difference(menstruationStart).inDays + 1} of ${state.pLen}"
                : "${state.pLen} days",
            gradientColors: const [
              Color(0xFFFFD7D2),
              Color.fromARGB(255, 255, 138, 111),
            ],
            accentColor: const Color.fromARGB(255, 139, 14, 35),
            isActive: menstruationActive,
            onTap: () {
              onNavigateWithIntro(
                CycleInsightsScreen(
                  state: state,
                  dayNumber: menstruationActive
                      ? today.difference(cycleStart).inDays + 1
                      : menstruationStart.difference(cycleStart).inDays + 1,
                  phase: "Menstruation",
                ),
                "Menstruation",
                menstruationActive
                    ? "${state.pLen - (today.difference(menstruationStart).inDays + 1) + 1} Days Left"
                    : "${state.pLen} days",
              );
            },
          ),
          PhaseCard(
            title: "Follicular Phase",
            icon: Icons.spa,
            dateLabel: _fmtDate(follicularStart),
            desc: "Energy rising",
            gradientColors: const [
              Color(0xFFDCEFD3),
              Color.fromARGB(255, 170, 249, 114),
            ],
            accentColor: const Color(0xFF6BAA5C),
            isActive: follicularActive,
            onTap: () {
              onNavigateWithIntro(
                CycleInsightsScreen(
                  state: state,
                  dayNumber: menstruationActive
                      ? today.difference(cycleStart).inDays + 1
                      : menstruationStart.difference(cycleStart).inDays + 1,
                  phase: "Follicular Phase",
                ),
                "Follicular Phase",
                follicularActive
                    ? "${ovulationStart.difference(today).inDays} Days to Ovulation"
                    : "Energy rising",
              );
            },
          ),
          PhaseCard(
            title: "Ovulation",
            icon: Icons.auto_awesome,
            dateLabel: _fmtDate(ovulationStart),
            desc: "Peak fertility",
            gradientColors: const [
              Color(0xFFD9C7F0),
              Color.fromARGB(255, 189, 136, 250),
            ],
            accentColor: const Color(0xFF7B5EA7),
            isActive: ovulationActive,
            onTap: () {
              onNavigateWithIntro(
                CycleInsightsScreen(
                  state: state,
                  dayNumber: menstruationActive
                      ? today.difference(cycleStart).inDays + 1
                      : menstruationStart.difference(cycleStart).inDays + 1,
                  phase: "Ovulation",
                ),
                "Ovulation",
                ovulationActive
                    ? "${lutealStart.difference(today).inDays} Days Left"
                    : "Peak fertility",
              );
            },
          ),
          PhaseCard(
            title: "Luteal Phase",
            icon: Icons.nightlight_round,
            dateLabel: _fmtDate(lutealStart),
            desc: "Winding down",
            gradientColors: const [
              Color(0xFFCFE3E6),
              Color.fromARGB(255, 104, 237, 255),
            ],
            accentColor: const Color(0xFF4E8B93),
            isActive: lutealActive,
            onTap: () {
              onNavigateWithIntro(
                CycleInsightsScreen(
                  state: state,
                  dayNumber: menstruationActive
                      ? today.difference(cycleStart).inDays + 1
                      : menstruationStart.difference(cycleStart).inDays + 1,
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
    );
  }
}

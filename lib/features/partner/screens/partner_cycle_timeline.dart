import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../state/bloom_state.dart';
import '../../../models/partner_model.dart';
import 'package:provider/provider.dart';

class PartnerCycleTimeline extends StatefulWidget {
  const PartnerCycleTimeline({Key? key}) : super(key: key);
  @override
  State<PartnerCycleTimeline> createState() => _PartnerCycleTimelineState();
}

class _PartnerCycleTimelineState extends State<PartnerCycleTimeline> {
  late DateTime _focusMonth;
  static const _kPurple = Color(0xFF7C3AED);

  @override
  void initState() {
    super.initState();
    _focusMonth = DateTime(DateTime.now().year, DateTime.now().month);
  }

  PartnerData? get _data => context.read<BloomState>().partner.partnerData;
  String get _name => context.read<BloomState>().partner.partnerName ?? 'her';

  // Derive cycle info from partner data
  DateTime? get _lastPeriodStart {
    final d = _data;
    if (d == null) return null;
    return DateTime.now().subtract(Duration(days: d.cycleDay - 1));
  }

  String _phaseForDay(DateTime day) {
    final start = _lastPeriodStart;
    if (start == null) return 'unknown';
    final diff = day.difference(start).inDays;
    if (diff < 0 || diff >= 28) return 'unknown';
    if (diff < 5) return 'period';
    if (diff < 13) return 'follicular';
    if (diff < 16) return 'ovulation';
    return 'luteal';
  }

  Color _dayColor(String phase) {
    switch (phase) {
      case 'period': return const Color(0xFFFC5C82);
      case 'follicular': return const Color(0xFF10B981);
      case 'ovulation': return const Color(0xFFF59E0B);
      case 'luteal': return _kPurple;
      default: return Colors.transparent;
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final daysInMonth = DateUtils.getDaysInMonth(_focusMonth.year, _focusMonth.month);
    final firstWeekday = DateTime(_focusMonth.year, _focusMonth.month, 1).weekday % 7;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: _kPurple,
            foregroundColor: Colors.white,
            title: Text('Cycle Timeline', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, color: Colors.white)),
            actions: [
              Container(margin: const EdgeInsets.only(right: 16), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.visibility_rounded, size: 12, color: Colors.white.withValues(alpha: 0.8)),
                  const SizedBox(width: 5),
                  Text('Read only', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.white.withValues(alpha: 0.8))),
                ])),
            ],
            pinned: true,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Month navigation
                  Row(
                    children: [
                      IconButton(icon: const Icon(Icons.chevron_left_rounded, color: _kPurple), onPressed: () => setState(() => _focusMonth = DateTime(_focusMonth.year, _focusMonth.month - 1))),
                      Expanded(child: Center(child: Text(DateFormat('MMMM yyyy').format(_focusMonth), style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF1E1B2E))))),
                      IconButton(icon: const Icon(Icons.chevron_right_rounded, color: _kPurple), onPressed: () => setState(() => _focusMonth = DateTime(_focusMonth.year, _focusMonth.month + 1))),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Legend
                  Wrap(spacing: 12, runSpacing: 8, children: [
                    _LegendDot(color: const Color(0xFFFC5C82), label: 'Period'),
                    _LegendDot(color: const Color(0xFF10B981), label: 'Follicular'),
                    _LegendDot(color: const Color(0xFFF59E0B), label: 'Ovulation'),
                    _LegendDot(color: _kPurple, label: 'Luteal'),
                  ]),
                  const SizedBox(height: 20),

                  // Calendar grid
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20, offset: const Offset(0, 8))]),
                    child: Column(
                      children: [
                        // Day headers
                        Row(
                          children: ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'].map((d) =>
                            Expanded(child: Center(child: Text(d, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF9CA3AF)))))).toList(),
                        ),
                        const SizedBox(height: 8),
                        // Calendar days
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 1),
                          itemCount: firstWeekday + daysInMonth,
                          itemBuilder: (_, i) {
                            if (i < firstWeekday) return const SizedBox();
                            final day = i - firstWeekday + 1;
                            final date = DateTime(_focusMonth.year, _focusMonth.month, day);
                            final phase = _phaseForDay(date);
                            final isToday = DateUtils.isSameDay(date, DateTime.now());
                            final phaseColor = _dayColor(phase);
                            final hasPhase = phase != 'unknown';

                            return Container(
                              margin: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: isToday ? const Color(0xFF1E1B2E) : (hasPhase ? phaseColor.withValues(alpha: 0.15) : Colors.transparent),
                                shape: BoxShape.circle,
                                border: isToday ? null : (hasPhase ? Border.all(color: phaseColor.withValues(alpha: 0.4)) : null),
                              ),
                              child: Center(
                                child: Text('$day', style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: isToday || hasPhase ? FontWeight.w700 : FontWeight.w500,
                                  color: isToday ? Colors.white : (hasPhase ? phaseColor : const Color(0xFF374151)),
                                )),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Current phase info
                  if (_data != null) ...[
                    Text("${_name}'s Current Phase", style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF1E1B2E))),
                    const SizedBox(height: 14),
                    _PhaseInfoCard(data: _data!, name: _name),
                    const SizedBox(height: 20),

                    // Phase timeline visual
                    Text("28-Day Overview", style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF1E1B2E))),
                    const SizedBox(height: 14),
                    _CycleTimeline28(cycleDay: _data!.cycleDay),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});
  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 5),
      Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: const Color(0xFF6B7280))),
    ]);
  }
}

class _PhaseInfoCard extends StatelessWidget {
  final PartnerData data;
  final String name;
  const _PhaseInfoCard({required this.data, required this.name});

  String _phaseDesc(String phase) {
    switch (phase.toLowerCase()) {
      case 'period': return "Her body is shedding the uterine lining. She may feel cramping, bloating, and fatigue. Be gentle and supportive.";
      case 'follicular': return "Energy is rising as her body prepares for ovulation. She likely feels more motivated and positive.";
      case 'ovulation': return "Peak fertility window. She may feel more confident and social. Great time for meaningful connection.";
      case 'luteal': return "Post-ovulation phase. She may experience PMS symptoms — mood changes, bloating. Extra patience helps.";
      default: return "Cycle data is syncing…";
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(data.cyclePhase, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w800, color: const Color(0xFF7C3AED))),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFF0ECFF), borderRadius: BorderRadius.circular(12)),
            child: Text('Day ${data.cycleDay}', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, color: const Color(0xFF7C3AED)))),
        ]),
        const SizedBox(height: 12),
        Text(_phaseDesc(data.cyclePhase), style: GoogleFonts.plusJakartaSans(fontSize: 14, color: const Color(0xFF374151), height: 1.6)),
      ]),
    );
  }
}

class _CycleTimeline28 extends StatelessWidget {
  final int cycleDay;
  const _CycleTimeline28({required this.cycleDay});

  Color _colorForDay(int d) {
    if (d <= 5) return const Color(0xFFFC5C82);
    if (d <= 13) return const Color(0xFF10B981);
    if (d <= 16) return const Color(0xFFF59E0B);
    return const Color(0xFF7C3AED);
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          children: List.generate(28, (i) {
            final d = i + 1;
            final isCurrent = d == cycleDay;
            final color = _colorForDay(d);
            return Expanded(child: Container(
              height: isCurrent ? 28 : 18,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: isCurrent ? const Color(0xFF1E1B2E) : color.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(4),
                border: isCurrent ? Border.all(color: const Color(0xFF1E1B2E), width: 2) : null,
              ),
            ));
          }),
        ),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Day 1', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: const Color(0xFF9CA3AF))),
          Text('Today: Day $cycleDay', style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF1E1B2E))),
          Text('Day 28', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: const Color(0xFF9CA3AF))),
        ]),
      ]),
    );
  }
}

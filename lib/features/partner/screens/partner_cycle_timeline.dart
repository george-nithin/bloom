import 'package:animate_do/animate_do.dart';
import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../models/partner_model.dart';
import '../../../state/bloom_state.dart';
import '../../../state/partner_state.dart';
import '../../../theme/bloom_theme.dart';
import 'partner_pregnancy_view.dart';

enum PartnerMilestoneType {
  period,
  ovulation,
  luteal,
  appointment,
  pregnancyMilestone,
}

class PartnerCalendarMilestone {
  final String id;
  final DateTime date;
  final String title;
  final String subtitle;
  final PartnerMilestoneType type;
  final IconData icon;
  final Color accentColor;
  final Color iconBg;

  const PartnerCalendarMilestone({
    required this.id,
    required this.date,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.icon,
    required this.accentColor,
    required this.iconBg,
  });
}

/// Computes projected cycle phases, day-level partner support guidance, and
/// upcoming calendar milestones (period, ovulation, appointments, pregnancy)
/// without any gifting clutter.
class PartnerCalendarEngine {
  static const Color periodColor = BloomColors.primary;
  static const Color follicularColor = Color(0xFF4EB89B);
  static const Color ovulationColor = Color(0xFFE68A2E);
  static const Color lutealColor = Color(0xFFD96B8A);

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DayReproductiveState _resolvePartnerDay(
    DateTime date,
    PartnerData data, {
    DateTime? todayRef,
  }) {
    final todayCal = CalendarDate.fromDateTime(todayRef ?? DateTime.now());
    final targetCal = CalendarDate.fromDateTime(date);
    final cycleLength = data.cycleLength > 0 ? data.cycleLength.clamp(15, 90) : 28;
    final currentDay = data.cycleDay > 0 ? data.cycleDay : 1;
    final anchorStart = todayCal.subtractDays(currentDay - 1);
    final engine = ReproductiveHealthEngine(
      clock: FixedClock.onDate(todayCal.year, todayCal.month, todayCal.day),
    );
    final history = engine.normalize(
      ReproductiveInput(
        cycles: [
          RawCycleRecord(
            id: 'partner_anchor',
            startDateRaw: anchorStart.toIsoDateString(),
            endDateRaw: anchorStart.addDays(4).toIsoDateString(),
            recordedPeriodLength: 5,
            recordedCycleLength: cycleLength,
          ),
        ],
        fallbackCycleLength: cycleLength,
        fallbackPeriodLength: 5,
        pregnancy: PregnancyInput(isPregnant: data.isPregnant),
      ),
    );
    return engine.resolveDay(history, targetCal, asOf: todayCal);
  }

  static int cycleDayForDate(
    DateTime date,
    PartnerData data, {
    DateTime? todayRef,
  }) {
    if (data.isPregnant) return 1;
    final dayState = _resolvePartnerDay(date, data, todayRef: todayRef);
    return dayState.cycleDay.value ?? 1;
  }

  static String phaseForDate(
    DateTime date,
    PartnerData data, {
    DateTime? todayRef,
  }) {
    if (data.isPregnant) return 'pregnancy';
    final dayState = _resolvePartnerDay(date, data, todayRef: todayRef);
    return switch (dayState.phase.value) {
      CyclePhase.pregnant => 'pregnancy',
      CyclePhase.menstrual => 'period',
      CyclePhase.follicular => 'follicular',
      CyclePhase.ovulation || CyclePhase.fertileWindow => 'ovulation',
      CyclePhase.luteal || CyclePhase.latePeriod => 'luteal',
      CyclePhase.postpartum || CyclePhase.unknown || null => 'follicular',
    };
  }

  static Color phaseColor(String phase) {
    switch (phase) {
      case 'period':
        return periodColor;
      case 'follicular':
        return follicularColor;
      case 'ovulation':
        return ovulationColor;
      case 'luteal':
        return lutealColor;
      default:
        return periodColor;
    }
  }

  static Color phaseBg(String phase) {
    switch (phase) {
      case 'period':
        return const Color(0xFFFFEBF3);
      case 'follicular':
        return const Color(0xFFE7F7F2);
      case 'ovulation':
        return const Color(0xFFFFF3E4);
      case 'luteal':
        return const Color(0xFFFCEFF4);
      default:
        return const Color(0xFFFFEEF5);
    }
  }

  static IconData phaseIcon(String phase) {
    switch (phase) {
      case 'period':
        return Icons.water_drop_rounded;
      case 'follicular':
        return Icons.eco_rounded;
      case 'ovulation':
        return Icons.wb_sunny_rounded;
      case 'luteal':
        return Icons.nights_stay_rounded;
      case 'pregnancy':
        return Icons.child_friendly_rounded;
      default:
        return Icons.favorite_rounded;
    }
  }

  static String phaseTitle(String phase) {
    switch (phase) {
      case 'period':
        return 'Menstrual Phase';
      case 'follicular':
        return 'Follicular Phase';
      case 'ovulation':
        return 'Ovulation Window';
      case 'luteal':
        return 'Luteal Phase';
      case 'pregnancy':
        return 'Pregnancy Journey';
      default:
        return 'Cycle Sync';
    }
  }

  static String phaseSupportCopy(String phase, String partnerName) {
    switch (phase) {
      case 'period':
        return '$partnerName may have lower energy or cramps. A calm pace, warmth, and extra patience help most.';
      case 'follicular':
        return 'Energy and focus are steadily rising — a great window for walks, outings, or shared plans.';
      case 'ovulation':
        return 'Peak energy and social mood. Quality time together feels especially connected right now.';
      case 'luteal':
        return '$partnerName may feel more sensitive or tired as her cycle winds down. Warm reassurance goes far.';
      case 'pregnancy':
        return 'Check in gently on her comfort, rest, and upcoming prenatal appointments.';
      default:
        return 'Stay synced with $partnerName’s rhythm and check in warmly.';
    }
  }

  static List<PartnerCalendarMilestone> milestonesForMonth({
    required DateTime month,
    required PartnerData data,
    required PartnerPrivacySettings privacy,
    required String partnerName,
    DateTime? todayRef,
  }) {
    final today = _dateOnly(todayRef ?? DateTime.now());
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final items = <PartnerCalendarMilestone>[];

    // 1. Synced doctor appointments
    if (privacy.showAppointments) {
      for (final appt in data.appointments) {
        final d = _dateOnly(appt.dateTime);
        if (d.year == month.year && d.month == month.month) {
          items.add(
            PartnerCalendarMilestone(
              id: 'appt_${appt.id}',
              date: d,
              title: appt.title,
              subtitle: appt.location?.isNotEmpty == true
                  ? appt.location!
                  : 'Doctor appointment',
              type: PartnerMilestoneType.appointment,
              icon: Icons.medical_services_rounded,
              accentColor: follicularColor,
              iconBg: const Color(0xFFE7F7F2),
            ),
          );
        }
      }
    }

    // 2. Pregnancy mode milestones
    if (data.isPregnant && privacy.showPregnancy) {
      if (data.pregnancyDueDate != null && data.pregnancyDueDate!.isNotEmpty) {
        final due = DateTime.tryParse(data.pregnancyDueDate!);
        if (due != null && due.year == month.year && due.month == month.month) {
          items.add(
            PartnerCalendarMilestone(
              id: 'due_${due.toIso8601String()}',
              date: _dateOnly(due),
              title: 'Estimated Due Date',
              subtitle: 'Pregnancy milestone',
              type: PartnerMilestoneType.pregnancyMilestone,
              icon: Icons.child_friendly_rounded,
              accentColor: periodColor,
              iconBg: const Color(0xFFFFEBF3),
            ),
          );
        }
      }
      items.sort((a, b) => a.date.compareTo(b.date));
      return items;
    }

    // 3. Menstrual cycle milestones (purely cycle-focused, no gifting)
    if (!privacy.showCyclePhase) {
      items.sort((a, b) => a.date.compareTo(b.date));
      return items;
    }

    final cycleLength = data.cycleLength > 0 ? data.cycleLength : 28;
    final ovDay = (cycleLength - 14).clamp(10, cycleLength - 8);
    final lutealStartDay = (ovDay + 2).clamp(12, cycleLength);

    for (int dayNum = 1; dayNum <= daysInMonth; dayNum++) {
      final date = DateTime(month.year, month.month, dayNum);
      final cDay = cycleDayForDate(date, data, todayRef: today);

      if (cDay == 1) {
        items.add(
          PartnerCalendarMilestone(
            id: 'period_start_${date.toIso8601String()}',
            date: date,
            title: 'Estimated Period Start',
            subtitle: 'Menstrual phase begins (~5 days)',
            type: PartnerMilestoneType.period,
            icon: Icons.water_drop_rounded,
            accentColor: periodColor,
            iconBg: const Color(0xFFFFEBF3),
          ),
        );
      } else if (cDay == ovDay) {
        items.add(
          PartnerCalendarMilestone(
            id: 'ovulation_${date.toIso8601String()}',
            date: date,
            title: 'Estimated Ovulation Day',
            subtitle: 'Peak energy & fertile window',
            type: PartnerMilestoneType.ovulation,
            icon: Icons.wb_sunny_rounded,
            accentColor: ovulationColor,
            iconBg: const Color(0xFFFFF3E4),
          ),
        );
      } else if (cDay == lutealStartDay) {
        items.add(
          PartnerCalendarMilestone(
            id: 'luteal_${date.toIso8601String()}',
            date: date,
            title: 'Luteal Phase Begins',
            subtitle: 'Energy gently tapers • Extra warmth helps',
            type: PartnerMilestoneType.luteal,
            icon: Icons.nights_stay_rounded,
            accentColor: lutealColor,
            iconBg: const Color(0xFFFCEFF4),
          ),
        );
      }
    }

    items.sort((a, b) => a.date.compareTo(b.date));
    return items;
  }

  static String countdownLabel(DateTime eventDate, {DateTime? todayRef}) {
    final today = _dateOnly(todayRef ?? DateTime.now());
    final target = _dateOnly(eventDate);
    final diff = target.difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff > 1) return 'In $diff days';
    if (diff == -1) return 'Yesterday';
    return '${diff.abs()} days ago';
  }
}

/// Clean, cycle-focused Partner Calendar View with interactive phase calendar,
/// selected-day support insights, and upcoming dates/appointments (no gifting).
class PartnerCycleTimeline extends StatefulWidget {
  const PartnerCycleTimeline({super.key});

  @override
  State<PartnerCycleTimeline> createState() => _PartnerCycleTimelineState();
}

class _PartnerCycleTimelineState extends State<PartnerCycleTimeline> {
  late DateTime _focusMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusMonth = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  void _jumpToToday() {
    HapticFeedback.selectionClick();
    final now = DateTime.now();
    setState(() {
      _focusMonth = DateTime(now.year, now.month);
      _selectedDate = DateTime(now.year, now.month, now.day);
    });
  }

  @override
  Widget build(BuildContext context) {
    final partnerState = context.watch<PartnerState>();
    final bloomState = context.watch<BloomState>();
    final connection = partnerState.partner.partnerData != null
        ? partnerState.partner
        : bloomState.partner;
    final data = connection.partnerData;
    final privacy = connection.privacy;
    final partnerName = partnerState.partnerNickname.trim().isNotEmpty
        ? partnerState.partnerNickname.trim()
        : (connection.partnerName?.trim().isNotEmpty == true
            ? connection.partnerName!.trim()
            : 'Her');

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final isCurrentMonth =
        _focusMonth.year == today.year && _focusMonth.month == today.month;

    final isPregnancyMode =
        data != null && data.isPregnant && privacy.showPregnancy;

    final milestones = data == null
        ? const <PartnerCalendarMilestone>[]
        : PartnerCalendarEngine.milestonesForMonth(
            month: _focusMonth,
            data: data,
            privacy: privacy,
            partnerName: partnerName,
            todayRef: today,
          );

    final selectedPhase = data == null
        ? 'unknown'
        : PartnerCalendarEngine.phaseForDate(
            _selectedDate,
            data,
            todayRef: today,
          );

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FA),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF0F5),
              Color(0xFFFDF8FA),
              Color(0xFFFFFFFF),
            ],
            stops: [0.0, 0.35, 1.0],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── 1. Clean Top Header ──────────────────────────────
                      FadeInDown(
                        duration: const Duration(milliseconds: 300),
                        from: 8,
                        child: Row(
                          children: [
                            if (Navigator.canPop(context))
                              Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.05),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      size: 16,
                                      color: BloomColors.textDark,
                                    ),
                                  ),
                                ),
                              ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isPregnancyMode
                                        ? 'Pregnancy Calendar'
                                        : "$partnerName's Calendar",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.roboto(
                                      fontSize: 25,
                                      fontWeight: FontWeight.w800,
                                      color: BloomColors.textDark,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    data == null
                                        ? 'Connecting cycle schedule...'
                                        : (isPregnancyMode
                                            ? 'Week ${data.pregnancyWeek ?? 1} • Track appointments & milestones'
                                            : 'Tap any date to view phase & support guidance'),
                                    style: GoogleFonts.roboto(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF7B6B68),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!isCurrentMonth)
                              TextButton(
                                onPressed: _jumpToToday,
                                style: TextButton.styleFrom(
                                  foregroundColor: BloomColors.primary,
                                  backgroundColor: const Color(0xFFFFEBF3),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  'Today',
                                  style: GoogleFonts.roboto(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // ── 2. Modern Monthly Calendar Card ──────────────────
                      FadeInUp(
                        duration: const Duration(milliseconds: 340),
                        from: 10,
                        child: _PartnerCalendarCard(
                          focusMonth: _focusMonth,
                          selectedDate: _selectedDate,
                          today: today,
                          data: data,
                          privacy: privacy,
                          isPregnancyMode: isPregnancyMode,
                          milestones: milestones,
                          onPreviousMonth: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _focusMonth = DateTime(
                                _focusMonth.year,
                                _focusMonth.month - 1,
                              );
                            });
                          },
                          onNextMonth: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _focusMonth = DateTime(
                                _focusMonth.year,
                                _focusMonth.month + 1,
                              );
                            });
                          },
                          onSelectDate: (date) {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedDate = date);
                          },
                        ),
                      ),

                      const SizedBox(height: 18),

                      // ── 3. Selected Day Insight Card ─────────────────────
                      if (data == null)
                        _EmptyCalendarState(partnerName: partnerName)
                      else ...[
                        FadeInUp(
                          duration: const Duration(milliseconds: 360),
                          from: 10,
                          child: _SelectedDayDetailCard(
                            selectedDate: _selectedDate,
                            today: today,
                            phase: selectedPhase,
                            data: data,
                            privacy: privacy,
                            partnerName: partnerName,
                            onOpenPregnancy: isPregnancyMode
                                ? () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const PartnerPregnancyView(),
                                      ),
                                    )
                                : null,
                          ),
                        ),

                        const SizedBox(height: 22),

                        // ── 4. Upcoming Dates & Appointments ───────────────
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: BloomColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${DateFormat('MMMM').format(_focusMonth)} Dates (${milestones.length})',
                              style: GoogleFonts.roboto(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: BloomColors.textDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        if (milestones.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFF3E4EA),
                              ),
                            ),
                            child: Text(
                              'No milestones or appointments scheduled in ${DateFormat('MMMM').format(_focusMonth)}.',
                              style: GoogleFonts.roboto(
                                fontSize: 13,
                                color: const Color(0xFF7B6B68),
                              ),
                            ),
                          )
                        else
                          ...milestones.map((item) {
                            final isSelected =
                                DateUtils.isSameDay(item.date, _selectedDate);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _MilestoneRowCard(
                                item: item,
                                today: today,
                                isHighlighted: isSelected,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _selectedDate = item.date);
                                },
                              ),
                            );
                          }),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartnerCalendarCard extends StatelessWidget {
  final DateTime focusMonth;
  final DateTime selectedDate;
  final DateTime today;
  final PartnerData? data;
  final PartnerPrivacySettings privacy;
  final bool isPregnancyMode;
  final List<PartnerCalendarMilestone> milestones;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onSelectDate;

  const _PartnerCalendarCard({
    required this.focusMonth,
    required this.selectedDate,
    required this.today,
    required this.data,
    required this.privacy,
    required this.isPregnancyMode,
    required this.milestones,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelectDate,
  });

  @override
  Widget build(BuildContext context) {
    final daysInMonth =
        DateUtils.getDaysInMonth(focusMonth.year, focusMonth.month);
    final firstDayOfMonth = DateTime(focusMonth.year, focusMonth.month, 1);
    final leadingBlanks = firstDayOfMonth.weekday % 7;
    final prevMonth = DateTime(focusMonth.year, focusMonth.month - 1);
    final daysInPrevMonth =
        DateUtils.getDaysInMonth(prevMonth.year, prevMonth.month);
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;

    final appointmentDays = <int>{};
    for (final m in milestones) {
      if (m.type == PartnerMilestoneType.appointment ||
          m.type == PartnerMilestoneType.pregnancyMilestone) {
        appointmentDays.add(m.date.day);
      }
    }

    return Container(
      key: const ValueKey('partner_monthly_calendar_card'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFF5E3EA)),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.07),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Month switcher
          Row(
            children: [
              IconButton(
                onPressed: onPreviousMonth,
                icon: const Icon(
                  Icons.chevron_left_rounded,
                  color: BloomColors.textDark,
                ),
                splashRadius: 20,
              ),
              Expanded(
                child: Center(
                  child: Text(
                    DateFormat('MMMM yyyy').format(focusMonth),
                    style: GoogleFonts.roboto(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: onNextMonth,
                icon: const Icon(
                  Icons.chevron_right_rounded,
                  color: BloomColors.textDark,
                ),
                splashRadius: 20,
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Weekday header
          Row(
            children: const ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                .map(
                  (label) => Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFA89B94),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),

          // Day grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.04,
            ),
            itemCount: totalCells,
            itemBuilder: (context, index) {
              final dayOffset = index - leadingBlanks + 1;
              final isCurrentMonthDay =
                  dayOffset >= 1 && dayOffset <= daysInMonth;

              if (!isCurrentMonthDay) {
                final mutedDay = dayOffset < 1
                    ? daysInPrevMonth + dayOffset
                    : dayOffset - daysInMonth;
                return Center(
                  child: Text(
                    '$mutedDay',
                    style: GoogleFonts.roboto(
                      fontSize: 13,
                      color: const Color(0xFFD8CECA),
                    ),
                  ),
                );
              }

              final date = DateTime(focusMonth.year, focusMonth.month, dayOffset);
              final isToday = DateUtils.isSameDay(date, today);
              final isSelected = DateUtils.isSameDay(date, selectedDate);
              final hasAppointment = appointmentDays.contains(dayOffset);

              String? phase;
              if (data != null && !isPregnancyMode && privacy.showCyclePhase) {
                phase = PartnerCalendarEngine.phaseForDate(
                  date,
                  data!,
                  todayRef: today,
                );
              }

              Color? fillColor;
              Color textColor = BloomColors.textDark;
              Color? dotColor;

              if (isSelected) {
                fillColor = BloomColors.primary;
                textColor = Colors.white;
              } else if (phase == 'period') {
                fillColor = const Color(0xFFFFE6F0);
                textColor = BloomColors.primary;
                dotColor = PartnerCalendarEngine.periodColor;
              } else if (phase == 'ovulation') {
                fillColor = const Color(0xFFFFF3E2);
                textColor = PartnerCalendarEngine.ovulationColor;
                dotColor = PartnerCalendarEngine.ovulationColor;
              } else if (phase == 'follicular') {
                dotColor = PartnerCalendarEngine.follicularColor;
              } else if (phase == 'luteal') {
                dotColor = PartnerCalendarEngine.lutealColor.withValues(alpha: 0.6);
              }

              if (hasAppointment && !isSelected) {
                dotColor = PartnerCalendarEngine.follicularColor;
              }

              return GestureDetector(
                key: ValueKey('partner_calendar_day_$dayOffset'),
                onTap: () => onSelectDate(date),
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: fillColor ?? Colors.transparent,
                      border: isToday && !isSelected
                          ? Border.all(
                              color: BloomColors.primary,
                              width: 1.8,
                            )
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$dayOffset',
                          style: GoogleFonts.roboto(
                            fontSize: 13.5,
                            fontWeight: isSelected || isToday || phase == 'period'
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: textColor,
                          ),
                        ),
                        if (dotColor != null && !isSelected) ...[
                          const SizedBox(height: 2),
                          Container(
                            width: 4.5,
                            height: 4.5,
                            decoration: BoxDecoration(
                              color: dotColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF3E8EC)),
          const SizedBox(height: 12),

          // Legend
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 6,
            children: isPregnancyMode
                ? const [
                    _LegendItem(
                      color: PartnerCalendarEngine.follicularColor,
                      label: 'Appointments',
                    ),
                    _LegendItem(
                      color: PartnerCalendarEngine.periodColor,
                      label: 'Milestones',
                    ),
                  ]
                : const [
                    _LegendItem(
                      color: PartnerCalendarEngine.periodColor,
                      label: 'Period',
                    ),
                    _LegendItem(
                      color: PartnerCalendarEngine.follicularColor,
                      label: 'Follicular',
                    ),
                    _LegendItem(
                      color: PartnerCalendarEngine.ovulationColor,
                      label: 'Ovulation',
                    ),
                    _LegendItem(
                      color: PartnerCalendarEngine.lutealColor,
                      label: 'Luteal',
                    ),
                  ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.roboto(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF7B6B68),
          ),
        ),
      ],
    );
  }
}

class _SelectedDayDetailCard extends StatelessWidget {
  final DateTime selectedDate;
  final DateTime today;
  final String phase;
  final PartnerData data;
  final PartnerPrivacySettings privacy;
  final String partnerName;
  final VoidCallback? onOpenPregnancy;

  const _SelectedDayDetailCard({
    required this.selectedDate,
    required this.today,
    required this.phase,
    required this.data,
    required this.privacy,
    required this.partnerName,
    this.onOpenPregnancy,
  });

  @override
  Widget build(BuildContext context) {
    final accent = PartnerCalendarEngine.phaseColor(phase);
    final bg = PartnerCalendarEngine.phaseBg(phase);
    final icon = PartnerCalendarEngine.phaseIcon(phase);
    final title = privacy.showCyclePhase || data.isPregnant
        ? PartnerCalendarEngine.phaseTitle(phase)
        : 'Private Schedule';
    final copy = privacy.showCyclePhase || data.isPregnant
        ? PartnerCalendarEngine.phaseSupportCopy(phase, partnerName)
        : '$partnerName has kept detailed cycle phases private.';
    final dateHeader = DateUtils.isSameDay(selectedDate, today)
        ? 'Today • ${DateFormat('EEE, MMM d').format(selectedDate)}'
        : DateFormat('EEEE, MMM d').format(selectedDate);

    return Container(
      key: const ValueKey('partner_selected_day_detail_card'),
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateHeader,
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: GoogleFonts.roboto(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: BloomColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              if (onOpenPregnancy != null)
                TextButton(
                  onPressed: onOpenPregnancy,
                  style: TextButton.styleFrom(
                    foregroundColor: accent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                  ),
                  child: Text(
                    'Details',
                    style: GoogleFonts.roboto(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            copy,
            style: GoogleFonts.roboto(
              fontSize: 13.5,
              color: const Color(0xFF5D4E4A),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _MilestoneRowCard extends StatelessWidget {
  final PartnerCalendarMilestone item;
  final DateTime today;
  final bool isHighlighted;
  final VoidCallback onTap;

  const _MilestoneRowCard({
    required this.item,
    required this.today,
    required this.isHighlighted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final monthAbbr = DateFormat('MMM').format(item.date).toUpperCase();
    final dayNumber = '${item.date.day}';
    final countdown = PartnerCalendarEngine.countdownLabel(
      item.date,
      todayRef: today,
    );

    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 56,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isHighlighted
                    ? item.accentColor
                    : const Color(0xFFF3E4EA),
                width: isHighlighted ? 1.5 : 1.0,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  monthAbbr,
                  style: GoogleFonts.roboto(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFA89B94),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  dayNumber,
                  style: GoogleFonts.roboto(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: item.accentColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isHighlighted
                      ? item.accentColor
                      : const Color(0xFFF3E4EA),
                  width: isHighlighted ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: item.iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(item.icon, color: item.accentColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.roboto(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: BloomColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.roboto(
                            fontSize: 12,
                            color: const Color(0xFF7B6B68),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: item.iconBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      countdown,
                      style: GoogleFonts.roboto(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: item.accentColor,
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
}

class _EmptyCalendarState extends StatelessWidget {
  final String partnerName;

  const _EmptyCalendarState({required this.partnerName});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF3E4EA)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.calendar_month_rounded,
            size: 34,
            color: BloomColors.primary,
          ),
          const SizedBox(height: 10),
          Text(
            'Syncing $partnerName’s calendar',
            style: GoogleFonts.roboto(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Once connected, cycle phases and upcoming dates will appear here.',
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 12.5,
              color: const Color(0xFF7B6B68),
            ),
          ),
        ],
      ),
    );
  }
}

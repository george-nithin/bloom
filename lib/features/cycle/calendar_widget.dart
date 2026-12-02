import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../state/bloom_state.dart';
import '../../../state/cycle_state.dart';
import '../../../theme/cycle_colors.dart';
import 'cycle_repository.dart';
import 'cycle_engine.dart';
import 'act_period_symptom_log.dart';
import 'act_day_details.dart';
import 'package:provider/provider.dart';

class CalendarWidget extends StatefulWidget {
  final CycleRepository repository;
  final VoidCallback onStateChanged;
  final bool isPregnancyMode;

  const CalendarWidget({
    super.key,
    required this.repository,
    required this.onStateChanged,
    required this.isPregnancyMode});

  @override
  State<CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<CalendarWidget> {
  DateTime _currentMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    widget.repository.addListener(_onRepoChange);
  }

  @override
  void didUpdateWidget(CalendarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      oldWidget.repository.removeListener(_onRepoChange);
      widget.repository.addListener(_onRepoChange);
    }
  }

  @override
  void dispose() {
    widget.repository.removeListener(_onRepoChange);
    super.dispose();
  }

  void _onRepoChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final bloomState = context.watch<BloomState>();
    final pregnancyStartDate = bloomState.pregnancyStartDate;
    final dailyLogsMap = bloomState.dailyLogs;
    final now = DateTime.now();
    final int daysInMonth = DateUtils.getDaysInMonth(
      _currentMonth.year,
      _currentMonth.month,
    );
    final DateTime firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final int firstOffset = firstDay.weekday % 7;

    final isCurrentMonthNow =
        _currentMonth.year == now.year &&
        _currentMonth.month == now.month;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: CycleColors.borderLightGray),
        boxShadow: [
          BoxShadow(
            color: CycleColors.textDark.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Month navigation header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    DateFormat('MMMM').format(_currentMonth),
                    style: GoogleFonts.roboto(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: CycleColors.textDark,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    DateFormat('yyyy').format(_currentMonth),
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: CycleColors.textGray,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  if (!isCurrentMonthNow)
                    GestureDetector(
                      onTap: () =>
                          setState(() => _currentMonth = DateTime.now()),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: CycleColors.veryLightPink,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: CycleColors.borderPink),
                        ),
                        child: Text(
                          'Today',
                          style: GoogleFonts.roboto(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: CycleColors.primary,
                          ),
                        ),
                      ),
                    ),
                  GestureDetector(
                    onTap: () => setState(
                      () => _currentMonth = DateTime(
                        _currentMonth.year,
                        _currentMonth.month - 1,
                      ),
                    ),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: CycleColors.bgCream,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: CycleColors.textDark,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () => setState(
                      () => _currentMonth = DateTime(
                        _currentMonth.year,
                        _currentMonth.month + 1,
                      ),
                    ),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: CycleColors.bgCream,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        color: CycleColors.textDark,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Weekday labels capsule bar
          Container(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
            decoration: BoxDecoration(
              color: CycleColors.bgLightCream,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['S', 'M', 'T', 'W', 'T', 'F', 'S'].map((d) {
                return Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: GoogleFonts.roboto(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: (d == 'S')
                            ? CycleColors.primary
                            : CycleColors.textBrown,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),

          // Month grid isolated in RepaintBoundary for smooth scrolling
          RepaintBoundary(
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: daysInMonth + firstOffset,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 2,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (context, index) {
                if (index < firstOffset) return const SizedBox.shrink();
                final day = index - firstOffset + 1;
                return _buildDayCell(
                  day,
                  pregnancyStartDate: pregnancyStartDate,
                  dailyLogsMap: dailyLogsMap,
                );
              },
            ),
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: CycleColors.borderLightGray),
          const SizedBox(height: 12),

          // Legend inside the card
          _buildCalendarLegend(),
        ],
      ),
    );
  }

  Widget _buildDayCell(
    int day, {
    required DateTime? pregnancyStartDate,
    required Map<String, dynamic> dailyLogsMap,
  }) {
    final date = DateTime(_currentMonth.year, _currentMonth.month, day);
    final dateStr =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

    // Retrieve state from our CycleEngine lookup
    final CalendarDayState dayState = widget.repository.getDayState(date);

    Color bgColor = Colors.transparent;
    Gradient? bgGradient;
    Color textColor = CycleColors.textDark;
    BoxBorder? border;
    List<BoxShadow>? shadows;
    String statusIcon = '';

    bool isPregnancyWeekStart = false;
    if (widget.isPregnancyMode && pregnancyStartDate != null) {
      final dUtc = DateTime.utc(date.year, date.month, date.day);
      final pUtc = DateTime.utc(
        pregnancyStartDate.year,
        pregnancyStartDate.month,
        pregnancyStartDate.day,
      );
      final elapsed = dUtc.difference(pUtc).inDays;
      isPregnancyWeekStart = elapsed >= 0 && elapsed % 7 == 0;
    }

    if (!widget.isPregnancyMode) {
      if (dayState.isOvulation) {
        bgGradient = CycleColors.ovulationGradient;
        textColor = Colors.white;
        shadows = [
          BoxShadow(
            color: CycleColors.purple.withValues(alpha: 0.35),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ];
      } else if (dayState.isFertile) {
        bgColor = CycleColors.veryLightPink;
        textColor = CycleColors.primary;
        border = Border.all(color: CycleColors.borderPink, width: 1);
      } else if (dayState.isLoggedPeriod) {
        bgGradient = CycleColors.painGradient;
        textColor = Colors.white;
        shadows = [
          BoxShadow(
            color: CycleColors.primary.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ];
      } else if (dayState.isPredictedPeriod) {
        bgColor = CycleColors.bgPurple;
        border = Border.all(
          color: CycleColors.lightPurple.withValues(alpha: 0.8),
          width: 1.5,
        );
        textColor = CycleColors.darkPurple;
      } else if (dayState.isPMS) {
        bgColor = CycleColors.lightOrange;
        textColor = CycleColors.darkOrange;
      }
    } else if (dayState.isPregnancy) {
      bgColor = isPregnancyWeekStart
          ? CycleColors.lightPurple
          : CycleColors.bgPurple;
      if (isPregnancyWeekStart) textColor = Colors.white;
    }

    if (dayState.isToday) {
      if (dayState.isLoggedPeriod || dayState.isOvulation) {
        border = Border.all(color: Colors.white, width: 2.2);
      } else {
        border = Border.all(color: CycleColors.primary, width: 2.0);
      }
    }

    if (!widget.isPregnancyMode) {
      if (dayState.isOvulation) {
        statusIcon = '🥚';
      } else if (dayState.isFertile) {
        statusIcon = '💗';
      } else if (dayState.isLoggedPeriod) {
        statusIcon = '🩸';
      } else if (dayState.isPMS) {
        statusIcon = '⚡';
      } else if (dayState.isPredictedPeriod) {
        statusIcon = '🩸';
      }
    } else if (dayState.isPregnancy && isPregnancyWeekStart) {
      statusIcon = '👶';
    }

    // O(1) map lookup instead of O(C) getDailyLog scan per day cell
    final dailyLog = dailyLogsMap[dateStr];
    final hasLog = dailyLog != null &&
        (dailyLog.medicines.isNotEmpty ||
        (dailyLog.waterIntake != null && dailyLog.waterIntake! > 0) ||
        dailyLog.mood != null ||
        dailyLog.symptoms.isNotEmpty ||
        dailyLog.notes.isNotEmpty);

    return GestureDetector(
      onTap: () {
        if (!widget.isPregnancyMode && dayState.isLoggedPeriod) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  PeriodSymptomLogScreen(date: date),
            ),
          ).then((_) => widget.onStateChanged());
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  DayDetailsScreen(dateStr: dateStr),
            ),
          ).then((_) => widget.onStateChanged());
        }
      },
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: bgGradient == null ? bgColor : null,
                    gradient: bgGradient,
                    borderRadius: BorderRadius.circular(10),
                    border: border,
                    boxShadow: shadows,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$day',
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      fontWeight:
                          (bgColor != Colors.transparent ||
                              bgGradient != null ||
                              dayState.isToday)
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                ),
                if (hasLog)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: CycleColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                if (dayState.hasEvent)
                  Positioned(
                    top: 2,
                    left: 2,
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: CycleColors.coral,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                if (dayState.isIrregular && dayState.isLoggedPeriod)
                  Positioned(
                    bottom: 1,
                    left: 1,
                    child: Text(
                      '⚠️',
                      style: GoogleFonts.roboto(fontSize: 7),
                    ),
                  ),
              ],
            ),
            if (statusIcon.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Text(
                  statusIcon,
                  style: GoogleFonts.roboto(fontSize: 8),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarLegend() {
    if (widget.isPregnancyMode) {
      return _legendRow([
        _legendItem(
          'Today',
          border: Border.all(color: CycleColors.primary, width: 2),
        ),
        _legendItem('Preg. day', color: CycleColors.bgPurple),
        _legendItem('Week start', color: CycleColors.lightPurple),
      ]);
    }
    // Check if any cycles are irregular for the legend
    final hasIrregular = context.read<BloomState>().cycles.any((c) => c.isIrregular == true);
    return Column(
      children: [
        _legendRow([
          _legendItem(
            'Today',
            border: Border.all(color: CycleColors.primary, width: 2),
          ),
          _legendItem('Ovulation', color: CycleColors.purple),
          _legendItem('Fertile', color: CycleColors.lightPink),
        ]),
        const SizedBox(height: 6),
        _legendRow([
          _legendItem('Logged period', color: CycleColors.primary),
          _legendItem(
            'Predicted',
            border: Border.all(
              color: CycleColors.lightPurple.withValues(alpha: 0.8),
              width: 1.5,
            ),
          ),
          _legendItem('PMS', color: CycleColors.lightOrange),
        ]),
        if (hasIrregular) ...[
          const SizedBox(height: 6),
          _legendRow([
            _legendItem('Irregular ⚠️', color: CycleColors.coral),
          ]),
        ],
      ],
    );
  }

  Widget _legendRow(List<Widget> items) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 6,
      children: items,
    );
  }

  Widget _legendItem(String label, {Color? color, BoxBorder? border}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color ?? Colors.transparent,
            shape: BoxShape.circle,
            border: border,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.roboto(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: CycleColors.textBrown,
          ),
        ),
      ],
    );
  }
}

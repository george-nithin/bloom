import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../state/bloom_state.dart';
import '../../../theme/cycle_colors.dart';
import 'cycle_repository.dart';
import 'calendar_day_state.dart';
import 'act_period_symptom_log.dart';
import 'act_day_details.dart';
import 'package:provider/provider.dart';

enum _CalendarBand {
  none,
  loggedPeriod,
  fertile,
  predictedPeriod,
  pms,
  pregnancy,
}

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
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    final today = widget.repository.state.currentReproductiveDate;
    _currentMonth = DateTime(today.year, today.month, today.day);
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
    final dailyLogsMap = bloomState.dailyLogs;
    final todayCal = bloomState.currentReproductiveDate;
    final int daysInMonth = DateUtils.getDaysInMonth(
      _currentMonth.year,
      _currentMonth.month,
    );
    final DateTime firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final int firstOffset = firstDay.weekday % 7;

    final isCurrentMonthNow =
        _currentMonth.year == todayCal.year &&
        _currentMonth.month == todayCal.month;

    // Precompute authoritative day states once for the visible month so
    // adjacent days can seamlessly merge into continuous pill bands.
    final List<CalendarDayState> monthStates = List.generate(
      daysInMonth,
      (i) => widget.repository.getDayState(
        DateTime(_currentMonth.year, _currentMonth.month, i + 1),
      ),
    );
    final int totalCells = daysInMonth + firstOffset;
    final int weekCount = (totalCells / 7).ceil();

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
                      onTap: () => setState(
                        () => _currentMonth = DateTime(
                          todayCal.year,
                          todayCal.month,
                          todayCal.day,
                        ),
                      ),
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

          // Month grid isolated in RepaintBoundary for smooth scrolling.
          // Rendered as 7-column week rows so consecutive same-category dates
          // merge into seamless horizontal capsule backgrounds.
          RepaintBoundary(
            child: Column(
              children: List.generate(weekCount, (weekIdx) {
                return Padding(
                  padding: EdgeInsets.only(bottom: weekIdx < weekCount - 1 ? 6 : 0),
                  child: Row(
                    children: List.generate(7, (col) {
                      final cellIdx = weekIdx * 7 + col;
                      if (cellIdx < firstOffset || cellIdx >= totalCells) {
                        return const Expanded(child: SizedBox(height: 48));
                      }
                      final day = cellIdx - firstOffset + 1;
                      final dayState = monthStates[day - 1];
                      final myBand = _bandCategory(dayState);
                      final bool connectLeft = myBand != _CalendarBand.none &&
                          col > 0 &&
                          day > 1 &&
                          _bandCategory(monthStates[day - 2]) == myBand;
                      final bool connectRight = myBand != _CalendarBand.none &&
                          col < 6 &&
                          day < daysInMonth &&
                          _bandCategory(monthStates[day]) == myBand;

                      return Expanded(
                        child: _buildDayCell(
                          day,
                          dayState: dayState,
                          band: myBand,
                          connectLeft: connectLeft,
                          connectRight: connectRight,
                          dailyLogsMap: dailyLogsMap,
                        ),
                      );
                    }),
                  ),
                );
              }),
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

  _CalendarBand _bandCategory(CalendarDayState dayState) {
    if (widget.isPregnancyMode) {
      return dayState.isPregnancy ? _CalendarBand.pregnancy : _CalendarBand.none;
    }
    if (dayState.isOvulation || dayState.isFertile) {
      return _CalendarBand.fertile;
    }
    if (dayState.isLoggedPeriod) return _CalendarBand.loggedPeriod;
    if (dayState.isPredictedPeriod) return _CalendarBand.predictedPeriod;
    if (dayState.isPMS) return _CalendarBand.pms;
    return _CalendarBand.none;
  }

  Widget _buildDayCell(
    int day, {
    required CalendarDayState dayState,
    required _CalendarBand band,
    required bool connectLeft,
    required bool connectRight,
    required Map<String, dynamic> dailyLogsMap,
  }) {
    final date = DateTime(_currentMonth.year, _currentMonth.month, day);
    final dateStr =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

    // Seamless horizontal pill background for consecutive same-category dates
    Color bandColor = Colors.transparent;
    Gradient? bandGradient;
    Color textColor = CycleColors.textDark;
    String statusIcon = '';

    final bool isPregnancyWeekStart =
        widget.isPregnancyMode && dayState.isPregnancyWeekStart;

    switch (band) {
      case _CalendarBand.loggedPeriod:
        // Vertical gradient ensures zero horizontal seam across adjacent days
        bandGradient = const LinearGradient(
          colors: [CycleColors.coral, CycleColors.primary],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
        textColor = Colors.white;
        break;
      case _CalendarBand.fertile:
        bandColor = CycleColors.veryLightPink;
        textColor = dayState.isOvulation ? Colors.white : CycleColors.primary;
        break;
      case _CalendarBand.predictedPeriod:
        bandColor = CycleColors.bgPurple;
        textColor = CycleColors.darkPurple;
        break;
      case _CalendarBand.pms:
        bandColor = CycleColors.lightOrange;
        textColor = CycleColors.darkOrange;
        break;
      case _CalendarBand.pregnancy:
        bandColor = CycleColors.bgPurple;
        textColor = isPregnancyWeekStart ? Colors.white : CycleColors.textDark;
        break;
      case _CalendarBand.none:
        break;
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

    final bool hasBand = band != _CalendarBand.none;
    final bool hasSpecialHighlightCircle =
        (!widget.isPregnancyMode && dayState.isOvulation) ||
        isPregnancyWeekStart;

    final BorderRadius bandRadius = BorderRadius.horizontal(
      left: connectLeft ? Radius.zero : const Radius.circular(18),
      right: connectRight ? Radius.zero : const Radius.circular(18),
    );
    final EdgeInsets bandMargin = EdgeInsets.only(
      left: connectLeft ? 0 : 4,
      right: connectRight ? 0 : 4,
    );

    final Color? todayRingColor = dayState.isToday
        ? ((dayState.isLoggedPeriod ||
                dayState.isOvulation ||
                isPregnancyWeekStart)
            ? Colors.white
            : CycleColors.primary)
        : null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: double.infinity,
            height: 36,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Continuous pill background for consecutive same-category dates
                if (hasBand)
                  Positioned.fill(
                    child: Container(
                      margin: bandMargin,
                      decoration: BoxDecoration(
                        color: bandGradient == null ? bandColor : null,
                        gradient: bandGradient,
                        borderRadius: bandRadius,
                      ),
                    ),
                  )
                else if (hasLog || dayState.hasEvent)
                  // Subtle circular tint for single event/log days (like ref)
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: CycleColors.bgCream,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: CycleColors.borderLightGray,
                        width: 1,
                      ),
                    ),
                  ),

                // Special single-day highlight circle (Ovulation / Pregnancy week start)
                if (hasSpecialHighlightCircle)
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: !widget.isPregnancyMode && dayState.isOvulation
                          ? CycleColors.ovulationGradient
                          : null,
                      color: isPregnancyWeekStart
                          ? CycleColors.lightPurple
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: CycleColors.purple.withValues(alpha: 0.30),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),

                // Today ring
                if (todayRingColor != null)
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: todayRingColor, width: 2.0),
                    ),
                  ),

                // Day number
                Text(
                  '$day',
                  style: GoogleFonts.roboto(
                    fontSize: 12.5,
                    fontWeight: (hasBand || dayState.isToday)
                        ? FontWeight.bold
                        : FontWeight.w500,
                    color: textColor,
                  ),
                ),

                if (hasLog)
                  Positioned(
                    top: 3,
                    right: connectRight ? 4 : 7,
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: (band == _CalendarBand.loggedPeriod ||
                                dayState.isOvulation)
                            ? Colors.white
                            : CycleColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                if (dayState.hasEvent)
                  Positioned(
                    top: 3,
                    left: connectLeft ? 4 : 7,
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
                    left: connectLeft ? 3 : 6,
                    child: Text(
                      '⚠️',
                      style: GoogleFonts.roboto(fontSize: 7),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 12,
            child: statusIcon.isNotEmpty
                ? Center(
                    child: Text(
                      statusIcon,
                      style: GoogleFonts.roboto(fontSize: 8),
                      textAlign: TextAlign.center,
                    ),
                  )
                : null,
          ),
        ],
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

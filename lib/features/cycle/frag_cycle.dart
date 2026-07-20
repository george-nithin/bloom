import '../../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/cycle.dart';
import '../../state/bloom_state.dart';
import '../../utils/fertility_utils.dart';
import 'package:intl/intl.dart';
import 'act_day_details.dart';
import 'act_log_history.dart';
import 'act_irregularity_analysis.dart';
import 'act_fertility_chances.dart';

class CycleTab extends StatefulWidget {
  final BloomState state;
  const CycleTab({Key? key, required this.state}) : super(key: key);

  @override
  State<CycleTab> createState() => _CycleTabState();
}

class _CycleTabState extends State<CycleTab> {
  String _activeFilter = 'All';
  DateTime _currentMonth = DateTime.now();
  bool _periodConfirmationDismissed = false;

  @override
  void initState() {
    super.initState();
  }

  // ─── Helpers ────────────────────────────────────────────────────────────

  bool get _isPregnancyMode => widget.state.isPregnant;

  int? get _daysUntilPeriod {
    final next = widget.state.getNextPredictedPeriodDate();
    if (next == null) return null;
    return next.difference(DateTime.now()).inDays;
  }

  bool get _shouldShowPeriodConfirmation {
    if (_periodConfirmationDismissed) return false;
    if (_isPregnancyMode) return false;
    final next = widget.state.getNextPredictedPeriodDate();
    if (next == null) return false;
    final diff = next.difference(DateTime.now()).inDays;
    return diff >= 0 && diff <= 2;
  }

  // ─── Log Period Dialog ───────────────────────────────────────────────────

  void _showLogPeriodDialog() {
    DateTime? selectedStart;
    DateTime? selectedEnd;
    DateTime dialogMonth = DateTime.now();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setDialogState) {
          int daysInMonth = DateUtils.getDaysInMonth(dialogMonth.year, dialogMonth.month);
          DateTime firstDay = DateTime(dialogMonth.year, dialogMonth.month, 1);
          int firstOffset = firstDay.weekday == 7 ? 0 : firstDay.weekday;

          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Log Period', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
                      GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: const Icon(Icons.close, color: Color(0xFFA89B94)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    selectedStart == null
                        ? 'Tap the start date of your period'
                        : selectedEnd == null
                            ? 'Now tap the end date'
                            : '${DateFormat("MMM d").format(selectedStart!)} → ${DateFormat("MMM d").format(selectedEnd!)}',
                    style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFFA89B94)),
                  ),
                  const SizedBox(height: 16),
                  // Month navigation
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => setDialogState(() {
                          dialogMonth = DateTime(dialogMonth.year, dialogMonth.month - 1);
                        }),
                        child: const Icon(Icons.chevron_left, color: Color(0xFFA89B94)),
                      ),
                      Text(DateFormat('MMMM yyyy').format(dialogMonth),
                          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
                      GestureDetector(
                        onTap: () => setDialogState(() {
                          dialogMonth = DateTime(dialogMonth.year, dialogMonth.month + 1);
                        }),
                        child: const Icon(Icons.chevron_right, color: Color(0xFFA89B94)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Weekday headers
                  Row(
                    children: ['S', 'M', 'T', 'W', 'T', 'F', 'S'].map((d) {
                      return Expanded(
                        child: Center(
                          child: Text(d, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xFFA89B94))),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 6),
                  // Grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: daysInMonth + firstOffset,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 2,
                      childAspectRatio: 1.1,
                    ),
                    itemBuilder: (_, index) {
                      if (index < firstOffset) return const SizedBox.shrink();
                      final day = index - firstOffset + 1;
                      final date = DateTime(dialogMonth.year, dialogMonth.month, day);
                      final isSelected = selectedStart != null && selectedEnd != null &&
                          !date.isBefore(selectedStart!) && !date.isAfter(selectedEnd!);
                      final isStart = selectedStart != null &&
                          date.year == selectedStart!.year &&
                          date.month == selectedStart!.month &&
                          date.day == selectedStart!.day;
                      final isEnd = selectedEnd != null &&
                          date.year == selectedEnd!.year &&
                          date.month == selectedEnd!.month &&
                          date.day == selectedEnd!.day;
                      final isToday = date.year == DateTime.now().year &&
                          date.month == DateTime.now().month &&
                          date.day == DateTime.now().day;

                      Color bg = Colors.transparent;
                      Color textC = const Color(0xFF2D1B14);
                      BoxBorder? border;

                      if (isStart || isEnd) {
                        bg = const Color(0xFFFC5C82);
                        textC = Colors.white;
                      } else if (isSelected) {
                        bg = const Color(0xFFFFE4EC);
                        textC = const Color(0xFFFC5C82);
                      }
                      if (isToday && !isStart && !isEnd) {
                        border = Border.all(color: const Color(0xFF2D1B14), width: 1.5);
                      }

                      return GestureDetector(
                        onTap: () {
                          setDialogState(() {
                            if (selectedStart == null) {
                              selectedStart = date;
                            } else if (selectedEnd == null) {
                              if (date.isBefore(selectedStart!)) {
                                selectedEnd = selectedStart;
                                selectedStart = date;
                              } else {
                                selectedEnd = date;
                              }
                            } else {
                              selectedStart = date;
                              selectedEnd = null;
                            }
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: bg,
                            shape: BoxShape.circle,
                            border: border,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$day',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: (isStart || isEnd || isSelected) ? FontWeight.bold : FontWeight.normal,
                              color: textC,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFF0E0DA)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text('Cancel', style: GoogleFonts.inter(color: const Color(0xFFA89B94), fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: (selectedStart != null && selectedEnd != null)
                              ? () {
                                  final diff = selectedEnd!.difference(selectedStart!).inDays + 1;
                                  widget.state.addOrUpdateCycle(Cycle(
                                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                                    startDate: selectedStart!.toIso8601String().split('T')[0],
                                    endDate: selectedEnd!.toIso8601String().split('T')[0],
                                    periodLength: diff,
                                    createdAt: DateTime.now().toIso8601String(),
                                  ));
                                  Navigator.pop(ctx);
                                  setState(() {});
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Period logged! 🩸')),
                                  );
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFC5C82),
                            disabledBackgroundColor: const Color(0xFFFFD6E3),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text('Save Period', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        });
      },
    ).then((_) => setState(() {}));
  }

  // ─── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // ── Upcoming period banner ──
              if (!_isPregnancyMode)
                _buildUpcomingPeriodBanner(),

              // ── Period confirmation prompt ──
              if (_shouldShowPeriodConfirmation) ...[
                _buildPeriodConfirmationCard(),
                const SizedBox(height: 16),
              ],

              // ── Calendar ──
              _buildCalendar(),
              const SizedBox(height: 12),

              // ── Legend ──
              _buildCalendarLegend(),
              const SizedBox(height: 20),

              // ── Action buttons ──
              _buildActionButtons(),
              const SizedBox(height: 16),

              // ── Filters (non-pregnancy) ──
              if (!_isPregnancyMode) ...[
                _buildFilters(),
                const SizedBox(height: 20),
              ],

              // ── Stats section ──
              _buildCycleStats(),
              const SizedBox(height: 24),

              // ── Recent Log History preview ──
              _buildRecentLogHistory(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }



  // ─── Upcoming Period Banner ───────────────────────────────────────────────

  Widget _buildUpcomingPeriodBanner() {
    final days = _daysUntilPeriod;
    if (days == null || days > 7 || days < 0) return const SizedBox.shrink();

    String message;
    if (days == 0) message = 'Your period may start today.';
    else if (days == 1) message = 'Your period is expected tomorrow.';
    else message = 'Your period is expected in $days days.';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFF0E5), Color(0xFFFFE4D0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFFCBA0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('🩸', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(message,
                      style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF8B4A1E))),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('Preparation tips:', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFFB06020))),
            const SizedBox(height: 4),
            ...[
              '🛍️ Stock up on period supplies',
              '💊 Have pain relief on hand',
              '🛁 Schedule some self-care time',
              '🥗 Eat iron-rich foods',
            ].map((tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(tip, style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF8B4A1E))),
                )),
          ],
        ),
      ),
    );
  }

  // ─── Period Confirmation Prompt ───────────────────────────────────────────

  Widget _buildPeriodConfirmationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFE8F0), Color(0xFFFFF0F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFB3C8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🩸', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Did your period start?',
                    style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF8B1A38))),
              ),
              GestureDetector(
                onTap: () => setState(() => _periodConfirmationDismissed = true),
                child: const Icon(Icons.close, size: 16, color: Color(0xFFA89B94)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('Your period was predicted for around now.',
              style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF9B3A55))),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => _periodConfirmationDismissed = true);
                    _showLogPeriodDialog();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(color: const Color(0xFFFC5C82), borderRadius: BorderRadius.circular(14)),
                    child: Text('Yes, it started', textAlign: TextAlign.center,
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _periodConfirmationDismissed = true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: Colors.white, borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFC5C82)),
                    ),
                    child: Text('No, not yet', textAlign: TextAlign.center,
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFFFC5C82))),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Calendar ─────────────────────────────────────────────────────────────

  Widget _buildCalendar() {
    int daysInMonth = DateUtils.getDaysInMonth(_currentMonth.year, _currentMonth.month);
    DateTime firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    // weekday: 1=Mon … 7=Sun. We want Sunday=0 offset.
    int firstOffset = firstDay.weekday % 7;

    return Column(
      children: [
        // Month navigation
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat('MMMM yyyy').format(_currentMonth),
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14)),
            ),
            Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1)),
                  child: Container(padding: const EdgeInsets.all(6), child: const Icon(Icons.chevron_left, color: Color(0xFFA89B94), size: 22)),
                ),
                GestureDetector(
                  onTap: () => setState(() => _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1)),
                  child: Container(padding: const EdgeInsets.all(6), child: const Icon(Icons.chevron_right, color: Color(0xFFA89B94), size: 22)),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Weekday labels
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: ['S', 'M', 'T', 'W', 'T', 'F', 'S'].map((d) {
            return Expanded(
              child: Center(
                child: Text(d, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFFA89B94))),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        // Month grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: daysInMonth + firstOffset,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            crossAxisSpacing: 2,
            childAspectRatio: 0.9,
          ),
          itemBuilder: (context, index) {
            if (index < firstOffset) return const SizedBox.shrink();
            final day = index - firstOffset + 1;
            return _buildDayCell(day);
          },
        ),
      ],
    );
  }

  // ─── Calendar Day Cell ────────────────────────────────────────────────────

  Widget _buildDayCell(int day) {
    final date = DateTime(_currentMonth.year, _currentMonth.month, day);
    final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

    // ── Detect if this date falls within a logged cycle ──
    bool isDateInLoggedCycle = false;
    for (var c in widget.state.cycles) {
      if (c.startDate.isEmpty) continue;
      final start = DateTime.tryParse(c.startDate);
      if (start == null) continue;
      final startN = DateTime(start.year, start.month, start.day);
      final DateTime endN;
      if (c.endDate != null && c.endDate!.isNotEmpty) {
        final e = DateTime.tryParse(c.endDate!);
        endN = e != null ? DateTime(e.year, e.month, e.day) : startN.add(Duration(days: widget.state.pLen > 0 ? widget.state.pLen - 1 : 4));
      } else {
        endN = startN.add(Duration(days: widget.state.pLen > 0 ? widget.state.pLen - 1 : 4));
      }
      final nd = DateTime(date.year, date.month, date.day);
      if (!nd.isBefore(startN) && !nd.isAfter(endN)) {
        isDateInLoggedCycle = true;
        break;
      }
    }

    final dailyLog = widget.state.getDailyLog(dateStr);
    final isLoggedPeriodDayFinal = dailyLog.isPeriodDay || isDateInLoggedCycle;

    FertilityPrediction? prediction;
    try {
      prediction = FertilityUtils.predictForDate(
        date: date,
        cycles: widget.state.cycles,
        averageCycleLength: widget.state.cyLen > 0 ? widget.state.cyLen : 28,
        averagePeriodLength: widget.state.pLen > 0 ? widget.state.pLen : 5,
        isLoggedPeriodDay: isLoggedPeriodDayFinal,
        pregnancyStartDate: widget.state.pregnancyStartDate,
      );
    } catch (_) {
      // ignore prediction errors, fall back to basic colouring
    }

    Color bgColor = Colors.transparent;
    Color textColor = const Color(0xFF2D1B14);
    BoxBorder? border;

    final isToday = date.year == DateTime.now().year &&
        date.month == DateTime.now().month &&
        date.day == DateTime.now().day;

    final isLoggedPeriod = prediction?.status == FertilityStatus.loggedPeriod || isLoggedPeriodDayFinal;
    final isPredictedPeriod = prediction?.status == FertilityStatus.predictedPeriod;
    final isFertile = prediction?.status == FertilityStatus.high;
    final isOvulation = prediction?.status == FertilityStatus.ovulation;
    final cyLen = widget.state.cyLen > 0 ? widget.state.cyLen : 28;
    final isPMS = (prediction?.cycleDay ?? 0) > cyLen - 5 && (prediction?.cycleDay ?? 0) <= cyLen;

    bool isIrregularPeriod = false;
    for (var c in widget.state.cycles) {
      if (c.isIrregular == true && c.endDate != null) {
        final cS = DateTime.tryParse(c.startDate);
        final cE = DateTime.tryParse(c.endDate!);
        if (cS != null && cE != null && !date.isBefore(cS) && !date.isAfter(cE)) {
          isIrregularPeriod = true;
          break;
        }
      }
    }

    if (!_isPregnancyMode) {
      // Priority: ovulation > fertile window > logged period > predicted period > PMS
      if (isOvulation) {
        bgColor = const Color(0xFFFC5C82);
        textColor = Colors.white;
      } else if (isFertile) {
        bgColor = const Color(0xFFFFE4EC);
        textColor = const Color(0xFFFC5C82);
      } else if (isLoggedPeriod) {
        bgColor = isIrregularPeriod ? const Color(0xFFFFB067) : const Color(0xFFE5CCFF);
        textColor = Colors.white;
      } else if (isPredictedPeriod) {
        border = Border.all(color: const Color(0xFFB07FD4).withValues(alpha: 0.7), width: 1.5);
        textColor = const Color(0xFFB07FD4);
      } else if (isPMS) {
        bgColor = const Color(0xFFFFEBEE);
        textColor = const Color(0xFFE85D75);
      }
    } else {
      if (prediction?.pregnancyWeek != null && prediction!.pregnancyWeek! >= 0) {
        final isWeekStart = widget.state.pregnancyStartDate != null &&
            date.difference(widget.state.pregnancyStartDate!).inDays % 7 == 0;
        bgColor = isWeekStart ? const Color(0xFFB07FD4) : const Color(0xFFF1E9FA);
        if (isWeekStart) textColor = Colors.white;
      }
    }

    if (isToday) {
      border = Border.all(color: const Color(0xFF2D1B14), width: 2);
    }

    // Status icon
    String statusIcon = '';
    if (!_isPregnancyMode) {
      if (isOvulation) statusIcon = '🥚';
      else if (isFertile) statusIcon = '💗';
      else if (isLoggedPeriod) statusIcon = isIrregularPeriod ? '⚠️' : '🩸';
      else if (isPMS) statusIcon = '⚠';
      else if (isPredictedPeriod) statusIcon = '·';
    } else if (prediction?.pregnancyWeek != null && prediction!.pregnancyWeek! >= 0) {
      if (widget.state.pregnancyStartDate != null &&
          date.difference(widget.state.pregnancyStartDate!).inDays % 7 == 0) statusIcon = '👶';
      else if (date.day % 14 == 0) statusIcon = '🩺';
    }

    final hasLog = dailyLog.medicines.isNotEmpty ||
        (dailyLog.waterIntake != null && dailyLog.waterIntake! > 0) ||
        dailyLog.mood != null ||
        dailyLog.symptoms.isNotEmpty ||
        dailyLog.notes.isNotEmpty;

    return GestureDetector(
      onTap: () {
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => DayDetailsScreen(state: widget.state, dateStr: dateStr))
        ).then((_) => setState(() {}));
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle, border: border),
                alignment: Alignment.center,
                child: Text(
                  '$day',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: (bgColor != Colors.transparent || isToday) ? FontWeight.bold : FontWeight.normal,
                    color: textColor,
                  ),
                ),
              ),
              if (hasLog)
                Positioned(
                  top: 1, right: 0,
                  child: Container(width: 5, height: 5, decoration: const BoxDecoration(color: Color(0xFFFC5C82), shape: BoxShape.circle)),
                ),
              if (widget.state.events.any((e) => e.event_date == dateStr))
                Positioned(
                  top: 1, left: 0,
                  child: Container(width: 5, height: 5, decoration: const BoxDecoration(color: Color(0xFFF09E54), shape: BoxShape.circle)),
                ),
            ],
          ),
          if (statusIcon.isNotEmpty)
            Text(statusIcon, style: const TextStyle(fontSize: 9), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  // ─── Action Buttons ──────────────────────────────────────────────────────

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Log Period — always (non-pregnancy)
        if (!_isPregnancyMode) ...[
          _actionBtn(
            onTap: _showLogPeriodDialog,
            icon: Icons.water_drop,
            label: 'Log / Edit Period',
            color: const Color(0xFFFC5C82),
          ),
          const SizedBox(height: 10),
          // Fertility Calendar — always (non-pregnancy)
          _actionBtn(
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => FertilityChancesScreen(state: widget.state),
            )),
            icon: Icons.favorite_border,
            label: 'Fertility Calendar & Insights',
            color: const Color(0xFFB07FD4),
          ),
          const SizedBox(height: 10),
          // Irregularity Analysis — always (non-pregnancy)
          _actionBtn(
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => IrregularityAnalysisScreen(state: widget.state),
            )),
            icon: Icons.analytics_outlined,
            label: 'Irregularity Analysis & Insights',
            color: const Color(0xFF5BBFDE),
          ),
        ],
      ],
    );
  }

  Widget _actionBtn({required VoidCallback onTap, required IconData icon, required String label, required Color color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 14),
          ],
        ),
      ),
    );
  }

  // ─── Calendar Legend ─────────────────────────────────────────────────────

  Widget _buildCalendarLegend() {
    if (_isPregnancyMode) {
      return _legendRow([
        _legendItem('Today', border: Border.all(color: const Color(0xFF2D1B14), width: 2)),
        _legendItem('Preg. day', color: const Color(0xFFF1E9FA)),
        _legendItem('Week start', color: const Color(0xFFB07FD4)),
      ]);
    }
    return Column(
      children: [
        _legendRow([
          _legendItem('Today', border: Border.all(color: const Color(0xFF2D1B14), width: 2)),
          _legendItem('Ovulation', color: const Color(0xFFFC5C82)),
          _legendItem('Fertile', color: const Color(0xFFFFE4EC)),
        ]),
        const SizedBox(height: 6),
        _legendRow([
          _legendItem('Logged period', color: const Color(0xFFE5CCFF)),
          _legendItem('Predicted', border: Border.all(color: const Color(0xFFB07FD4).withValues(alpha: 0.7), width: 1.5)),
          _legendItem('PMS', color: const Color(0xFFFFEBEE)),
        ]),
      ],
    );
  }

  Widget _legendRow(List<Widget> items) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0E0DA)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: items,
      ),
    );
  }

  Widget _legendItem(String label, {Color? color, BoxBorder? border}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color ?? Colors.transparent, shape: BoxShape.circle, border: border),
        ),
        const SizedBox(width: 3),
        Text(label, style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF2D1B14).withValues(alpha: 0.65))),
      ],
    );
  }

  // ─── Filters ──────────────────────────────────────────────────────────────

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _filterChip('Period', const Color(0xFFFC5C82)),
          const SizedBox(width: 8),
          _filterChip('Fertility', const Color(0xFFD6A3FF)),
          const SizedBox(width: 8),
          _filterChip('PMS', const Color(0xFFFF9A9E)),
          const SizedBox(width: 8),
          _filterChip('All', const Color(0xFFA89B94)),
        ],
      ),
    );
  }

  Widget _filterChip(String label, Color color) {
    final isSelected = _activeFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? color : const Color(0xFFF0E0DA)),
        ),
        child: Text(label,
            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: isSelected ? color : const Color(0xFFA89B94))),
      ),
    );
  }

  // ─── Stats ────────────────────────────────────────────────────────────────

  Widget _buildCycleStats() {
    if (_isPregnancyMode) return _buildPregnancyStats();
    return _buildPeriodStats();
  }

  Widget _buildPeriodStats() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Cycle Overview', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _statCard(Icons.sync, 'Avg cycle\nlength', '${widget.state.cyLen} days', const Color(0xFFB07FD4))),
            const SizedBox(width: 12),
            Expanded(child: _statCard(Icons.water_drop, 'Avg period\nlength', '${widget.state.pLen} days', const Color(0xFFFC5C82))),
          ],
        ),
        const SizedBox(height: 12),
        _statCard(Icons.history, 'Days since last period', _getDaysSinceLastPeriod(), const Color(0xFF5BBFDE), wide: true),
      ],
    );
  }


  Widget _buildPregnancyStats() {
    final today = DateTime.now();
    final startDate = widget.state.pregnancyStartDate;
    int week = 0;
    if (startDate != null) week = today.difference(startDate).inDays ~/ 7;
    String trimester = week <= 12 ? '1st Trimester' : (week <= 27 ? '2nd Trimester' : '3rd Trimester');
    final dueDateDays = startDate != null ? 280 - today.difference(startDate).inDays : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pregnancy Progress', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _statCard(Icons.child_care, 'Current\nweek', 'Week $week', const Color(0xFFB07FD4))),
            const SizedBox(width: 12),
            Expanded(child: _statCard(Icons.timeline, 'Trimester', trimester, const Color(0xFFFC5C82))),
          ],
        ),
        if (dueDateDays != null) ...[
          const SizedBox(height: 12),
          _statCard(Icons.calendar_today, 'Days until due date', '$dueDateDays days', const Color(0xFF6BAA5C), wide: true),
        ],
      ],
    );
  }

  Widget _statCard(IconData icon, String title, String value, Color color, {bool wide = false}) {
    return Container(
      width: wide ? double.infinity : null,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0E0DA)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(title, style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFFA89B94), height: 1.3)),
          const SizedBox(height: 6),
          Text(value, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  String _getDaysSinceLastPeriod() {
    if (widget.state.cycles.isEmpty) return 'Unknown';
    final sorted = List.from(widget.state.cycles)..sort((a, b) => b.startDate.compareTo(a.startDate));
    final lastStart = DateTime.tryParse(sorted.first.startDate);
    if (lastStart == null) return 'Unknown';
    return '${DateTime.now().difference(lastStart).inDays} days';
  }

  // ─── Recent Log History Preview ───────────────────────────────────────────

  Widget _buildRecentLogHistory() {
    final allLogs = widget.state.dailyLogs.values.toList();
    allLogs.sort((a, b) => b.date.compareTo(a.date));
    final recent = allLogs.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recent Logs', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LogHistoryScreen(state: widget.state))),
              child: Text('View All', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFFFC5C82))),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (recent.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF0E0DA)),
            ),
            child: Center(child: Text('No logs yet — tap any calendar day to log!',
                style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFFA89B94)))),
          )
        else
          ...recent.map((log) {
            DateTime? date;
            try { date = DateTime.parse(log.date); } catch (_) {
              final p = log.date.split('-');
              if (p.length == 3) date = DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
            }
            if (date == null) return const SizedBox.shrink();
            return _logPreviewCard(log, date);
          }),
      ],
    );
  }

  Widget _logPreviewCard(dynamic log, DateTime date) {
    final parts = <String>[];
    if (log.isPeriodDay) parts.add('🩸 Period');
    if (log.mood != null && log.mood!.isNotEmpty) parts.add('😊 ${log.mood}');
    if (log.symptoms.isNotEmpty) parts.add('⚠️ ${log.symptoms.length} symptom(s)');
    if (log.notes.isNotEmpty) parts.add('📖 Note');

    return GestureDetector(
      onTap: () {
        final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
        Navigator.push(context, MaterialPageRoute(builder: (_) => DayDetailsScreen(state: widget.state, dateStr: dateStr)))
            .then((_) => setState(() {}));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF0E0DA)),
        ),
        child: Row(
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(color: const Color(0xFFFFF0F5), borderRadius: BorderRadius.circular(10)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(DateFormat('d').format(date), style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFFFC5C82))),
                Text(DateFormat('MMM').format(date), style: GoogleFonts.inter(fontSize: 8, color: const Color(0xFFFC5C82))),
              ]),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(DateFormat('EEEE').format(date), style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF2D1B14))),
                  if (parts.isNotEmpty)
                    Text(parts.join(' · '), style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFFA89B94)), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFA89B94), size: 16),
          ],
        ),
      ),
    );
  }
}

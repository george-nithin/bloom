import '../../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../../models/cycle.dart';
import '../../state/bloom_state.dart';
import '../../utils/fertility_utils.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'act_day_details.dart';
import 'act_log_history.dart';
import 'act_irregularity_analysis.dart';
import 'act_fertility_chances.dart';
import 'act_period_symptom_log.dart';
import 'act_period_history.dart';
import 'act_period_analytics.dart';
import '../pcos/screens/intro_page.dart';
import '../../widgets/bloom_dialog.dart';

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
  // Tracks whether the period prompt was dismissed today
  bool _periodPromptDismissedToday = false;
  String _todayKey = '';

  @override
  void initState() {
    super.initState();
    _todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _loadPromptDismissState();
  }

  Future<void> _loadPromptDismissState() async {
    final prefs = await SharedPreferences.getInstance();
    final dismissed = prefs.getString('period_prompt_dismissed_date');
    if (dismissed == _todayKey) {
      if (mounted) setState(() => _periodPromptDismissedToday = true);
    }
  }

  Future<void> _dismissPromptForToday() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('period_prompt_dismissed_date', _todayKey);
    if (mounted) setState(() => _periodPromptDismissedToday = true);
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

  /// Returns the active period cycle that contains today, or null.
  Cycle? get _activePeriodCycle {
    final today = DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);
    for (final c in widget.state.cycles) {
      if (c.startDate.isEmpty) continue;
      final start = DateTime.tryParse(c.startDate);
      if (start == null) continue;
      final startN = DateTime(start.year, start.month, start.day);
      final DateTime endN;
      if (c.endDate != null && c.endDate!.isNotEmpty) {
        final e = DateTime.tryParse(c.endDate!);
        endN = e != null
            ? DateTime(e.year, e.month, e.day)
            : startN.add(
                Duration(
                  days: widget.state.pLen > 0 ? widget.state.pLen - 1 : 4,
                ),
              );
      } else {
        endN = startN.add(
          Duration(days: widget.state.pLen > 0 ? widget.state.pLen - 1 : 4),
        );
      }
      if (!todayNorm.isBefore(startN) && !todayNorm.isAfter(endN)) {
        return c;
      }
    }
    return null;
  }

  /// Returns which day of the current period today is (1-indexed), or null.
  int? get _currentPeriodDay {
    final cycle = _activePeriodCycle;
    if (cycle == null) return null;
    final start = DateTime.parse(cycle.startDate);
    final today = DateTime.now();
    final startN = DateTime(start.year, start.month, start.day);
    final todayN = DateTime(today.year, today.month, today.day);
    return todayN.difference(startN).inDays + 1;
  }

  /// The rotating prompt shown during an active period.
  _PeriodPrompt? get _activePeriodPrompt {
    if (_isPregnancyMode) return null;
    if (_periodPromptDismissedToday) return null;
    final day = _currentPeriodDay;
    if (day == null) return null;
    // Rotate through 3 questions based on period day
    final prompts = [
      _PeriodPrompt(
        emoji: '😣',
        question: 'How is the pain today?',
        subtitle: 'Day $day of your period • Rate your cramps & discomfort',
        color: const Color(0xFFFF6B6B),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B6B), Color(0xFFFC5C82)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      _PeriodPrompt(
        emoji: '💧',
        question: 'How is the discharge?',
        subtitle: 'Day $day of your period • Track consistency & color',
        color: const Color(0xFFB07FD4),
        gradient: const LinearGradient(
          colors: [Color(0xFFB07FD4), Color(0xFF8A55C8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      _PeriodPrompt(
        emoji: '🩸',
        question: 'How is your flow today?',
        subtitle: 'Day $day of your period • Log your flow intensity',
        color: const Color(0xFFFC5C82),
        gradient: const LinearGradient(
          colors: [Color(0xFFFC5C82), Color(0xFFFF9A50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    ];
    // Rotate based on period day
    return prompts[(day - 1) % 3];
  }

  // ─── Delete Period Dialog ─────────────────────────────────────────────────

  void _showDeletePeriodDialog() {
    final cycles = List<Cycle>.from(widget.state.cycles)
      ..sort((a, b) => b.startDate.compareTo(a.startDate));

    // Also collect any orphaned period days in dailyLogs not covered by a cycle
    final Set<String> coveredDates = {};
    for (final c in cycles) {
      if (c.startDate.isEmpty) continue;
      final s = DateTime.tryParse(c.startDate);
      if (s == null) continue;
      final e = c.endDate != null && c.endDate!.isNotEmpty
          ? DateTime.tryParse(c.endDate!) ?? s.add(const Duration(days: 5))
          : s.add(
              Duration(
                days: (widget.state.pLen > 0 ? widget.state.pLen : 5) - 1,
              ),
            );
      DateTime cur = s;
      while (!cur.isAfter(e)) {
        coveredDates.add(
          '${cur.year}-${cur.month.toString().padLeft(2, '0')}-${cur.day.toString().padLeft(2, '0')}',
        );
        cur = cur.add(const Duration(days: 1));
      }
    }

    // Build synthetic cycles from consecutive orphaned period dates
    final List<Cycle> orphanedCycles = [];
    final orphanedPeriodDates =
        widget.state.dailyLogs.entries
            .where((e) => e.value.isPeriodDay && !coveredDates.contains(e.key))
            .map((e) => e.key)
            .toList()
          ..sort();

    if (orphanedPeriodDates.isNotEmpty) {
      String? groupStart = orphanedPeriodDates.first;
      String? groupEnd = orphanedPeriodDates.first;
      for (int i = 1; i < orphanedPeriodDates.length; i++) {
        final prev = DateTime.parse(orphanedPeriodDates[i - 1]);
        final curr = DateTime.parse(orphanedPeriodDates[i]);
        if (curr.difference(prev).inDays == 1) {
          groupEnd = orphanedPeriodDates[i];
        } else {
          orphanedCycles.add(
            Cycle(
              id: 'orphan_${groupStart}_$groupEnd',
              startDate: groupStart!,
              endDate: groupEnd,
              createdAt: DateTime.now().toIso8601String(),
            ),
          );
          groupStart = orphanedPeriodDates[i];
          groupEnd = orphanedPeriodDates[i];
        }
      }
      orphanedCycles.add(
        Cycle(
          id: 'orphan_${groupStart}_$groupEnd',
          startDate: groupStart!,
          endDate: groupEnd,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }

    final allCycles = [...cycles, ...orphanedCycles]
      ..sort((a, b) => b.startDate.compareTo(a.startDate));

    if (allCycles.isEmpty) {
      showBloomDialog(
        context: context,
        icon: Icons.info_outline_rounded,
        iconColor: const Color(0xFFA89B94),
        title: 'No Periods Logged',
        description: 'You haven\'t logged any periods yet.',
        primaryButtonLabel: 'OK',
        onPrimaryPressed: () => Navigator.pop(context),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          constraints: const BoxConstraints(maxHeight: 480),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2D1B14).withValues(alpha: 0.15),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6B6B), Color(0xFFFC5C82)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.delete_sweep_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Remove Period',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tap a period to remove it',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Cycle list
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemCount: allCycles.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    indent: 20,
                    endIndent: 20,
                    color: const Color(0xFFF2E6E1),
                  ),
                  itemBuilder: (_, i) {
                    final cycle = allCycles[i];
                    final start = DateTime.parse(cycle.startDate);
                    final end =
                        cycle.endDate != null && cycle.endDate!.isNotEmpty
                        ? DateTime.tryParse(cycle.endDate!)
                        : null;
                    final label = end != null
                        ? '${DateFormat("MMM d").format(start)} – ${DateFormat("MMM d, yyyy").format(end)}'
                        : DateFormat("MMM d, yyyy").format(start);
                    final dayCount =
                        cycle.periodLength ??
                        (end != null ? end.difference(start).inDays + 1 : 1);
                    final isOrphan = cycle.id.startsWith('orphan_');

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 6,
                      ),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFC5C82).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.water_drop_rounded,
                          color: Color(0xFFFC5C82),
                          size: 20,
                        ),
                      ),
                      title: Text(
                        label,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2D1B14),
                        ),
                      ),
                      subtitle: Text(
                        '$dayCount day${dayCount != 1 ? 's' : ''}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFFA89B94),
                        ),
                      ),
                      trailing: Builder(
                        builder: (context) {
                          final realCycles = allCycles
                              .where((c) => !c.id.startsWith('orphan_'))
                              .toList();
                          final isLastRealCycle =
                              !isOrphan &&
                              realCycles.length == 1 &&
                              cycle.id == realCycles.first.id;

                          if (isLastRealCycle) {
                            return Tooltip(
                              message: 'Anchor period — cannot be removed',
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFA89B94,
                                  ).withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.lock_outline_rounded,
                                  color: Color(0xFFA89B94),
                                  size: 18,
                                ),
                              ),
                            );
                          }

                          return GestureDetector(
                            onTap: () {
                              Navigator.pop(ctx);

                              if (!isOrphan) {
                                final remainingReal =
                                    widget.state.cycles.length;
                                if (remainingReal <= 1) {
                                  showBloomDialog(
                                    context: context,
                                    icon: Icons.lock_outline_rounded,
                                    iconColor: const Color(0xFFA89B94),
                                    title: 'Can\'t Remove Last Period',
                                    description:
                                        'Bloom needs at least one period entry to predict your cycle, fertility windows, and next period date.\n\nYou can edit this period\'s dates instead.',
                                    primaryButtonLabel: 'Got It',
                                    onPrimaryPressed: () =>
                                        Navigator.pop(context),
                                  );
                                  return;
                                }
                              }

                              showBloomDialog(
                                context: context,
                                icon: Icons.delete_forever_rounded,
                                iconColor: const Color(0xFFFF6B6B),
                                title: 'Remove This Period?',
                                description:
                                    'Remove the period logged from $label? This cannot be undone.',
                                primaryButtonLabel: 'Remove',
                                onPrimaryPressed: () {
                                  if (isOrphan) {
                                    if (cycle.startDate.isNotEmpty) {
                                      final s = DateTime.tryParse(
                                        cycle.startDate,
                                      );
                                      final e =
                                          cycle.endDate != null &&
                                              cycle.endDate!.isNotEmpty
                                          ? DateTime.tryParse(cycle.endDate!) ??
                                                s
                                          : s;
                                      if (s != null && e != null) {
                                        DateTime cur = s;
                                        while (!cur.isAfter(e)) {
                                          final dStr =
                                              '${cur.year}-${cur.month.toString().padLeft(2, '0')}-${cur.day.toString().padLeft(2, '0')}';
                                          final log = widget.state.getDailyLog(
                                            dStr,
                                          );
                                          if (log.isPeriodDay) {
                                            widget.state.addOrUpdateDailyLog(
                                              log.copyWith(
                                                isPeriodDay: false,
                                                periodDayNumber: null,
                                              ),
                                            );
                                          }
                                          cur = cur.add(
                                            const Duration(days: 1),
                                          );
                                        }
                                      }
                                    }
                                    Navigator.pop(context);
                                    setState(() {});
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Period removed 🗑️',
                                          style: GoogleFonts.inter(
                                            color: Colors.white,
                                          ),
                                        ),
                                        backgroundColor: const Color(
                                          0xFFFF6B6B,
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                      ),
                                    );
                                  } else {
                                    final removed = widget.state.deleteCycle(
                                      cycle.id,
                                    );
                                    Navigator.pop(context);
                                    if (removed) {
                                      setState(() {});
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Period removed 🗑️',
                                            style: GoogleFonts.inter(
                                              color: Colors.white,
                                            ),
                                          ),
                                          backgroundColor: const Color(
                                            0xFFFF6B6B,
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                        ),
                                      );
                                    } else {
                                      showBloomDialog(
                                        context: context,
                                        icon: Icons.lock_outline_rounded,
                                        iconColor: const Color(0xFFA89B94),
                                        title: 'Can\'t Remove Last Period',
                                        description:
                                            'Bloom needs at least one period entry to predict your cycle, fertility windows, and next period date.',
                                        primaryButtonLabel: 'Got It',
                                        onPrimaryPressed: () =>
                                            Navigator.pop(context),
                                      );
                                    }
                                  }
                                },
                                secondaryButtonLabel: 'Cancel',
                                onSecondaryPressed: () =>
                                    Navigator.pop(context),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFFFF6B6B,
                                ).withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: Color(0xFFFF6B6B),
                                size: 18,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ).then((_) => setState(() {}));
  }

  // ─── Log Period Dialog ─────────────────────────────────────────────────────

  void _showLogPeriodDialog() {
    DateTime? selectedStart;
    DateTime? selectedEnd;
    DateTime dialogMonth = DateTime.now();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            int daysInMonth = DateUtils.getDaysInMonth(
              dialogMonth.year,
              dialogMonth.month,
            );
            DateTime firstDay = DateTime(
              dialogMonth.year,
              dialogMonth.month,
              1,
            );
            int firstOffset = firstDay.weekday == 7 ? 0 : firstDay.weekday;

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFFC5C82,
                                  ).withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.water_drop_rounded,
                                  color: Color(0xFFFC5C82),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Log Period',
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF2D1B14),
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(ctx),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Color(0xFFF7F2EF),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Color(0xFFA89B94),
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          selectedStart == null
                              ? 'Tap the start date of your period'
                              : selectedEnd == null
                              ? 'Now tap the end date'
                              : '${DateFormat("MMM d").format(selectedStart!)} → ${DateFormat("MMM d").format(selectedEnd!)}',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFFC5C82),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Month navigation
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => setDialogState(() {
                              dialogMonth = DateTime(
                                dialogMonth.year,
                                dialogMonth.month - 1,
                              );
                            }),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF7F2EF),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.chevron_left_rounded,
                                color: Color(0xFF2D1B14),
                                size: 20,
                              ),
                            ),
                          ),
                          Text(
                            DateFormat('MMMM yyyy').format(dialogMonth),
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2D1B14),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => setDialogState(() {
                              dialogMonth = DateTime(
                                dialogMonth.year,
                                dialogMonth.month + 1,
                              );
                            }),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF7F2EF),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.chevron_right_rounded,
                                color: Color(0xFF2D1B14),
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Weekday headers
                      Row(
                        children: ['S', 'M', 'T', 'W', 'T', 'F', 'S'].map((d) {
                          return Expanded(
                            child: Center(
                              child: Text(
                                d,
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: (d == 'S')
                                      ? const Color(0xFFFC5C82)
                                      : const Color(0xFFA89B94),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      // Grid
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: daysInMonth + firstOffset,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 7,
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 3,
                              childAspectRatio: 1.0,
                            ),
                        itemBuilder: (_, index) {
                          if (index < firstOffset)
                            return const SizedBox.shrink();
                          final day = index - firstOffset + 1;
                          final date = DateTime(
                            dialogMonth.year,
                            dialogMonth.month,
                            day,
                          );
                          final isSelected =
                              selectedStart != null &&
                              selectedEnd != null &&
                              !date.isBefore(selectedStart!) &&
                              !date.isAfter(selectedEnd!);
                          final isStart =
                              selectedStart != null &&
                              date.year == selectedStart!.year &&
                              date.month == selectedStart!.month &&
                              date.day == selectedStart!.day;
                          final isEnd =
                              selectedEnd != null &&
                              date.year == selectedEnd!.year &&
                              date.month == selectedEnd!.month &&
                              date.day == selectedEnd!.day;
                          final isToday =
                              date.year == DateTime.now().year &&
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
                            border = Border.all(
                              color: const Color(0xFFFC5C82),
                              width: 1.8,
                            );
                          }

                          // Restrict future dates
                          final today = DateTime.now();
                          final isFuture = date.isAfter(
                            DateTime(today.year, today.month, today.day),
                          );

                          if (isFuture) {
                            return Container(
                              alignment: Alignment.center,
                              child: Text(
                                '$day',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: const Color(0xFFD0C8C4),
                                ),
                              ),
                            );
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
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(10),
                                border: border,
                                boxShadow: (isStart || isEnd)
                                    ? [
                                        BoxShadow(
                                          color: const Color(
                                            0xFFFC5C82,
                                          ).withValues(alpha: 0.3),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$day',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: (isStart || isEnd || isSelected)
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: textC,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      // Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(ctx),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: Color(0xFFF0E0DA),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              child: Text(
                                'Cancel',
                                style: GoogleFonts.inter(
                                  color: const Color(0xFFA89B94),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                boxShadow:
                                    (selectedStart != null &&
                                        selectedEnd != null)
                                    ? [
                                        BoxShadow(
                                          color: const Color(
                                            0xFFFC5C82,
                                          ).withValues(alpha: 0.35),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: ElevatedButton(
                                onPressed:
                                    (selectedStart != null &&
                                        selectedEnd != null)
                                    ? () {
                                        final diff =
                                            selectedEnd!
                                                .difference(selectedStart!)
                                                .inDays +
                                            1;
                                        widget.state.addOrUpdateCycle(
                                          Cycle(
                                            id: DateTime.now()
                                                .millisecondsSinceEpoch
                                                .toString(),
                                            startDate: selectedStart!
                                                .toIso8601String()
                                                .split('T')[0],
                                            endDate: selectedEnd!
                                                .toIso8601String()
                                                .split('T')[0],
                                            periodLength: diff,
                                            createdAt: DateTime.now()
                                                .toIso8601String(),
                                          ),
                                        );
                                        Navigator.pop(ctx);
                                        setState(() {});
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Period logged! 🩸',
                                              style: GoogleFonts.inter(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            backgroundColor: const Color(
                                              0xFFFC5C82,
                                            ),
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                        );
                                      }
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFC5C82),
                                  disabledBackgroundColor: const Color(
                                    0xFFFFD6E3,
                                  ),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                                child: Text(
                                  'Save Period',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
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
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // ── Header Title & Status Bar ──
              _buildTopHeader(),
              const SizedBox(height: 10),

              // ── Active period prompt (rotating snackbar-style question) ──
              if (!_isPregnancyMode && _activePeriodPrompt != null)
                FadeInDown(
                  duration: const Duration(milliseconds: 480),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildPeriodPromptCard(_activePeriodPrompt!),
                  ),
                ),

              // ── Upcoming period banner ──
              if (!_isPregnancyMode)
                FadeInDown(
                  duration: const Duration(milliseconds: 550),
                  child: _buildUpcomingPeriodBanner(),
                ),

              // ── Period confirmation prompt ──
              if (_shouldShowPeriodConfirmation) ...[
                FadeInDown(
                  duration: const Duration(milliseconds: 500),
                  child: _buildPeriodConfirmationCard(),
                ),
                const SizedBox(height: 12),
              ],

              // ── Calendar Card ──
              FadeInUp(
                duration: const Duration(milliseconds: 600),
                child: _buildCalendarCard(),
              ),
              const SizedBox(height: 14),

              // ── Irregular Cycle & Event Analysis Cards (hidden in pregnancy mode) ──
              if (!_isPregnancyMode) ...[
                FadeInUp(
                  duration: const Duration(milliseconds: 620),
                  child: _IrregularCycleCard(state: widget.state),
                ),
                const SizedBox(height: 16),
                FadeInUp(
                  duration: const Duration(milliseconds: 640),
                  child: _EventAnalysisCard(state: widget.state),
                ),
                const SizedBox(height: 16),
              ],

              // ── Action Buttons Section ──
              FadeInUp(
                duration: const Duration(milliseconds: 650),
                child: _buildActionButtons(),
              ),
              const SizedBox(height: 16),

              // ── Filters (non-pregnancy) ──
              if (!_isPregnancyMode) ...[
                FadeInUp(
                  duration: const Duration(milliseconds: 700),
                  child: _buildFilters(),
                ),
                const SizedBox(height: 14),
              ],

              // ── Stats Section ──
              FadeInUp(
                duration: const Duration(milliseconds: 750),
                child: _buildCycleStats(),
              ),
              const SizedBox(height: 16),

              // ── Recent Log History Preview ──
              FadeInUp(
                duration: const Duration(milliseconds: 800),
                child: _buildRecentLogHistory(),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Top Header Bar ────────────────────────────────────────────────────────

  Widget _buildTopHeader() {
    final daysSince = _getDaysSinceLastPeriod();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox.shrink(), // "Calendar" text removed
        if (!_isPregnancyMode && daysSince != 'Unknown')
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF0F5), Color(0xFFFFE4EC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFFC0D3)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFC5C82).withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFC5C82),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'Day $daysSince', // "Bloom Cycle" text removed
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFFC5C82),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ─── Period Prompt Card (rotating snackbar-style) ─────────────────────────

  Widget _buildPeriodPromptCard(_PeriodPrompt prompt) {
    final activeCycle = _activePeriodCycle;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: prompt.gradient,
        boxShadow: [
          BoxShadow(
            color: prompt.color.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: -25,
              top: -25,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
            ),
            Positioned(
              right: 30,
              bottom: -35,
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        prompt.emoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prompt.question,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          prompt.subtitle,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () {
                            _dismissPromptForToday();
                            if (activeCycle != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PeriodSymptomLogScreen(
                                    state: widget.state,
                                    date: DateTime.now(),
                                  ),
                                ),
                              ).then((_) => setState(() {}));
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.edit_note_rounded,
                                  size: 16,
                                  color: prompt.color,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Log Now',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: prompt.color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _dismissPromptForToday,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Upcoming Period Banner ───────────────────────────────────────────────

  Widget _buildUpcomingPeriodBanner() {
    final days = _daysUntilPeriod;
    if (days == null || days > 7 || days < 0) return const SizedBox.shrink();

    String message;
    if (days == 0)
      message = 'Your period may start today.';
    else if (days == 1)
      message = 'Your period is expected tomorrow.';
    else
      message = 'Your period is expected in $days days.';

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
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFFFCBA0)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF7A00).withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    shape: BoxShape.circle,
                  ),
                  child: const Text('🩸', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF8B4A1E),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Preparation tips:',
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFB06020),
              ),
            ),
            const SizedBox(height: 4),
            ...[
              '🛍️ Stock up on period supplies',
              '💊 Have pain relief on hand',
              '🛁 Schedule some self-care time',
              '🥗 Eat iron-rich foods',
            ].map(
              (tip) => Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Row(
                  children: [
                    const Icon(Icons.circle, size: 4, color: Color(0xFFB06020)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        tip,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: const Color(0xFF8B4A1E),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFFFB3C8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFC5C82).withValues(alpha: 0.1),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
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
                child: const Text('🩸', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Did your period start?',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF8B1A38),
                      ),
                    ),
                    Text(
                      'Your period was predicted for around now.',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: const Color(0xFF9B3A55),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () =>
                    setState(() => _periodConfirmationDismissed = true),
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: Color(0xFFA89B94),
                  ),
                ),
              ),
            ],
          ),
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
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFC5C82),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFC5C82).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      'Yes, it started',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () =>
                      setState(() => _periodConfirmationDismissed = true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFFC5C82)),
                    ),
                    child: Text(
                      'No, not yet',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFFC5C82),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Calendar Hero Card ──────────────────────────────────────────────────

  Widget _buildCalendarCard() {
    int daysInMonth = DateUtils.getDaysInMonth(
      _currentMonth.year,
      _currentMonth.month,
    );
    DateTime firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    int firstOffset = firstDay.weekday % 7;

    final isCurrentMonthNow =
        _currentMonth.year == DateTime.now().year &&
        _currentMonth.month == DateTime.now().month;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF2E6E1)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D1B14).withValues(alpha: 0.04),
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
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    DateFormat('yyyy').format(_currentMonth),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFA89B94),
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
                          color: const Color(0xFFFFF0F5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFFC0D3)),
                        ),
                        child: Text(
                          'Today',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFFC5C82),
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
                        color: const Color(0xFFF7F2EF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: Color(0xFF2D1B14),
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
                        color: const Color(0xFFF7F2EF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFF2D1B14),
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
              color: const Color(0xFFFAF5F3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['S', 'M', 'T', 'W', 'T', 'F', 'S'].map((d) {
                return Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: (d == 'S')
                            ? const Color(0xFFFC5C82)
                            : const Color(0xFF6E5E58),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),

          // Month grid (childAspectRatio: 0.78 gives ample vertical space to prevent bottom overflow)
          GridView.builder(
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
              return _buildDayCell(day);
            },
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF2E6E1)),
          const SizedBox(height: 12),

          // Legend inside the card
          _buildCalendarLegend(),
        ],
      ),
    );
  }

  // ─── Calendar Day Cell ────────────────────────────────────────────────────

  Widget _buildDayCell(int day) {
    final date = DateTime(_currentMonth.year, _currentMonth.month, day);
    final dateStr =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

    bool isDateInLoggedCycle = false;
    if (!_isPregnancyMode) {
      for (var c in widget.state.cycles) {
        if (c.startDate.isEmpty) continue;
        final start = DateTime.tryParse(c.startDate);
        if (start == null) continue;
        final startN = DateTime(start.year, start.month, start.day);
        final DateTime endN;
        if (c.endDate != null && c.endDate!.isNotEmpty) {
          final e = DateTime.tryParse(c.endDate!);
          endN = e != null
              ? DateTime(e.year, e.month, e.day)
              : startN.add(
                  Duration(
                    days: widget.state.pLen > 0 ? widget.state.pLen - 1 : 4,
                  ),
                );
        } else {
          endN = startN.add(
            Duration(days: widget.state.pLen > 0 ? widget.state.pLen - 1 : 4),
          );
        }
        final nd = DateTime(date.year, date.month, date.day);
        if (!nd.isBefore(startN) && !nd.isAfter(endN)) {
          isDateInLoggedCycle = true;
          break;
        }
      }
    }

    final dailyLog = widget.state.getDailyLog(dateStr);
    final isLoggedPeriodDayFinal =
        !_isPregnancyMode && (dailyLog.isPeriodDay || isDateInLoggedCycle);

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
      // ignore prediction errors
    }

    Color bgColor = Colors.transparent;
    Gradient? bgGradient;
    Color textColor = const Color(0xFF2D1B14);
    BoxBorder? border;
    List<BoxShadow>? shadows;

    final isToday =
        date.year == DateTime.now().year &&
        date.month == DateTime.now().month &&
        date.day == DateTime.now().day;

    final isLoggedPeriod =
        prediction?.status == FertilityStatus.loggedPeriod ||
        isLoggedPeriodDayFinal;
    final isPredictedPeriod =
        prediction?.status == FertilityStatus.predictedPeriod;
    final isFertile = prediction?.status == FertilityStatus.high;
    final isOvulation = prediction?.status == FertilityStatus.ovulation;
    final cyLen = widget.state.cyLen > 0 ? widget.state.cyLen : 28;
    final isPMS =
        (prediction?.cycleDay ?? 0) > cyLen - 5 &&
        (prediction?.cycleDay ?? 0) <= cyLen;

    bool isIrregularPeriod = false;
    if (!_isPregnancyMode) {
      for (var c in widget.state.cycles) {
        if (c.isIrregular == true && c.endDate != null) {
          final cS = DateTime.tryParse(c.startDate);
          final cE = DateTime.tryParse(c.endDate!);
          if (cS != null &&
              cE != null &&
              !date.isBefore(cS) &&
              !date.isAfter(cE)) {
            isIrregularPeriod = true;
            break;
          }
        }
      }
    }

    if (!_isPregnancyMode) {
      if (isOvulation) {
        bgGradient = const LinearGradient(
          colors: [Color(0xFFFF4081), Color(0xFFFF6E40)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        textColor = Colors.white;
        shadows = [
          BoxShadow(
            color: const Color(0xFFFF4081).withValues(alpha: 0.35),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ];
      } else if (isFertile) {
        bgColor = const Color(0xFFFFF0F5);
        textColor = const Color(0xFFFC5C82);
        border = Border.all(color: const Color(0xFFFFC0D3), width: 1);
      } else if (isLoggedPeriod) {
        if (isIrregularPeriod) {
          bgGradient = const LinearGradient(
            colors: [Color(0xFFFFB067), Color(0xFFFF9233)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );
        } else {
          bgGradient = const LinearGradient(
            colors: [Color(0xFFFC5C82), Color(0xFFFF7597)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );
        }
        textColor = Colors.white;
        shadows = [
          BoxShadow(
            color:
                (isIrregularPeriod
                        ? const Color(0xFFFFB067)
                        : const Color(0xFFFC5C82))
                    .withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ];
      } else if (isPredictedPeriod) {
        bgColor = const Color(0xFFF4EDF9);
        border = Border.all(
          color: const Color(0xFFB07FD4).withValues(alpha: 0.8),
          width: 1.5,
        );
        textColor = const Color(0xFF8A55C8);
      } else if (isPMS) {
        bgColor = const Color(0xFFFFF4F0);
        textColor = const Color(0xFFE85D75);
      }
    } else {
      if (prediction?.pregnancyWeek != null &&
          prediction!.pregnancyWeek! >= 0) {
        final isWeekStart =
            widget.state.pregnancyStartDate != null &&
            date.difference(widget.state.pregnancyStartDate!).inDays % 7 == 0;
        bgColor = isWeekStart
            ? const Color(0xFFB07FD4)
            : const Color(0xFFF1E9FA);
        if (isWeekStart) textColor = Colors.white;
      }
    }

    if (isToday) {
      border = Border.all(color: const Color(0xFFFC5C82), width: 2.0);
    }

    // Status icon
    String statusIcon = '';
    if (!_isPregnancyMode) {
      if (isOvulation)
        statusIcon = '🥚';
      else if (isFertile)
        statusIcon = '💗';
      else if (isLoggedPeriod)
        statusIcon = isIrregularPeriod ? '⚠️' : '🩸';
      else if (isPMS)
        statusIcon = '⚡';
      else if (isPredictedPeriod)
        statusIcon = '🩸';
    } else if (prediction?.pregnancyWeek != null &&
        prediction!.pregnancyWeek! >= 0) {
      if (widget.state.pregnancyStartDate != null &&
          date.difference(widget.state.pregnancyStartDate!).inDays % 7 == 0)
        statusIcon = '👶';
      else if (date.day % 14 == 0)
        statusIcon = '🩺';
    }

    final hasLog =
        dailyLog.medicines.isNotEmpty ||
        (dailyLog.waterIntake != null && dailyLog.waterIntake! > 0) ||
        dailyLog.mood != null ||
        dailyLog.symptoms.isNotEmpty ||
        dailyLog.notes.isNotEmpty;

    return GestureDetector(
      onTap: () {
        if (!_isPregnancyMode && isLoggedPeriodDayFinal) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  PeriodSymptomLogScreen(state: widget.state, date: date),
            ),
          ).then((_) => setState(() {}));
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  DayDetailsScreen(state: widget.state, dateStr: dateStr),
            ),
          ).then((_) => setState(() {}));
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
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight:
                          (bgColor != Colors.transparent ||
                              bgGradient != null ||
                              isToday)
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
                        color: Color(0xFFFC5C82),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                if (widget.state.events.any((e) => e.event_date == dateStr))
                  Positioned(
                    top: 2,
                    left: 2,
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF09E54),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            if (statusIcon.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Text(
                  statusIcon,
                  style: GoogleFonts.inter(fontSize: 8),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ─── Calendar Legend ─────────────────────────────────────────────────────

  Widget _buildCalendarLegend() {
    if (_isPregnancyMode) {
      return _legendRow([
        _legendItem(
          'Today',
          border: Border.all(color: const Color(0xFFFC5C82), width: 2),
        ),
        _legendItem('Preg. day', color: const Color(0xFFF1E9FA)),
        _legendItem('Week start', color: const Color(0xFFB07FD4)),
      ]);
    }
    return Column(
      children: [
        _legendRow([
          _legendItem(
            'Today',
            border: Border.all(color: const Color(0xFFFC5C82), width: 2),
          ),
          _legendItem('Ovulation', color: const Color(0xFFFF4081)),
          _legendItem('Fertile', color: const Color(0xFFFFE4EC)),
        ]),
        const SizedBox(height: 6),
        _legendRow([
          _legendItem('Logged period', color: const Color(0xFFFC5C82)),
          _legendItem(
            'Predicted',
            border: Border.all(
              color: const Color(0xFFB07FD4).withValues(alpha: 0.8),
              width: 1.5,
            ),
          ),
          _legendItem('PMS', color: const Color(0xFFFFF4F0)),
        ]),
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
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF6E5E58),
          ),
        ),
      ],
    );
  }

  // ─── Quick Actions ─────────────────────────────────────────────────────────

  Widget _buildActionButtons() {
    if (_isPregnancyMode) return const SizedBox.shrink();

    final actions = [
      _QuickAction(
        icon: Icons.water_drop_rounded,
        label: 'Log Period',
        color: const Color(0xFFFC5C82),
        gradient: const LinearGradient(
          colors: [Color(0xFFFC5C82), Color(0xFFFF7597)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: _showLogPeriodDialog,
      ),
      _QuickAction(
        icon: Icons.delete_sweep_rounded,
        label: 'Remove Period',
        color: const Color(0xFFFF6B6B),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B6B), Color(0xFFFF8E8E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: _showDeletePeriodDialog,
      ),
      _QuickAction(
        icon: Icons.history_rounded,
        label: 'History',
        color: const Color(0xFFB07FD4),
        gradient: const LinearGradient(
          colors: [Color(0xFFB07FD4), Color(0xFFC89BEB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PeriodHistoryScreen(state: widget.state),
          ),
        ).then((_) => setState(() {})),
      ),
      _QuickAction(
        icon: Icons.bar_chart_rounded,
        label: 'Analytics',
        color: const Color(0xFFFF7A00),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF7A00), Color(0xFFFF9E43)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PeriodAnalyticsScreen(state: widget.state),
          ),
        ),
      ),
      _QuickAction(
        icon: Icons.calendar_month_rounded,
        label: 'Fertility',
        color: const Color(0xFF00B09B),
        gradient: const LinearGradient(
          colors: [Color(0xFF00B09B), Color(0xFF96C93D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FertilityChancesScreen(state: widget.state),
          ),
        ),
      ),
      _QuickAction(
        icon: Icons.analytics_rounded,
        label: 'Irregularity',
        color: const Color(0xFFFFB300),
        gradient: const LinearGradient(
          colors: [Color(0xFFFFB300), Color(0xFFFFC107)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => IrregularityAnalysisScreen(state: widget.state),
          ),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFFC5C82).withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bolt_rounded,
                color: Color(0xFFFC5C82),
                size: 18,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Quick Actions',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D1B14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: actions.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.92,
          ),
          itemBuilder: (_, i) {
            final a = actions[i];
            return _buildQuickActionTile(a);
          },
        ),
      ],
    );
  }

  Widget _buildQuickActionTile(_QuickAction action) {
    return GestureDetector(
      onTap: action.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF2E6E1)),
          boxShadow: [
            BoxShadow(
              color: action.color.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: action.gradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: action.color.withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(action.icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 6),
            Flexible(
              child: Text(
                action.label,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D1B14),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Filters ──────────────────────────────────────────────────────────────

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _filterChip('All', const Color(0xFFA89B94)),
          const SizedBox(width: 8),
          _filterChip('Period', const Color(0xFFFC5C82)),
          const SizedBox(width: 8),
          _filterChip('Fertility', const Color(0xFFB07FD4)),
          const SizedBox(width: 8),
          _filterChip('PMS', const Color(0xFFFF9A8B)),
        ],
      ),
    );
  }

  Widget _filterChip(String label, Color color) {
    final isSelected = _activeFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFF2E6E1),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : const Color(0xFF6E5E58),
          ),
        ),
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
        Text(
          'Cycle Overview',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D1B14),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _statCard(
                Icons.sync_rounded,
                'Avg cycle length',
                '${widget.state.cyLen} days',
                const Color(0xFFB07FD4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard(
                Icons.water_drop_rounded,
                'Avg period length',
                '${widget.state.pLen} days',
                const Color(0xFFFC5C82),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _statCard(
          Icons.history_rounded,
          'Days since last period',
          _getDaysSinceLastPeriod(),
          const Color(0xFF00B09B),
          wide: true,
        ),
      ],
    );
  }

  Widget _buildPregnancyStats() {
    final today = DateTime.now();
    final startDate = widget.state.pregnancyStartDate;
    int week = 0;
    if (startDate != null) week = today.difference(startDate).inDays ~/ 7;
    String trimester = week <= 12
        ? '1st Trimester'
        : (week <= 27 ? '2nd Trimester' : '3rd Trimester');
    final dueDateDays = startDate != null
        ? 280 - today.difference(startDate).inDays
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pregnancy Progress',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D1B14),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _statCard(
                Icons.child_care_rounded,
                'Current week',
                'Week $week',
                const Color(0xFFB07FD4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard(
                Icons.timeline_rounded,
                'Trimester',
                trimester,
                const Color(0xFFFC5C82),
              ),
            ),
          ],
        ),
        if (dueDateDays != null) ...[
          const SizedBox(height: 10),
          _statCard(
            Icons.calendar_today_rounded,
            'Days until due date',
            '$dueDateDays days',
            const Color(0xFF6BAA5C),
            wide: true,
          ),
        ],
      ],
    );
  }

  Widget _statCard(
    IconData icon,
    String title,
    String value,
    Color color, {
    bool wide = false,
  }) {
    return Container(
      width: wide ? double.infinity : null,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF2E6E1)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D1B14).withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFA89B94),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D1B14),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getDaysSinceLastPeriod() {
    if (widget.state.cycles.isEmpty) return 'Unknown';
    final sorted = List.from(widget.state.cycles)
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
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
            Text(
              'Recent Logs',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D1B14),
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LogHistoryScreen(state: widget.state),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    'View All',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFC5C82),
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: Color(0xFFFC5C82),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (recent.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFF2E6E1)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFC5C82).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.edit_calendar_rounded,
                    color: Color(0xFFFC5C82),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'No logs yet — tap any calendar day to log symptoms, mood & flow!',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFFA89B94),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ...recent.map((log) {
            DateTime? date;
            try {
              date = DateTime.parse(log.date);
            } catch (_) {
              final p = log.date.split('-');
              if (p.length == 3)
                date = DateTime(
                  int.parse(p[0]),
                  int.parse(p[1]),
                  int.parse(p[2]),
                );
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
    if (log.symptoms.isNotEmpty)
      parts.add('⚡ ${log.symptoms.length} symptom(s)');
    if (log.notes.isNotEmpty) parts.add('📖 Note');

    return GestureDetector(
      onTap: () {
        final dateStr =
            "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                DayDetailsScreen(state: widget.state, dateStr: dateStr),
          ),
        ).then((_) => setState(() {}));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF2E6E1)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2D1B14).withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFF0F5), Color(0xFFFFE4EC)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFC0D3)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('d').format(date),
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFC5C82),
                    ),
                  ),
                  Text(
                    DateFormat('MMM').format(date).toUpperCase(),
                    style: GoogleFonts.inter(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFC5C82),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEEE, MMM d').format(date),
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (parts.isNotEmpty)
                    Text(
                      parts.join(' · '),
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: const Color(0xFFA89B94),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFFA89B94),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Quick Action Data Class ──────────────────────────────────────────────────

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.gradient,
    required this.onTap,
  });
}

// ─── Period Prompt Data Class ─────────────────────────────────────────────────

class _PeriodPrompt {
  final String emoji;
  final String question;
  final String subtitle;
  final Color color;
  final LinearGradient gradient;

  const _PeriodPrompt({
    required this.emoji,
    required this.question,
    required this.subtitle,
    required this.color,
    required this.gradient,
  });
}

// ─── Irregular Cycle & PCOS Screening Card (Screenshot Card 1) ─────────────────

class _IrregularCycleCard extends StatelessWidget {
  final BloomState state;
  const _IrregularCycleCard({required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 20, 16, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF2E6E1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Irregular cycle?',
                      style: GoogleFonts.inter(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E1B2E),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Up to 70% of women affected by polycystic ovary syndrome (PCOS) may not realize they have it',
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        color: const Color(0xFF4B5563),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PcosIntroPage(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5B4BD8),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Start test',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Right Graphic Wave Ribbon Motif (Screenshot)
              SizedBox(
                width: 80,
                height: 110,
                child: CustomPaint(painter: _TealRibbonPainter()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Bloom is not a diagnostic tool or medical device',
          style: GoogleFonts.inter(
            fontSize: 12,
            color: const Color(0xFF9CA3AF),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _TealRibbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0D9488)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    path.moveTo(size.width * 0.85, size.height * 0.85);
    path.cubicTo(
      size.width * 0.1,
      size.height * 0.75,
      size.width * 0.15,
      size.height * 0.1,
      size.width * 0.7,
      size.height * 0.25,
    );
    path.cubicTo(
      size.width * 1.0,
      size.height * 0.35,
      size.width * 0.5,
      size.height * 0.65,
      size.width * 0.1,
      size.height * 0.5,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Event Analysis Card (Screenshot Card 2) ──────────────────────────────────

class _EventAnalysisCard extends StatefulWidget {
  final BloomState state;
  const _EventAnalysisCard({Key? key, required this.state}) : super(key: key);

  @override
  State<_EventAnalysisCard> createState() => _EventAnalysisCardState();
}

class _EventAnalysisCardState extends State<_EventAnalysisCard> {
  String? _selectedItem1;
  String? _selectedItem2;

  final List<String> _compareItems1 = const [
    'Period Cramps 🩸',
    'Headaches 💆‍♀️',
    'Bloating 🎈',
    'Acne & Skin 🌸',
    'Mood Shifts 😊',
    'Fatigue & Energy ⚡',
    'Cravings 🍫',
  ];

  final List<String> _compareItems2 = const [
    'Cycle Phase (Luteal / Follicular)',
    'Stress Level 📈',
    'Sleep Hours 😴',
    'Water Intake 💧',
    'Physical Exercise 🏃‍♀️',
    'Diet & Sugar Intake 🥗',
  ];

  void _showItemPicker(int selectorIndex) {
    final items = selectorIndex == 1 ? _compareItems1 : _compareItems2;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                selectorIndex == 1
                    ? 'Select what to compare'
                    : 'Select comparison target',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E1B2E),
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  itemBuilder: (ctx, i) {
                    final item = items[i];
                    return ListTile(
                      title: Text(
                        item,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      trailing: const Icon(
                        Icons.add_circle_outline_rounded,
                        color: Color(0xFF5B4BD8),
                        size: 20,
                      ),
                      onTap: () {
                        setState(() {
                          if (selectorIndex == 1)
                            _selectedItem1 = item;
                          else
                            _selectedItem2 = item;
                        });
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _startAnalysis() {
    final item1 = _selectedItem1 ?? 'Period Cramps 🩸';
    final item2 = _selectedItem2 ?? 'Cycle Phase (Luteal / Follicular)';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _EventAnalysisResultModal(
        state: widget.state,
        item1: item1,
        item2: item2,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF2E6E1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Event Analysis',
            style: GoogleFonts.inter(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E1B2E),
            ),
          ),
          const SizedBox(height: 16),

          // Compare Selector 1
          GestureDetector(
            onTap: () => _showItemPicker(1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  _DashedAddCircle(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _selectedItem1 ?? 'What to compare',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _selectedItem1 == null
                            ? const Color(0xFF4B5563)
                            : const Color(0xFF1E1B2E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Connecting Vertical Line & Arrow (Matching Screenshot)
          Padding(
            padding: const EdgeInsets.only(left: 26, top: 2, bottom: 2),
            child: CustomPaint(
              size: const Size(20, 22),
              painter: _ConnectingLinePainter(),
            ),
          ),

          // Compare Selector 2
          GestureDetector(
            onTap: () => _showItemPicker(2),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  _DashedAddCircle(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _selectedItem2 ?? 'With what to compare',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _selectedItem2 == null
                            ? const Color(0xFF4B5563)
                            : const Color(0xFF1E1B2E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Start Text Button
          TextButton(
            onPressed: _startAnalysis,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(50, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Start',
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF5B4BD8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedAddCircle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF9CA3AF), width: 1.5),
      ),
      child: const Icon(Icons.add_rounded, size: 14, color: Color(0xFF6B7280)),
    );
  }
}

class _ConnectingLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF9CA3AF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width / 2, size.height - 4);

    canvas.drawPath(path, paint);

    // Arrow tip pointing into second input
    final arrowPath = Path();
    arrowPath.moveTo(size.width / 2 - 4, size.height - 7);
    arrowPath.lineTo(size.width / 2, size.height);
    arrowPath.lineTo(size.width / 2 + 4, size.height - 7);
    canvas.drawPath(arrowPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _EventAnalysisResultModal extends StatelessWidget {
  final BloomState state;
  final String item1;
  final String item2;

  const _EventAnalysisResultModal({
    required this.state,
    required this.item1,
    required this.item2,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            'Event Analysis Results 📊',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E1B2E),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Comparing $item1 with $item2',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: const Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 20),

          // Correlation Summary Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEEF2FF), Color(0xFFE0E7FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFC7D2FE)),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: Color(0xFF5B4BD8),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      '84%',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Strong Correlation Found',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1E1B2E),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$item1 is 2.8x more likely to peak during $item2.',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF4B5563),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          Text(
            'Key Insights & Reasons',
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E1B2E),
            ),
          ),
          const SizedBox(height: 10),

          _InsightTile(
            icon: '💡',
            title: 'Hormonal & Symptom Timing',
            description:
                'Your logged data shows $item1 peaks in frequency right before your period start.',
          ),
          const SizedBox(height: 10),
          _InsightTile(
            icon: '🌿',
            title: 'Actionable Relief Recommendation',
            description:
                'Increasing hydration and magnesium intake 5 days before your period helps reduce overall discomfort.',
          ),

          const SizedBox(height: 24),

          // Close Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5B4BD8),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: Text(
                'Got It',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightTile extends StatelessWidget {
  final String icon;
  final String title;
  final String description;

  const _InsightTile({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E1B2E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF6B7280),
                    height: 1.4,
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

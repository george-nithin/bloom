import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../models/cycle.dart';
import '../../../state/bloom_state.dart';
import '../../../widgets/bloom_dialog.dart';
import '../../../theme/cycle_colors.dart';
import '../../../utils/date_extensions.dart';

void showDeletePeriodDialog(BuildContext context, BloomState state, VoidCallback onUpdate) {
  final cycles = List<Cycle>.from(state.cycles)
    ..sort((a, b) => b.startDate.compareTo(a.startDate));

  // Collect any orphaned period days in dailyLogs not covered by a cycle
  final Set<String> coveredDates = {};
  for (final c in cycles) {
    if (c.startDate.isEmpty) continue;
    final s = DateTime.tryParse(c.startDate)?.dateOnly;
    if (s == null) continue;
    final e = c.endDate != null && c.endDate!.isNotEmpty
        ? DateTime.tryParse(c.endDate!)?.dateOnly ?? s.add(const Duration(days: 5))
        : s.add(
            Duration(
              days: (state.pLen > 0 ? state.pLen : 5) - 1,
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
      state.dailyLogs.entries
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
      iconColor: CycleColors.textGray,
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
              color: CycleColors.textDark.withValues(alpha: 0.15),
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
                gradient: CycleColors.painGradient,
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
                          style: GoogleFonts.roboto(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tap a period to remove it',
                          style: GoogleFonts.roboto(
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
                  color: CycleColors.bgLightCream,
                ),
                itemBuilder: (_, i) {
                  final cycle = allCycles[i];
                  final start = DateTime.parse(cycle.startDate);
                  final end = cycle.endDate != null && cycle.endDate!.isNotEmpty
                      ? DateTime.tryParse(cycle.endDate!)
                      : null;
                  final label = end != null
                      ? '${DateFormat("MMM d").format(start)} – ${DateFormat("MMM d, yyyy").format(end)}'
                      : DateFormat("MMM d, yyyy").format(start);
                  final dayCount = cycle.periodLength ??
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
                        color: CycleColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.water_drop_rounded,
                        color: CycleColors.primary,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      label,
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: CycleColors.textDark,
                      ),
                    ),
                    subtitle: Text(
                      '$dayCount day${dayCount != 1 ? 's' : ''}',
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        color: CycleColors.textGray,
                      ),
                    ),
                    trailing: Builder(
                      builder: (context) {
                        final realCycles =
                            allCycles.where((c) => !c.id.startsWith('orphan_')).toList();
                        final isLastRealCycle = !isOrphan &&
                            realCycles.length == 1 &&
                            cycle.id == realCycles.first.id;

                        if (isLastRealCycle) {
                          return Tooltip(
                            message: 'Anchor period — cannot be removed',
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: CycleColors.textGray.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.lock_outline_rounded,
                                color: CycleColors.textGray,
                                size: 18,
                              ),
                            ),
                          );
                        }

                        return GestureDetector(
                          onTap: () {
                            Navigator.pop(ctx);

                            if (!isOrphan) {
                              final remainingReal = state.cycles.length;
                              if (remainingReal <= 1) {
                                showBloomDialog(
                                  context: context,
                                  icon: Icons.lock_outline_rounded,
                                  iconColor: CycleColors.textGray,
                                  title: 'Can\'t Remove Last Period',
                                  description:
                                      'Bloom needs at least one period entry to predict your cycle, fertility windows, and next period date.\n\nYou can edit this period\'s dates instead.',
                                  primaryButtonLabel: 'Got It',
                                  onPrimaryPressed: () => Navigator.pop(context),
                                );
                                return;
                              }
                            }

                            showBloomDialog(
                              context: context,
                              icon: Icons.delete_forever_rounded,
                              iconColor: CycleColors.coral,
                              title: 'Remove This Period?',
                              description:
                                  'Remove the period logged from $label? This cannot be undone.',
                              primaryButtonLabel: 'Remove',
                              onPrimaryPressed: () {
                                if (isOrphan) {
                                  if (cycle.startDate.isNotEmpty) {
                                    final s = DateTime.tryParse(cycle.startDate);
                                    final e = cycle.endDate != null && cycle.endDate!.isNotEmpty
                                        ? DateTime.tryParse(cycle.endDate!) ?? s
                                        : s;
                                    if (s != null && e != null) {
                                      DateTime cur = DateTime.utc(s.year, s.month, s.day);
                                      final endUtc = DateTime.utc(e.year, e.month, e.day);
                                      while (!cur.isAfter(endUtc)) {
                                        final dStr =
                                            '${cur.year.toString().padLeft(4, '0')}-${cur.month.toString().padLeft(2, '0')}-${cur.day.toString().padLeft(2, '0')}';
                                        final log = state.getDailyLog(dStr);
                                        if (log.isPeriodDay) {
                                          state.saveDailyLog(
                                            log.copyWith(
                                              isPeriodDay: false,
                                              isPeriodDayAssumed: false,
                                              periodDayNumber: null,
                                            ),
                                          );
                                        }
                                        cur = cur.add(const Duration(days: 1));
                                      }
                                    }
                                  }
                                  Navigator.pop(context);
                                  onUpdate();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Period removed 🗑️',
                                        style: GoogleFonts.roboto(color: Colors.white),
                                      ),
                                      backgroundColor: CycleColors.coral,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                  );
                                } else {
                                  final removed = state.deleteCycle(cycle.id);
                                  Navigator.pop(context);
                                  if (removed) {
                                    onUpdate();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Period removed 🗑️',
                                          style: GoogleFonts.roboto(color: Colors.white),
                                        ),
                                        backgroundColor: CycleColors.coral,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                      ),
                                    );
                                  } else {
                                    showBloomDialog(
                                      context: context,
                                      icon: Icons.lock_outline_rounded,
                                      iconColor: CycleColors.textGray,
                                      title: 'Can\'t Remove Last Period',
                                      description:
                                          'Bloom needs at least one period entry to predict your cycle, fertility windows, and next period date.',
                                      primaryButtonLabel: 'Got It',
                                      onPrimaryPressed: () => Navigator.pop(context),
                                    );
                                  }
                                }
                              },
                              secondaryButtonLabel: 'Cancel',
                              onSecondaryPressed: () => Navigator.pop(context),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: CycleColors.coral.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: CycleColors.coral,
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
  ).then((_) => onUpdate());
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/daily_log.dart';
import '../../state/cycle_state.dart';
import '../../theme/bloom_theme.dart';
import 'act_daily_health_log.dart';

/// Grouped Log History screen:
/// 1. Groups logged days into compact date-range sections (from first logged
///    date to last logged date per month) so long histories stay clean.
/// 2. Tapping a section expands all logged days in that range.
/// 3. Tapping any day opens a detailed sheet showing every log recorded on that day.
class LogHistoryScreen extends StatefulWidget {
  const LogHistoryScreen({super.key});

  @override
  State<LogHistoryScreen> createState() => _LogHistoryScreenState();
}

typedef _DayEntry = ({DailyLog log, DateTime date, int itemCount});

class _LogHistorySection {
  final String key;
  final DateTime fromDate;
  final DateTime toDate;
  final List<_DayEntry> entries;
  final int totalLogs;
  final int periodDays;

  const _LogHistorySection({
    required this.key,
    required this.fromDate,
    required this.toDate,
    required this.entries,
    required this.totalLogs,
    required this.periodDays,
  });

  String get rangeLabel {
    if (fromDate.year == toDate.year &&
        fromDate.month == toDate.month &&
        fromDate.day == toDate.day) {
      return DateFormat('MMM d, yyyy').format(fromDate);
    }
    if (fromDate.year == toDate.year && fromDate.month == toDate.month) {
      return '${DateFormat('MMM d').format(fromDate)} – ${DateFormat('d, yyyy').format(toDate)}';
    }
    if (fromDate.year == toDate.year) {
      return '${DateFormat('MMM d').format(fromDate)} – ${DateFormat('MMM d, yyyy').format(toDate)}';
    }
    return '${DateFormat('MMM d, yyyy').format(fromDate)} – ${DateFormat('MMM d, yyyy').format(toDate)}';
  }
}

class _LogHistoryScreenState extends State<LogHistoryScreen> {
  final Set<String> _expandedSections = <String>{};

  static DateTime? _parseDate(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed != null) return DateTime(parsed.year, parsed.month, parsed.day);
    final parts = raw.split('-');
    if (parts.length == 3) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y != null && m != null && d != null) return DateTime(y, m, d);
    }
    return null;
  }

  static int _countLoggedItems(DailyLog log) {
    int count = 0;
    if (log.isPeriodDay) count++;
    if (log.flow != null && log.flow!.isNotEmpty) count++;
    if (log.clots != null && log.clots!.isNotEmpty) count++;
    if (log.painLevel != null && log.painLevel! > 0) count++;
    count += log.symptoms.length;
    count += log.medicines.length;
    if (log.mood != null && log.mood!.isNotEmpty) count++;
    if (log.sleep != null && log.sleep! > 0) count++;
    if (log.waterIntake != null && log.waterIntake! > 0) count++;
    if (log.activity != null && log.activity!.isNotEmpty) count++;
    if (log.weight != null && log.weight! > 0) count++;
    if (log.temperature != null && log.temperature! > 0) count++;
    if (log.cervicalMucus != null && log.cervicalMucus!.isNotEmpty) count++;
    if (log.libido != null && log.libido!.isNotEmpty) count++;
    if (log.lhTestResult != null && log.lhTestResult!.isNotEmpty) count++;
    if (log.pregnancyTestResult != null &&
        log.pregnancyTestResult!.isNotEmpty) {
      count++;
    }
    count += log.sexActivities.length;
    if (log.travelStatus != null &&
        log.travelStatus!.isNotEmpty &&
        log.travelStatus != 'none') {
      count++;
    }
    if (log.illnessStatus != null &&
        log.illnessStatus!.isNotEmpty &&
        log.illnessStatus != 'none') {
      count++;
    }
    count += log.notes.where((n) => n.text.trim().isNotEmpty).length;
    return count;
  }

  static String _dayTitle(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(date).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('EEEE, MMM d, yyyy').format(date);
  }

  static List<_LogHistorySection> _buildSections(List<_DayEntry> sortedEntries) {
    // Entries are sorted newest-first; group by calendar month (yyyy-MM)
    // and display each section by its exact fromDate -> toDate range.
    final Map<String, List<_DayEntry>> grouped = {};
    for (final e in sortedEntries) {
      final k = '${e.date.year}-${e.date.month.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(k, () => []).add(e);
    }
    final sections = <_LogHistorySection>[];
    for (final entry in grouped.entries) {
      final list = entry.value;
      final toDate = list.first.date; // newest in month
      final fromDate = list.last.date; // oldest in month
      int totalLogs = 0;
      int periodDays = 0;
      for (final item in list) {
        totalLogs += item.itemCount;
        if (item.log.isPeriodDay) periodDays++;
      }
      sections.add(
        _LogHistorySection(
          key: entry.key,
          fromDate: fromDate,
          toDate: toDate,
          entries: list,
          totalLogs: totalLogs,
          periodDays: periodDays,
        ),
      );
    }
    return sections;
  }

  void _toggleSection(String key) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_expandedSections.contains(key)) {
        _expandedSections.remove(key);
      } else {
        _expandedSections.add(key);
      }
    });
  }

  void _openDayLogsSheet(BuildContext context, DailyLog log, DateTime date) {
    HapticFeedback.lightImpact();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DayLogsDetailSheet(log: log, date: date),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CycleState>();

    // Collect days with at least one recorded log, sorted newest-first
    final entries = <_DayEntry>[];
    for (final log in state.dailyLogs.values) {
      final date = _parseDate(log.date);
      final count = _countLoggedItems(log);
      if (date != null && count > 0) {
        entries.add((log: log, date: date, itemCount: count));
      }
    }
    entries.sort((a, b) => b.date.compareTo(a.date));
    final sections = _buildSections(entries);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: BloomColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Log History',
          style: GoogleFonts.roboto(
            color: BloomColors.textDark,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
      ),
      body: entries.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFEEF5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.history_rounded,
                        size: 36,
                        color: BloomColors.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No logged days yet',
                      style: GoogleFonts.roboto(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: BloomColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Days with symptoms, moods, or health logs will appear here. Tap any date range to view its days.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.roboto(
                        fontSize: 13.5,
                        color: const Color(0xFF7B6B68),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
                  child: Text(
                    '${sections.length} ${sections.length == 1 ? 'period range' : 'date ranges'} • ${entries.length} ${entries.length == 1 ? 'day' : 'days'} logged • Tap a range to expand',
                    style: GoogleFonts.roboto(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF8C7B78),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: sections.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final section = sections[index];
                      final isExpanded = _expandedSections.contains(section.key);
                      return _LogRangeSectionCard(
                        section: section,
                        isExpanded: isExpanded,
                        onToggle: () => _toggleSection(section.key),
                        dayTitleBuilder: _dayTitle,
                        onDayTap: (entry) =>
                            _openDayLogsSheet(context, entry.log, entry.date),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _LogRangeSectionCard extends StatelessWidget {
  final _LogHistorySection section;
  final bool isExpanded;
  final VoidCallback onToggle;
  final String Function(DateTime date) dayTitleBuilder;
  final ValueChanged<_DayEntry> onDayTap;

  const _LogRangeSectionCard({
    required this.section,
    required this.isExpanded,
    required this.onToggle,
    required this.dayTitleBuilder,
    required this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    final daysCount = section.entries.length;
    final subtitle =
        '$daysCount ${daysCount == 1 ? 'day' : 'days'} • ${section.totalLogs} ${section.totalLogs == 1 ? 'log' : 'logs'}';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isExpanded
              ? BloomColors.primary.withValues(alpha: 0.30)
              : const Color(0xFFF3E4EA),
          width: isExpanded ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isExpanded ? 0.05 : 0.03),
            blurRadius: isExpanded ? 14 : 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            key: ValueKey('log_history_section_${section.key}'),
            borderRadius: BorderRadius.circular(22),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isExpanded
                          ? BloomColors.primary.withValues(alpha: 0.14)
                          : const Color(0xFFFFEEF5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.date_range_rounded,
                      color: BloomColors.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          section.rangeLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.roboto(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: BloomColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: GoogleFonts.roboto(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF7B6B68),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (section.periodDays > 0) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBF3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${section.periodDays}d Period',
                        style: GoogleFonts.roboto(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: BloomColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 220),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF8C7B78),
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              children: [
                const Divider(height: 1, color: Color(0xFFF3E8EC)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    children: List.generate(section.entries.length, (i) {
                      final entry = section.entries[i];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i < section.entries.length - 1 ? 8 : 0,
                        ),
                        child: _DayHistoryTile(
                          date: entry.date,
                          title: dayTitleBuilder(entry.date),
                          itemCount: entry.itemCount,
                          isPeriodDay: entry.log.isPeriodDay,
                          onTap: () => onDayTap(entry),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }
}

class _DayHistoryTile extends StatelessWidget {
  final DateTime date;
  final String title;
  final int itemCount;
  final bool isPeriodDay;
  final VoidCallback onTap;

  const _DayHistoryTile({
    required this.date,
    required this.title,
    required this.itemCount,
    required this.isPeriodDay,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final monthAbbr = DateFormat('MMM').format(date).toUpperCase();
    final dayNum = '${date.day}';
    final subtitleDate = (title == 'Today' || title == 'Yesterday')
        ? '${DateFormat('EEE, MMM d').format(date)} • $itemCount ${itemCount == 1 ? 'log' : 'logs'}'
        : '$itemCount ${itemCount == 1 ? 'log recorded' : 'logs recorded'}';

    return GestureDetector(
      key: ValueKey('log_history_day_${DateFormat('yyyy-MM-dd').format(date)}'),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isPeriodDay
                ? BloomColors.primary.withValues(alpha: 0.25)
                : const Color(0xFFF3E4EA),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: isPeriodDay
                    ? const Color(0xFFFFEBF3)
                    : const Color(0xFFFBF4F7),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    monthAbbr,
                    style: GoogleFonts.roboto(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF9C8B88),
                    ),
                  ),
                  Text(
                    dayNum,
                    style: GoogleFonts.roboto(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: isPeriodDay
                          ? BloomColors.primary
                          : BloomColors.textDark,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitleDate,
                    style: GoogleFonts.roboto(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF7B6B68),
                    ),
                  ),
                ],
              ),
            ),
            if (isPeriodDay) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBF3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Period',
                  style: GoogleFonts.roboto(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFFB5A8A3),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _DayLogsDetailSheet extends StatelessWidget {
  final DailyLog log;
  final DateTime date;

  const _DayLogsDetailSheet({
    required this.log,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.82;
    final cleanNotes =
        log.notes.where((n) => n.text.trim().isNotEmpty).toList();

    return Container(
      key: const ValueKey('day_logs_detail_sheet'),
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5D8DC),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            // Sheet Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('EEEE, MMM d, yyyy').format(date),
                          style: GoogleFonts.roboto(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: BloomColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          log.isPeriodDay ? 'Period Day Logs' : 'Daily Health Logs',
                          style: GoogleFonts.roboto(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: BloomColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DailyHealthLogScreen(initialDate: date),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit'),
                    style: TextButton.styleFrom(
                      foregroundColor: BloomColors.primary,
                      textStyle: GoogleFonts.roboto(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF3E8EC)),

            // Recorded logs body
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Period & Flow
                    if (log.isPeriodDay ||
                        (log.flow != null && log.flow!.isNotEmpty) ||
                        (log.clots != null && log.clots!.isNotEmpty) ||
                        (log.painLevel != null && log.painLevel! > 0)) ...[
                      _SectionLabel(
                        icon: Icons.water_drop_rounded,
                        label: 'Period & Flow',
                        color: BloomColors.primary,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (log.isPeriodDay)
                            _LogPill(
                              label: log.periodDayNumber != null
                                  ? 'Period Day ${log.periodDayNumber}'
                                  : 'Period Day',
                              color: BloomColors.primary,
                            ),
                          if (log.flow != null && log.flow!.isNotEmpty)
                            _LogPill(
                              label: 'Flow: ${log.flow}',
                              color: const Color(0xFFE85D8A),
                            ),
                          if (log.clots != null && log.clots!.isNotEmpty)
                            _LogPill(
                              label: 'Clots: ${log.clots}',
                              color: const Color(0xFFD96B8A),
                            ),
                          if (log.painLevel != null && log.painLevel! > 0)
                            _LogPill(
                              label: 'Pain: ${log.painLevel}/10',
                              color: const Color(0xFFE05A5A),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],

                    // 2. Symptoms
                    if (log.symptoms.isNotEmpty) ...[
                      _SectionLabel(
                        icon: Icons.healing_rounded,
                        label: 'Symptoms',
                        color: const Color(0xFFE68A2E),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: log.symptoms
                            .map(
                              (s) => _LogPill(
                                label: s,
                                color: const Color(0xFFE68A2E),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // 3. Mood & Daily Wellness
                    if ((log.mood != null && log.mood!.isNotEmpty) ||
                        (log.sleep != null && log.sleep! > 0) ||
                        (log.waterIntake != null && log.waterIntake! > 0) ||
                        (log.activity != null && log.activity!.isNotEmpty) ||
                        (log.weight != null && log.weight! > 0) ||
                        (log.temperature != null && log.temperature! > 0)) ...[
                      _SectionLabel(
                        icon: Icons.spa_rounded,
                        label: 'Mood & Wellness',
                        color: const Color(0xFF4EB89B),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (log.mood != null && log.mood!.isNotEmpty)
                            _LogPill(
                              label: 'Mood: ${log.mood}',
                              color: const Color(0xFF4A90D9),
                            ),
                          if (log.sleep != null && log.sleep! > 0)
                            _LogPill(
                              label: 'Sleep: ${log.sleep!.toStringAsFixed(1)} hrs',
                              color: const Color(0xFF9C72C2),
                            ),
                          if (log.waterIntake != null && log.waterIntake! > 0)
                            _LogPill(
                              label: 'Water: ${log.waterIntake} ml',
                              color: const Color(0xFF4A90D9),
                            ),
                          if (log.activity != null && log.activity!.isNotEmpty)
                            _LogPill(
                              label: 'Activity: ${log.activity}',
                              color: const Color(0xFF4EB89B),
                            ),
                          if (log.weight != null && log.weight! > 0)
                            _LogPill(
                              label: 'Weight: ${log.weight!.toStringAsFixed(1)} kg',
                              color: const Color(0xFF6B7B8C),
                            ),
                          if (log.temperature != null && log.temperature! > 0)
                            _LogPill(
                              label: 'Temp: ${log.temperature!.toStringAsFixed(1)}°',
                              color: const Color(0xFFE07A5F),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],

                    // 4. Medicines
                    if (log.medicines.isNotEmpty) ...[
                      _SectionLabel(
                        icon: Icons.medication_rounded,
                        label: 'Medicines',
                        color: const Color(0xFFD96B8A),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: log.medicines
                            .map(
                              (m) => _LogPill(
                                label: m,
                                color: const Color(0xFFD96B8A),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // 5. Cycle Observations (Mucus, Libido, Tests, Sex, Travel/Illness)
                    if ((log.cervicalMucus != null && log.cervicalMucus!.isNotEmpty) ||
                        (log.libido != null && log.libido!.isNotEmpty) ||
                        (log.lhTestResult != null && log.lhTestResult!.isNotEmpty) ||
                        (log.pregnancyTestResult != null &&
                            log.pregnancyTestResult!.isNotEmpty) ||
                        log.sexActivities.isNotEmpty ||
                        (log.travelStatus != null &&
                            log.travelStatus!.isNotEmpty &&
                            log.travelStatus != 'none') ||
                        (log.illnessStatus != null &&
                            log.illnessStatus!.isNotEmpty &&
                            log.illnessStatus != 'none')) ...[
                      _SectionLabel(
                        icon: Icons.insights_rounded,
                        label: 'Cycle Signals & Tests',
                        color: const Color(0xFF7B5EA7),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (log.cervicalMucus != null && log.cervicalMucus!.isNotEmpty)
                            _LogPill(
                              label: 'Discharge: ${log.cervicalMucus!.replaceAll('_', ' ')}',
                              color: const Color(0xFF7B5EA7),
                            ),
                          if (log.libido != null && log.libido!.isNotEmpty)
                            _LogPill(
                              label: 'Libido: ${log.libido}',
                              color: BloomColors.primary,
                            ),
                          if (log.lhTestResult != null && log.lhTestResult!.isNotEmpty)
                            _LogPill(
                              label: 'Ovulation test: ${log.lhTestResult!.replaceAll('_', ' ')}',
                              color: const Color(0xFF2AA198),
                            ),
                          if (log.pregnancyTestResult != null &&
                              log.pregnancyTestResult!.isNotEmpty)
                            _LogPill(
                              label: 'Pregnancy test: ${log.pregnancyTestResult!.replaceAll('_', ' ')}',
                              color: const Color(0xFFE68A2E),
                            ),
                          for (final sexTag in log.sexActivities)
                            _LogPill(
                              label: sexTag,
                              color: BloomColors.primary,
                            ),
                          if (log.travelStatus != null &&
                              log.travelStatus!.isNotEmpty &&
                              log.travelStatus != 'none')
                            _LogPill(
                              label: 'Travel: ${log.travelStatus!.replaceAll('_', ' ')}',
                              color: const Color(0xFF4A90D9),
                            ),
                          if (log.illnessStatus != null &&
                              log.illnessStatus!.isNotEmpty &&
                              log.illnessStatus != 'none')
                            _LogPill(
                              label: 'Illness: ${log.illnessStatus}',
                              color: const Color(0xFFD94F4F),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],

                    // 6. Notes
                    if (cleanNotes.isNotEmpty) ...[
                      _SectionLabel(
                        icon: Icons.notes_rounded,
                        label: 'Notes',
                        color: BloomColors.textDark,
                      ),
                      const SizedBox(height: 8),
                      ...cleanNotes.map(
                        (note) => Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDF6F8),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFFF3E4EA),
                            ),
                          ),
                          child: Text(
                            note.text.trim(),
                            style: GoogleFonts.roboto(
                              fontSize: 13.5,
                              color: BloomColors.textDark,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _SectionLabel({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.roboto(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: BloomColors.textDark,
          ),
        ),
      ],
    );
  }
}

class _LogPill extends StatelessWidget {
  final String label;
  final Color color;

  const _LogPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Text(
        label,
        style: GoogleFonts.roboto(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

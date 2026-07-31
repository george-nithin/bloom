import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/cycle.dart';
import '../../models/daily_log.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import 'act_period_symptom_log.dart';

class PeriodHistoryScreen extends StatefulWidget {
  final BloomState state;
  const PeriodHistoryScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<PeriodHistoryScreen> createState() => _PeriodHistoryScreenState();
}

class _PeriodHistoryScreenState extends State<PeriodHistoryScreen> {
  String _filter = 'All'; // All | Regular | Irregular
  final Set<String> _expanded = {};

  // ── Helpers ───────────────────────────────────────────────────────────────

  List<Cycle> get _sortedCycles {
    final c = List<Cycle>.from(widget.state.cycles);
    c.sort((a, b) => b.startDate.compareTo(a.startDate));
    return c;
  }

  int get _avgCycleLen => widget.state.cyLen > 0 ? widget.state.cyLen : 28;

  bool _isIrregular(Cycle cycle, int index, List<Cycle> all) {
    // all sorted newest-first, so we need the previous cycle (index+1)
    if (index + 1 >= all.length) return false;
    final prev = all[index + 1];
    final prevStart = DateTime.parse(prev.startDate);
    final predicted = prevStart.add(Duration(days: _avgCycleLen));
    final actual = DateTime.parse(cycle.startDate);
    final deviation = actual.difference(predicted).inDays.abs();
    return deviation > 2;
  }

  int _deviationDays(Cycle cycle, int index, List<Cycle> all) {
    if (index + 1 >= all.length) return 0;
    final prev = all[index + 1];
    final prevStart = DateTime.parse(prev.startDate);
    final predicted = prevStart.add(Duration(days: _avgCycleLen));
    final actual = DateTime.parse(cycle.startDate);
    return actual.difference(predicted).inDays;
  }

  int _cycleLengthFor(Cycle cycle, int index, List<Cycle> all) {
    if (index + 1 >= all.length) return _avgCycleLen;
    final prev = all[index + 1];
    final prevStart = DateTime.parse(prev.startDate);
    final currStart = DateTime.parse(cycle.startDate);
    return currStart.difference(prevStart).inDays;
  }

  List<DailyLog> _periodLogsFor(Cycle cycle) {
    if (cycle.endDate == null) return [];
    final start = DateTime.parse(cycle.startDate);
    final end = DateTime.parse(cycle.endDate!);
    final logs = <DailyLog>[];
    for (var d = start;
        !d.isAfter(end);
        d = d.add(const Duration(days: 1))) {
      final key = d.toIso8601String().split('T')[0];
      final log = widget.state.dailyLogs[key];
      if (log != null) logs.add(log);
    }
    return logs;
  }

  List<Cycle> get _filteredCycles {
    final all = _sortedCycles;
    return all.asMap().entries.where((e) {
      if (_filter == 'All') return true;
      final irreg = _isIrregular(e.value, e.key, all);
      return _filter == 'Irregular' ? irreg : !irreg;
    }).map((e) => e.value).toList();
  }

  // ── Stats ─────────────────────────────────────────────────────────────────

  Widget _buildStats() {
    final cycles = _sortedCycles;
    final avgPeriodLen = cycles.isNotEmpty && cycles.any((c) => c.periodLength != null)
        ? cycles
                .where((c) => c.periodLength != null)
                .map((c) => c.periodLength!)
                .reduce((a, b) => a + b) /
            cycles.where((c) => c.periodLength != null).length
        : 0.0;
    final irregCount = cycles.asMap().entries.where((e) => _isIrregular(e.value, e.key, cycles)).length;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFC5C82).withOpacity(0.12),
                  const Color(0xFFFFA751).withOpacity(0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFFC5C82).withOpacity(0.25)),
            ),
            child: Row(
              children: [
                _statBox('${cycles.length}', 'Cycles\nLogged', const Color(0xFFFC5C82)),
                _vDivider(),
                _statBox('${_avgCycleLen}d', 'Avg Cycle\nLength', const Color(0xFFFFA751)),
                _vDivider(),
                _statBox(
                  avgPeriodLen > 0 ? '${avgPeriodLen.toStringAsFixed(1)}d' : '—',
                  'Avg Period\nLength',
                  const Color(0xFFFF85A1),
                ),
                _vDivider(),
                _statBox('$irregCount', 'Irregular\nCycles', const Color(0xFFFF6B6B)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statBox(String value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 10,
              color: const Color(0xFF6B5E59),
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _vDivider() => Container(
        height: 36,
        width: 1,
        color: const Color(0xFFFC5C82).withOpacity(0.2),
      );

  // ── Filter tabs ───────────────────────────────────────────────────────────

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Row(
        children: ['All', 'Regular', 'Irregular'].map((f) {
          final active = _filter == f;
          Color tabColor = const Color(0xFFFC5C82);
          if (f == 'Regular') tabColor = const Color(0xFF1DD1A1);
          if (f == 'Irregular') tabColor = const Color(0xFFFF6B6B);
          return GestureDetector(
            onTap: () => setState(() => _filter = f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: active ? tabColor.withOpacity(0.15) : Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? tabColor : const Color(0xFFFFD6E8),
                  width: active ? 1.5 : 1,
                ),
              ),
              child: Text(
                f,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.bold : FontWeight.normal,
                  color: active ? tabColor : const Color(0xFF6B5E59),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Cycle Card ────────────────────────────────────────────────────────────

  Widget _buildCycleCard(Cycle cycle, int index, List<Cycle> allSorted) {
    final start = DateTime.parse(cycle.startDate);
    final end = cycle.endDate != null ? DateTime.parse(cycle.endDate!) : null;
    final logs = _periodLogsFor(cycle);
    final irregFlag = _isIrregular(cycle, index, allSorted);
    final deviation = _deviationDays(cycle, index, allSorted);
    final cycleLen = index + 1 < allSorted.length
        ? _cycleLengthFor(cycle, index, allSorted)
        : null;
    final isExp = _expanded.contains(cycle.id);
    final periodLen = cycle.periodLength ?? (end != null ? end.difference(start).inDays + 1 : null);

    // Symptom frequency summary across period days
    final allSymptoms = <String>[];
    for (final l in logs) allSymptoms.addAll(l.symptoms);
    final sympFreq = <String, int>{};
    for (final s in allSymptoms) sympFreq[s] = (sympFreq[s] ?? 0) + 1;
    final topSymptoms = (sympFreq.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value)))
        .take(3)
        .map((e) => e.key)
        .toList();

    return GestureDetector(
      onTap: () => setState(() {
        if (isExp) _expanded.remove(cycle.id);
        else _expanded.add(cycle.id);
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: irregFlag
                ? const Color(0xFFFF6B6B).withOpacity(0.4)
                : const Color(0xFFFC5C82).withOpacity(0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // ── Card Header ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Period date range
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              end != null
                                  ? '${DateFormat("MMM d").format(start)} – ${DateFormat("MMM d, yyyy").format(end)}'
                                  : DateFormat("MMM d, yyyy").format(start),
                              style: GoogleFonts.outfit(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF2D1B14),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                if (periodLen != null) ...[
                                  _miniChip('$periodLen days', const Color(0xFFFC5C82)),
                                  const SizedBox(width: 6),
                                ],
                                if (cycleLen != null)
                                  _miniChip('Cycle: ${cycleLen}d', const Color(0xFFFFA751)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Irregular badge
                      if (irregFlag)
                        Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF6B6B).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: const Color(0xFFFF6B6B).withOpacity(0.5)),
                              ),
                              child: Text(
                                '⚠️ Irregular',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFFFF6B6B),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              deviation > 0
                                  ? '${deviation}d late'
                                  : '${deviation.abs()}d early',
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                color: const Color(0xFFFF6B6B),
                              ),
                            ),
                          ],
                        )
                      else if (index + 1 < allSorted.length)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1DD1A1).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: const Color(0xFF1DD1A1).withOpacity(0.4)),
                          ),
                          child: Text(
                            '✅ Regular',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1DD1A1),
                            ),
                          ),
                        ),

                      const SizedBox(width: 8),
                      Icon(
                        isExp ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                        color: const Color(0xFFA89B94),
                        size: 22,
                      ),
                    ],
                  ),
                  // Top symptoms preview
                  if (topSymptoms.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      children: topSymptoms
                          .map((s) => _miniChip(s, const Color(0xFFA89B94), textColor: const Color(0xFF6B5E59)))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),

            // ── Expanded: per-day breakdown ──────────────────────────────
            if (isExp) ...[
              Container(
                height: 1,
                color: const Color(0xFFFC5C82).withOpacity(0.1),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Breakdown',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF6B5E59),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (logs.isEmpty)
                      Text(
                        'No daily symptoms logged for this cycle.\nTap a period day on the calendar to log.',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFFA89B94),
                        ),
                      )
                    else
                      ...logs.map((log) => _buildDayRow(log, cycle)),
                    // Log symptoms button for this cycle
                    if (end != null && !start.isAfter(DateTime.now())) ...[
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PeriodSymptomLogScreen(
                              state: widget.state,
                              date: DateTime.now().isAfter(end) ? end : DateTime.now(),
                            ),
                          ),
                        ).then((_) => setState(() {})),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFC5C82), Color(0xFFFFA751)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '+ Log symptoms for this cycle',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDayRow(DailyLog log, Cycle cycle) {
    final date = DateTime.parse(log.date);
    final start = DateTime.parse(cycle.startDate);
    final dayNum = date.difference(start).inDays + 1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: const Color(0xFFFC5C82).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              'D$dayNum',
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFFC5C82),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      DateFormat('MMM d').format(date),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                    if (log.flow != null) ...[
                      const SizedBox(width: 8),
                      _miniChip(_flowEmoji(log.flow!), const Color(0xFFFC5C82)),
                    ],
                    if (log.painLevel != null && log.painLevel! > 0) ...[
                      const SizedBox(width: 6),
                      _miniChip('Pain: ${log.painLevel}', const Color(0xFFFF9F43)),
                    ],
                  ],
                ),
                if (log.symptoms.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 4,
                    children: log.symptoms
                        .take(4)
                        .map((s) => _miniChip(s, const Color(0xFFA89B94),
                            textColor: const Color(0xFF6B5E59)))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _flowEmoji(String flow) {
    switch (flow) {
      case 'spotting': return '💧 Spotting';
      case 'light': return '🩸 Light';
      case 'medium': return '🩸 Medium';
      case 'heavy': return '🩸 Heavy';
      default: return flow;
    }
  }

  Widget _miniChip(String label, Color color, {Color? textColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          color: textColor ?? color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredCycles;
    final allSorted = _sortedCycles;

    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      body: Stack(
        children: [
          // Background gradient
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.4, -0.8),
                  radius: 1.1,
                  colors: [Color(0xFFFFD6E8), Color(0xFFFFF5F8), Color(0xFFFFF8F0)],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // App Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Color(0xFF2D1B14)),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Period History',
                        style: GoogleFonts.outfit(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D1B14),
                        ),
                      ),
                    ],
                  ),
                ),

                // Stats row
                _buildStats(),

                // Filter tabs
                _buildFilters(),

                // List
                Expanded(
                  child: filtered.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 32),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) {
                            final cycle = filtered[i];
                            final globalIdx =
                                allSorted.indexWhere((c) => c.id == cycle.id);
                            return _buildCycleCard(cycle, globalIdx, allSorted);
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🩸', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text(
            'No cycles logged yet',
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D1B14),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start logging your period to see history here.',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFFA89B94),
            ),
          ),
        ],
      ),
    );
  }
}

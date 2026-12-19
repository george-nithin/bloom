import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';

import '../../intelligence/health_intelligence_service.dart';
import '../../models/cycle.dart';
import '../../models/daily_log.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../../theme/bloom_theme.dart';
import '../subscription/premium_gate.dart';
import 'act_period_history.dart';
import 'dialogs/log_period_dialog.dart';

enum _RangeFilter { threeMonths, sixMonths, oneYear, all }

class PeriodAnalyticsScreen extends StatefulWidget {
  final HealthIntelligenceService? intelligenceService;

  const PeriodAnalyticsScreen({super.key, this.intelligenceService});

  @override
  State<PeriodAnalyticsScreen> createState() => _PeriodAnalyticsScreenState();
}

class _PeriodAnalyticsScreenState extends State<PeriodAnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  _RangeFilter _rangeFilter = _RangeFilter.sixMonths;
  int? _selectedTrendIndex;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Dynamic Data Computations ─────────────────────────────────────────────

  List<Cycle> _sortedCycles(BloomState state) {
    final c = List<Cycle>.from(state.cycles);
    c.sort((a, b) => a.startDate.compareTo(b.startDate));
    return c;
  }

  List<Cycle> _filteredCycles(List<Cycle> all) {
    if (_rangeFilter == _RangeFilter.all || all.isEmpty) return all;
    final now = DateTime.now();
    final cutoff = switch (_rangeFilter) {
      _RangeFilter.threeMonths => now.subtract(const Duration(days: 95)),
      _RangeFilter.sixMonths => now.subtract(const Duration(days: 185)),
      _RangeFilter.oneYear => now.subtract(const Duration(days: 365)),
      _RangeFilter.all => DateTime(1970),
    };
    final filtered = all.where((c) {
      final dt = DateTime.tryParse(c.startDate);
      return dt != null && !dt.isBefore(cutoff);
    }).toList();
    // If the range filter has fewer than 2 cycles but user has older history,
    // fall back to all cycles so the chart stays meaningful.
    return filtered.length >= 2 ? filtered : all;
  }

  List<int> _computeCycleLengths(List<Cycle> cycles) {
    final List<int> result = [];
    for (int i = 1; i < cycles.length; i++) {
      final prev = DateTime.tryParse(cycles[i - 1].startDate);
      final curr = DateTime.tryParse(cycles[i].startDate);
      if (prev != null && curr != null) {
        final diff = curr.difference(prev).inDays;
        if (diff > 0) result.add(diff);
      }
    }
    return result;
  }

  double _computeStdDev(List<int> lengths, {double? ssotStdDev}) {
    if (ssotStdDev != null && lengths.length >= 2) return ssotStdDev;
    if (lengths.length < 2) return 0.0;
    final mean = lengths.reduce((a, b) => a + b) / lengths.length;
    final variance =
        lengths.fold<double>(0, (s, v) => s + math.pow(v - mean, 2)) /
            lengths.length;
    return math.sqrt(variance);
  }

  int _computeRegularityScore(List<Cycle> cycles, List<int> lengths, int avg) {
    final stabilityResult = widget.intelligenceService?.stabilityEngine.compute();
    if (stabilityResult != null) {
      return stabilityResult.score.clamp(0, 100);
    }
    if (lengths.isEmpty) return cycles.isNotEmpty ? 92 : 0;
    int regular = 0;
    for (final len in lengths) {
      if ((len - avg).abs() <= 3 && len >= 21 && len <= 35) regular++;
    }
    return ((regular / lengths.length) * 100).round().clamp(0, 100);
  }

  List<DailyLog> _computePeriodLogs(BloomState state, List<Cycle> cycles) {
    final logs = <DailyLog>[];
    for (final log in state.dailyLogs.values) {
      bool isPeriod =
          log.isPeriodDay || (log.flow != null && log.flow!.isNotEmpty);
      if (!isPeriod && cycles.isNotEmpty) {
        final logDate = DateTime.tryParse(log.date);
        if (logDate != null) {
          for (final c in cycles) {
            final s = DateTime.tryParse(c.startDate);
            if (s != null) {
              final e = c.endDate != null
                  ? DateTime.tryParse(c.endDate!)
                  : s.add(Duration(days: (c.periodLength ?? 5) - 1));
              if (e != null && !logDate.isBefore(s) && !logDate.isAfter(e)) {
                isPeriod = true;
                break;
              }
            }
          }
        }
      }
      if (isPeriod) logs.add(log);
    }
    logs.sort((a, b) => a.date.compareTo(b.date));
    return logs;
  }

  Map<String, int> _computeSymptomFreq(List<DailyLog> logs) {
    final map = <String, int>{};
    for (final log in logs) {
      for (final s in log.symptoms) {
        map[s] = (map[s] ?? 0) + 1;
      }
    }
    return map;
  }

  Map<String, int> _computeFlowCounts(List<DailyLog> logs) {
    final map = <String, int>{
      'spotting': 0,
      'light': 0,
      'medium': 0,
      'heavy': 0,
    };
    for (final log in logs) {
      final f = log.flow?.toLowerCase();
      if (f != null && map.containsKey(f)) {
        map[f] = (map[f] ?? 0) + 1;
      }
    }
    return map;
  }

  // ── Main Build ────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // Watch both BloomState and CycleState so any new log updates immediately
    final state = context.watch<BloomState>();
    context.watch<CycleState>();

    if (!state.isPremium) {
      return const PremiumLockedScaffold(
        featureName: 'Advanced Period Analytics',
        description:
            'Explore multi-cycle length trends, symptom patterns, and long-term menstrual regularity insights.',
        icon: Icons.insights_rounded,
        highlights: [
          '3-month, 6-month, 1-year & all-time cycle charts',
          'Symptom & pain frequency breakdowns',
          'Cycle length variability & deviation insights',
        ],
      );
    }

    final allCycles = _sortedCycles(state);
    final filteredCycles = _filteredCycles(allCycles);
    final centralStats = state.cycleStatistics;
    final centralHistory = state.normalizedCycleHistory;
    final allLengths = centralHistory.validIntervals
        .map((iv) => iv.lengthDays)
        .toList(growable: false);
    final filteredLengths = _rangeFilter == _RangeFilter.all
        ? allLengths
        : _computeCycleLengths(filteredCycles);
    final avgCycle = centralStats.effectiveCycleLength;
    final avgPeriod = centralStats.effectivePeriodLength;
    final regularityScore =
        _computeRegularityScore(allCycles, allLengths, avgCycle);
    final periodLogs = _computePeriodLogs(state, allCycles);
    final symptomFreq = _computeSymptomFreq(periodLogs);
    final flowCounts = _computeFlowCounts(periodLogs);
    final painLogs = periodLogs.where((l) => l.painLevel != null).toList();
    final ci = state.cycInfo();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F6),
      body: Column(
        children: [
          // ── Atmospheric Rose-to-Ivory Top Header ────────────────────────
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFBE1EC),
                  Color(0xFFFFF4EE),
                  Color(0xFFFAF8F6),
                ],
                stops: [0.0, 0.58, 1.0],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                    child: Row(
                      children: [
                        _SoftCircleIconBtn(
                          icon: Icons.arrow_back_ios_new_rounded,
                          size: 16,
                          onTap: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'Period Analytics',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.roboto(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF231B18),
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Today, ${DateFormat('d MMMM').format(DateTime.now())}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.roboto(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF8C7E77),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _SoftCircleIconBtn(
                          icon: Icons.add_rounded,
                          size: 20,
                          accent: true,
                          onTap: () => showLogPeriodDialog(
                            context,
                            state,
                            () => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Modern Segmented Pill Tab Bar ─────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2ECE8),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          color: const Color(0xFF231B18),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        labelColor: Colors.white,
                        unselectedLabelColor: const Color(0xFF6B5E59),
                        labelStyle: GoogleFonts.roboto(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                        unselectedLabelStyle: GoogleFonts.roboto(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                        labelPadding: EdgeInsets.zero,
                        tabs: const [
                          Tab(text: 'Overview'),
                          Tab(text: 'Pain'),
                          Tab(text: 'Flow'),
                          Tab(text: 'Symptoms'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Tab Views ───────────────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const BouncingScrollPhysics(),
              children: [
                _buildOverviewTab(
                  state: state,
                  allCycles: allCycles,
                  filteredCycles: filteredCycles,
                  allLengths: allLengths,
                  filteredLengths: filteredLengths,
                  avgCycle: avgCycle,
                  avgPeriod: avgPeriod,
                  regularityScore: regularityScore,
                  symptomFreq: symptomFreq,
                  cycleDay: ci.day,
                  phaseName: ci.phase,
                ),
                _buildPainTab(painLogs),
                _buildFlowTab(flowCounts, periodLogs),
                _buildSymptomsTab(symptomFreq, periodLogs),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // TAB 1: OVERVIEW (Reference 1 + Reference 2 Fusion, 100% Dynamic)
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildOverviewTab({
    required BloomState state,
    required List<Cycle> allCycles,
    required List<Cycle> filteredCycles,
    required List<int> allLengths,
    required List<int> filteredLengths,
    required int avgCycle,
    required int avgPeriod,
    required int regularityScore,
    required Map<String, int> symptomFreq,
    required int cycleDay,
    required String phaseName,
  }) {
    final hasCycles = allCycles.isNotEmpty;
    final hasPeriodData =
        allCycles.any((c) => c.periodLength != null || c.endDate != null) ||
            state.dailyLogs.values.any((l) => l.isPeriodDay);
    final stdDev = _computeStdDev(allLengths);

    final topSymptoms = symptomFreq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final String insightBanner = !hasCycles
        ? 'Log your first period to unlock live cycle insights'
        : 'Day $cycleDay · $phaseName phase — ${_phaseHeadline(phaseName)}';

    final String correlationText = _buildCorrelationNarrative(
      hasCycles: hasCycles,
      cycleCount: allCycles.length,
      avgCycle: avgCycle,
      avgPeriod: avgPeriod,
      stdDev: stdDev,
      regularityScore: regularityScore,
      topSymptoms: topSymptoms.map((e) => e.key).take(3).toList(),
    );

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        // ── 1. Luminous Atmospheric Rhythm Curve (Reference 2) ─────────────
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFF0E6E2)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF231B18).withValues(alpha: 0.035),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Column(
              children: [
                Container(
                  height: 158,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFFCE2EE),
                        Color(0xFFFFF4EE),
                        Colors.white,
                      ],
                      stops: [0.0, 0.55, 1.0],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: CustomPaint(
                    painter: _CycleRhythmCurvePainter(
                      cycleDay: cycleDay.clamp(1, avgCycle),
                      cycleLength: avgCycle.clamp(21, 40),
                      ovulationDay: (avgCycle - 14).clamp(10, avgCycle - 4),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    children: [
                      // Day axis labels
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          'Day 1',
                          'Day ${(avgCycle * 0.25).round()}',
                          'Day ${(avgCycle * 0.5).round()}',
                          'Day ${(avgCycle * 0.75).round()}',
                          'Day $avgCycle',
                        ]
                            .map(
                              (l) => Flexible(
                                child: Text(
                                  l,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.roboto(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF9C8F89),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 14),
                      // Soft frosted insight callout pill
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F4F2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 15,
                              color: Color(0xFF3DA6A6),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                insightBanner,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.roboto(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF3B302C),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        // ── 2. Cycle Breakdown 2×2 Grid (Reference 1) ──────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Cycle Breakdown',
            style: GoogleFonts.roboto(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF231B18),
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _BreakdownMetricCard(
                icon: Icons.loop_rounded,
                accent: const Color(0xFFE07A5F),
                label: 'Avg Cycle',
                value: hasCycles ? '$avgCycle' : '—',
                unit: hasCycles ? 'days' : '',
                caption: hasCycles
                    ? (avgCycle >= 21 && avgCycle <= 35
                        ? 'Within typical range'
                        : 'Outside 21–35d range')
                    : 'No cycles logged yet',
                captionColor: hasCycles
                    ? const Color(0xFF4F7A65)
                    : const Color(0xFF9C8F89),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BreakdownMetricCard(
                icon: Icons.water_drop_rounded,
                accent: BloomColors.primary,
                label: 'Avg Period',
                value: hasPeriodData ? '$avgPeriod' : '—',
                unit: hasPeriodData ? 'days' : '',
                caption: hasPeriodData
                    ? 'Typical flow span'
                    : 'No periods logged yet',
                captionColor: hasPeriodData
                    ? const Color(0xFF8C5CF2)
                    : const Color(0xFF9C8F89),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _BreakdownMetricCard(
                icon: Icons.graphic_eq_rounded,
                accent: const Color(0xFF3DA6A6),
                label: 'Variation',
                value: allLengths.length >= 2 ? '±${stdDev.toStringAsFixed(1)}' : '—',
                unit: allLengths.length >= 2 ? 'days' : '',
                caption: allLengths.length >= 2
                    ? (stdDev <= 2.5 ? 'Steady rhythm' : 'Slight variation')
                    : 'Needs 2+ cycles',
                captionColor: const Color(0xFF3DA6A6),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BreakdownMetricCard(
                icon: Icons.calendar_today_rounded,
                accent: const Color(0xFFE59A28),
                label: 'Tracked',
                value: '${allCycles.length}',
                unit: allCycles.length == 1 ? 'cycle' : 'cycles',
                caption: hasCycles
                    ? 'Latest: ${_shortDate(allCycles.last.startDate)}'
                    : 'Tap + to log',
                captionColor: const Color(0xFF9C8F89),
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        // ── 3. Hatched Band Cycle Dynamics Chart + Range Pills (Ref 1) ─────
        Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFFF0E6E2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Cycle Length Trend',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.roboto(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF231B18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Normal: 21–35d',
                    style: GoogleFonts.roboto(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF9C8F89),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Time-range pills (Reference 1)
              Row(
                children: [
                  _rangePill('3M', _RangeFilter.threeMonths),
                  const SizedBox(width: 8),
                  _rangePill('6M', _RangeFilter.sixMonths),
                  const SizedBox(width: 8),
                  _rangePill('1Y', _RangeFilter.oneYear),
                  const SizedBox(width: 8),
                  _rangePill('All', _RangeFilter.all),
                ],
              ),
              const SizedBox(height: 18),
              if (filteredLengths.isEmpty)
                _buildInlineEmptyState(
                  icon: Icons.show_chart_rounded,
                  title: 'Not enough cycle data',
                  subtitle:
                      'Log at least 2 period start dates to see your cycle length dynamics and normal range band.',
                )
              else
                _buildHatchedTrendChart(filteredCycles, filteredLengths),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // ── 4. Cycle & Symptom Correlation + Alignment Bar (Reference 2) ───
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFFF0E6E2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 16,
                    color: BloomColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Cycle & Rhythm Correlation',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.roboto(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF231B18),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                correlationText,
                style: GoogleFonts.roboto(
                  fontSize: 13.8,
                  height: 1.55,
                  color: const Color(0xFF5D504B),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    hasCycles ? '$regularityScore' : '—',
                    style: GoogleFonts.roboto(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF231B18),
                      height: 1.0,
                      letterSpacing: -1.0,
                    ),
                  ),
                  if (hasCycles) ...[
                    const SizedBox(width: 4),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '/ 100',
                        style: GoogleFonts.roboto(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF9C8F89),
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Flexible(
                    child: Text(
                      hasCycles ? '$phaseName Phase' : 'No phase yet',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.roboto(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: BloomColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Cycle Alignment Score',
                style: GoogleFonts.roboto(
                  fontSize: 12,
                  color: const Color(0xFF8C7E77),
                ),
              ),
              const SizedBox(height: 14),
              _PhaseAlignmentBar(
                progress: hasCycles
                    ? (cycleDay / avgCycle).clamp(0.03, 0.97)
                    : 0.12,
              ),
              if (topSymptoms.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  'Tags',
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF231B18),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: topSymptoms.take(6).map((e) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F2F0),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '${e.key} · ${e.value}x',
                        style: GoogleFonts.roboto(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF4A3D38),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 22),

        // ── 5. Cycle History Rows (Reference 1 "All Health Data" style) ────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'Cycle History',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.roboto(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF231B18),
                  letterSpacing: -0.3,
                ),
              ),
            ),
            if (allCycles.isNotEmpty)
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PeriodHistoryScreen(),
                    ),
                  );
                },
                child: Text(
                  'See all',
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        if (allCycles.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFF0E6E2)),
            ),
            child: _buildInlineEmptyState(
              icon: Icons.history_rounded,
              title: 'No cycle history recorded yet',
              subtitle:
                  'Your logged periods and cycle lengths will appear here automatically.',
            ),
          )
        else
          ...allCycles.reversed.take(5).toList().asMap().entries.map((entry) {
            final idx = entry.key;
            final cycle = entry.value;
            final originalIdx = allCycles.length - 1 - idx;
            int? cycleLen;
            if (originalIdx > 0) {
              final prev = DateTime.tryParse(allCycles[originalIdx - 1].startDate);
              final curr = DateTime.tryParse(cycle.startDate);
              if (prev != null && curr != null) {
                cycleLen = curr.difference(prev).inDays;
              }
            }
            return _CycleHistoryDataRow(
              cycle: cycle,
              cycleLength: cycleLen,
              avgCycle: avgCycle,
            );
          }),
        ],
      ),
    );
  }

  Widget _rangePill(String label, _RangeFilter filter) {
    final active = _rangeFilter == filter;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _rangeFilter = filter;
          _selectedTrendIndex = null;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? const Color(0xFF231B18) : const Color(0xFFF5EFEA),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : const Color(0xFF6B5E59),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHatchedTrendChart(List<Cycle> cycles, List<int> lengths) {
    final selectedIdx =
        (_selectedTrendIndex ?? (lengths.length - 1)).clamp(0, lengths.length - 1);
    final labels = <String>[];
    for (int i = 1; i < cycles.length; i++) {
      final dt = DateTime.tryParse(cycles[i].startDate);
      labels.add(dt != null ? DateFormat('MMM').format(dt) : 'C$i');
    }

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            return GestureDetector(
              onTapDown: (details) {
                if (lengths.length <= 1) return;
                final frac = (details.localPosition.dx / w).clamp(0.0, 1.0);
                final idx = (frac * (lengths.length - 1)).round();
                setState(() => _selectedTrendIndex = idx);
              },
              child: SizedBox(
                height: 168,
                width: w,
                child: CustomPaint(
                  painter: _HatchedCycleTrendPainter(
                    lengths: lengths,
                    selectedIndex: selectedIdx,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: labels
              .take(6)
              .map(
                (l) => Flexible(
                  child: Text(
                    l,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF9C8F89),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // TAB 2: PAIN
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildPainTab(List<DailyLog> painLogs) {
    if (painLogs.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFF0E6E2)),
            ),
            child: _buildInlineEmptyState(
              icon: Icons.healing_rounded,
              title: 'No pain levels logged yet',
              subtitle:
                  'Log pain intensity during your period days to see trends and comfort patterns.',
            ),
          ),
        ],
      );
    }

    final values = painLogs.map((l) => l.painLevel ?? 0).toList();
    final avgPain = values.reduce((a, b) => a + b) / values.length;
    final maxPain = values.reduce(math.max);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFFF0E6E2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pain Level',
                style: GoogleFonts.roboto(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF231B18),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _BreakdownMetricCard(
                      icon: Icons.show_chart_rounded,
                      accent: const Color(0xFFE07A5F),
                      label: 'Average Pain',
                      value: avgPain.toStringAsFixed(1),
                      unit: '/ 10',
                      caption: avgPain <= 3
                          ? 'Mild discomfort'
                          : avgPain <= 6
                              ? 'Moderate cramps'
                              : 'Intense pain',
                      captionColor: const Color(0xFFE07A5F),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BreakdownMetricCard(
                      icon: Icons.warning_amber_rounded,
                      accent: const Color(0xFFD94F4F),
                      label: 'Peak Logged',
                      value: '$maxPain',
                      unit: '/ 10',
                      caption: '${painLogs.length} period logs',
                      captionColor: const Color(0xFF9C8F89),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ...painLogs.reversed.take(8).map((log) {
                final lvl = (log.painLevel ?? 0).clamp(0, 10);
                final frac = lvl / 10.0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 64,
                        child: Text(
                          _shortDate(log.date),
                          style: GoogleFonts.roboto(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6B5E59),
                          ),
                        ),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: frac.clamp(0.06, 1.0),
                            minHeight: 10,
                            backgroundColor: const Color(0xFFF5EFEA),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              lvl >= 7
                                  ? const Color(0xFFD94F4F)
                                  : lvl >= 4
                                      ? const Color(0xFFE07A5F)
                                      : const Color(0xFFE5A93B),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 34,
                        child: Text(
                          '$lvl/10',
                          textAlign: TextAlign.end,
                          style: GoogleFonts.roboto(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF231B18),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // TAB 3: FLOW
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildFlowTab(Map<String, int> flowCounts, List<DailyLog> periodLogs) {
    final total = flowCounts.values.fold<int>(0, (s, v) => s + v);
    if (total == 0) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFF0E6E2)),
            ),
            child: _buildInlineEmptyState(
              icon: Icons.water_drop_outlined,
              title: 'No flow data logged yet',
              subtitle:
                  'Track spotting, light, medium, or heavy flow to understand your bleeding profile.',
            ),
          ),
        ],
      );
    }

    final items = [
      ('Spotting', flowCounts['spotting'] ?? 0, const Color(0xFFF3B6C6)),
      ('Light', flowCounts['light'] ?? 0, const Color(0xFFF58CA8)),
      ('Medium', flowCounts['medium'] ?? 0, BloomColors.primary),
      ('Heavy', flowCounts['heavy'] ?? 0, const Color(0xFFB82B54)),
    ];

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFFF0E6E2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Flow Distribution',
                style: GoogleFonts.roboto(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF231B18),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Based on $total logged flow ${total == 1 ? 'day' : 'days'}',
                style: GoogleFonts.roboto(
                  fontSize: 12.5,
                  color: const Color(0xFF8C7E77),
                ),
              ),
              const SizedBox(height: 18),
              // Segmented proportion bar
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  height: 16,
                  child: Row(
                    children: items
                        .where((e) => e.$2 > 0)
                        .map(
                          (e) => Expanded(
                            flex: e.$2,
                            child: Container(
                              margin: const EdgeInsets.only(right: 2),
                              color: e.$3,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              ...items.map((e) {
                final pct = ((e.$2 / total) * 100).round();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: e.$3,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          e.$1,
                          style: GoogleFonts.roboto(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF231B18),
                          ),
                        ),
                      ),
                      Text(
                        '${e.$2}d ($pct%)',
                        style: GoogleFonts.roboto(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF6B5E59),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // TAB 4: SYMPTOMS
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildSymptomsTab(
    Map<String, int> symptomFreq,
    List<DailyLog> periodLogs,
  ) {
    if (symptomFreq.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFF0E6E2)),
            ),
            child: _buildInlineEmptyState(
              icon: Icons.spa_outlined,
              title: 'No symptoms logged yet',
              subtitle:
                  'Log symptoms on your period days to discover your most recurring patterns.',
            ),
          ),
        ],
      );
    }

    final sorted = symptomFreq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxCount = sorted.first.value;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFFF0E6E2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Common Symptoms',
                style: GoogleFonts.roboto(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF231B18),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ranked by frequency across ${periodLogs.length} period logs',
                style: GoogleFonts.roboto(
                  fontSize: 12.5,
                  color: const Color(0xFF8C7E77),
                ),
              ),
              const SizedBox(height: 18),
              ...sorted.take(10).map((entry) {
                final frac = (entry.value / maxCount).clamp(0.1, 1.0);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              entry.key,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.roboto(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF231B18),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${entry.value} ${entry.value == 1 ? 'time' : 'times'}',
                            style: GoogleFonts.roboto(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF8C7E77),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: frac,
                          minHeight: 8,
                          backgroundColor: const Color(0xFFF5EFEA),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            BloomColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  // ── Helper Widgets & Copy ─────────────────────────────────────────────────

  Widget _buildInlineEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: Color(0xFFF8F2F0),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: BloomColors.primary, size: 22),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF231B18),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(
            fontSize: 12.5,
            color: const Color(0xFF8C7E77),
            height: 1.45,
          ),
        ),
      ],
    );
  }

  String _phaseHeadline(String phase) {
    final p = phase.toLowerCase();
    if (p.contains('menstru')) return 'rest & gentle care';
    if (p.contains('follic')) return 'energy & clarity rising';
    if (p.contains('ovulat')) return 'peak vitality window';
    return 'winding down for your next cycle';
  }

  String _buildCorrelationNarrative({
    required bool hasCycles,
    required int cycleCount,
    required int avgCycle,
    required int avgPeriod,
    required double stdDev,
    required int regularityScore,
    required List<String> topSymptoms,
  }) {
    if (!hasCycles) {
      return 'Once you log your period dates and symptoms, Bloom automatically correlates your cycle length, phase shifts, and recurring symptoms here.';
    }
    final symPart = topSymptoms.isNotEmpty
        ? ' Your most frequent logged signals are ${topSymptoms.join(', ')}.'
        : ' Log daily symptoms to uncover deeper phase correlations.';
    if (cycleCount == 1) {
      return 'You have 1 cycle logged with an average period of $avgPeriod days. Log one more period start to calculate cycle-to-cycle regularity.$symPart';
    }
    final stabilityWord = stdDev <= 2.5 ? 'consistent' : 'moderately variable';
    return 'Across $cycleCount tracked cycles, your rhythm has been $stabilityWord with an average length of $avgCycle days ($regularityScore% alignment) and $avgPeriod-day periods.$symPart';
  }

  String _shortDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return DateFormat('MMM d').format(dt);
  }
}

// ── Reusable Sub-Widgets ────────────────────────────────────────────────────

class _SoftCircleIconBtn extends StatelessWidget {
  final IconData icon;
  final double size;
  final bool accent;
  final VoidCallback onTap;

  const _SoftCircleIconBtn({
    required this.icon,
    required this.size,
    this.accent = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: accent
              ? const Color(0xFF231B18)
              : Colors.white.withValues(alpha: 0.85),
          shape: BoxShape.circle,
          border: Border.all(
            color: accent
                ? const Color(0xFF231B18)
                : const Color(0xFFEDE4E0),
          ),
        ),
        child: Icon(
          icon,
          size: size,
          color: accent ? Colors.white : const Color(0xFF231B18),
        ),
      ),
    );
  }
}

class _BreakdownMetricCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String label;
  final String value;
  final String unit;
  final String caption;
  final Color captionColor;

  const _BreakdownMetricCard({
    required this.icon,
    required this.accent,
    required this.label,
    required this.value,
    required this.unit,
    required this.caption,
    required this.captionColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF0E6E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: accent),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF8C7E77),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: GoogleFonts.roboto(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF231B18),
                    letterSpacing: -0.6,
                  ),
                ),
                if (unit.isNotEmpty) ...[
                  const SizedBox(width: 5),
                  Text(
                    unit,
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF9C8F89),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.roboto(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: captionColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhaseAlignmentBar extends StatelessWidget {
  final double progress;

  const _PhaseAlignmentBar({required this.progress});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final markerLeft =
            (w * progress - 5).clamp(0.0, math.max(0.0, w - 10)).toDouble();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 10,
              width: w,
              child: Stack(
                children: [
                  Positioned(
                    left: markerLeft,
                    top: 0,
                    child: const Icon(
                      Icons.arrow_drop_down_rounded,
                      size: 16,
                      color: Color(0xFF231B18),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  flex: 20,
                  child: Container(
                    height: 16,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF8F7A), Color(0xFFFFB27D)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  flex: 30,
                  child: Container(
                    height: 16,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFC178), Color(0xFFFFDC98)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  flex: 20,
                  child: Container(
                    height: 16,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7EC5EE), Color(0xFF8BE2B0)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  flex: 30,
                  child: Container(
                    height: 16,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF8F96), Color(0xFFFFB673)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                _MiniPhaseLabel('Period'),
                _MiniPhaseLabel('Follicular'),
                _MiniPhaseLabel('Ovulation'),
                _MiniPhaseLabel('Luteal'),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _MiniPhaseLabel extends StatelessWidget {
  final String text;
  const _MiniPhaseLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.roboto(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF9C8F89),
        ),
      ),
    );
  }
}

class _CycleHistoryDataRow extends StatelessWidget {
  final Cycle cycle;
  final int? cycleLength;
  final int avgCycle;

  const _CycleHistoryDataRow({
    required this.cycle,
    required this.cycleLength,
    required this.avgCycle,
  });

  @override
  Widget build(BuildContext context) {
    final start = DateTime.tryParse(cycle.startDate);
    final end = cycle.endDate != null ? DateTime.tryParse(cycle.endDate!) : null;
    final dateLabel = start != null
        ? (end != null
            ? '${DateFormat('MMM d').format(start)} – ${DateFormat('MMM d').format(end)}'
            : DateFormat('MMM d, yyyy').format(start))
        : cycle.startDate;
    final pLen = cycle.periodLength ?? 5;
    final isRegular = cycleLength == null ||
        ((cycleLength! - avgCycle).abs() <= 3 &&
            cycleLength! >= 21 &&
            cycleLength! <= 35);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0E6E2)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isRegular
                  ? const Color(0xFFFFEEF4)
                  : const Color(0xFFFFF3E6),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.water_drop_rounded,
              size: 19,
              color: isRegular ? BloomColors.primary : const Color(0xFFE59A28),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF231B18),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  cycleLength != null
                      ? '$cycleLength-day cycle · $pLen-day period'
                      : '$pLen-day period logged',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    fontSize: 12,
                    color: const Color(0xFF8C7E77),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: isRegular
                  ? const Color(0xFFEBF7F1)
                  : const Color(0xFFFFF2E5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              isRegular ? 'Regular' : 'Varied',
              style: GoogleFonts.roboto(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isRegular
                    ? const Color(0xFF3A8E62)
                    : const Color(0xFFD97D28),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Custom Painters ─────────────────────────────────────────────────────────

/// Luminous smooth hormone/cycle rhythm curve (inspired by Reference 2).
class _CycleRhythmCurvePainter extends CustomPainter {
  final int cycleDay;
  final int cycleLength;
  final int ovulationDay;

  const _CycleRhythmCurvePainter({
    required this.cycleDay,
    required this.cycleLength,
    required this.ovulationDay,
  });

  double _waveY(double t, Size size) {
    final ovFrac = (ovulationDay / cycleLength).clamp(0.32, 0.65);
    // Gentle rise to ovulation peak, soft secondary luteal rise
    final mainPeak = math.exp(-math.pow((t - ovFrac) / 0.14, 2)) * 0.44;
    final secondary = math.exp(-math.pow((t - 0.78) / 0.16, 2)) * 0.16;
    final base = 0.76 - mainPeak - secondary;
    return size.height * base.clamp(0.24, 0.82);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    const steps = 60;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = size.width * t;
      final y = _waveY(t, size);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    // Soft glowing aura under curve
    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFFFB28A).withValues(alpha: 0.24),
          const Color(0xFF9ADDF0).withValues(alpha: 0.18),
          Colors.white.withValues(alpha: 0.0),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    // Multi-tone luminous curve stroke
    final strokePaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFF38A7A),
          Color(0xFFF6B96E),
          Color(0xFF7BC8E8),
          Color(0xFF7AD69E),
          Color(0xFFF5A372),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, strokePaint);

    // Draw dashed vertical guide + glowing dot for current cycle day & ovulation
    final todayFrac = ((cycleDay - 1) / math.max(1, cycleLength - 1))
        .clamp(0.05, 0.95);
    final ovFrac = (ovulationDay / cycleLength).clamp(0.32, 0.65);

    _drawHighlightNode(canvas, size, ovFrac, const Color(0xFF66C88C));
    _drawHighlightNode(canvas, size, todayFrac, BloomColors.primary);
  }

  void _drawHighlightNode(Canvas canvas, Size size, double frac, Color color) {
    final x = size.width * frac;
    final y = _waveY(frac, size);

    // Subtle vertical dashed line
    final dashPaint = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..strokeWidth = 1.2;
    double currY = y + 8;
    while (currY < size.height - 6) {
      canvas.drawLine(Offset(x, currY), Offset(x, currY + 4), dashPaint);
      currY += 8;
    }

    // Outer glow + white ring + colored core
    canvas.drawCircle(
      Offset(x, y),
      10,
      Paint()..color = color.withValues(alpha: 0.20),
    );
    canvas.drawCircle(Offset(x, y), 6, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(x, y), 3.6, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CycleRhythmCurvePainter oldDelegate) =>
      oldDelegate.cycleDay != cycleDay ||
      oldDelegate.cycleLength != cycleLength ||
      oldDelegate.ovulationDay != ovulationDay;
}

/// Hatched confidence-band line chart with floating dark pill (Reference 1).
class _HatchedCycleTrendPainter extends CustomPainter {
  final List<int> lengths;
  final int selectedIndex;

  const _HatchedCycleTrendPainter({
    required this.lengths,
    required this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const padTop = 34.0;
    const padBottom = 14.0;
    const padH = 14.0;
    final chartH = size.height - padTop - padBottom;
    final chartW = size.width - padH * 2;

    const minY = 18.0;
    const maxY = 40.0;

    double yFor(double val) {
      final norm = ((val - minY) / (maxY - minY)).clamp(0.0, 1.0);
      return padTop + chartH * (1.0 - norm);
    }

    double xFor(int i) {
      if (lengths.length <= 1) return size.width / 2;
      return padH + (chartW * i / (lengths.length - 1));
    }

    // 1. Diagonal hatched normal band (21–35 days)
    final bandTop = yFor(35);
    final bandBottom = yFor(21);
    final bandRect = Rect.fromLTRB(padH, bandTop, size.width - padH, bandBottom);

    canvas.save();
    canvas.clipRect(bandRect);
    canvas.drawRect(
      bandRect,
      Paint()..color = const Color(0xFFF6EFEA).withValues(alpha: 0.55),
    );
    final hatchPaint = Paint()
      ..color = const Color(0xFFE7DDD6)
      ..strokeWidth = 2.0;
    for (double x = -bandRect.height; x < bandRect.width + bandRect.height; x += 12) {
      canvas.drawLine(
        Offset(bandRect.left + x, bandRect.bottom),
        Offset(bandRect.left + x + bandRect.height, bandRect.top),
        hatchPaint,
      );
    }
    canvas.restore();

    // 2. Trend line
    final points = List.generate(
      lengths.length,
      (i) => Offset(xFor(i), yFor(lengths[i].toDouble())),
    );
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(
      linePath,
      Paint()
        ..color = const Color(0xFFD68D4A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // 3. Vertical dashed cursor line at selectedIndex
    final selPt = points[selectedIndex];
    final dashPaint = Paint()
      ..color = const Color(0xFF231B18).withValues(alpha: 0.35)
      ..strokeWidth = 1.2;
    double dy = padTop - 4;
    while (dy < size.height - padBottom) {
      canvas.drawLine(Offset(selPt.dx, dy), Offset(selPt.dx, dy + 3), dashPaint);
      dy += 6;
    }

    // Selected node dot
    canvas.drawCircle(selPt, 6, Paint()..color = Colors.white);
    canvas.drawCircle(selPt, 4, Paint()..color = const Color(0xFF231B18));

    // 4. Floating dark charcoal value pill at top of cursor
    final pillText = '${lengths[selectedIndex]}d';
    final tp = TextPainter(
      text: TextSpan(
        text: pillText,
        style: GoogleFonts.roboto(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final pillW = tp.width + 18;
    final pillH = 22.0;
    final pillLeft = (selPt.dx - pillW / 2).clamp(4.0, size.width - pillW - 4);
    final pillRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(pillLeft, 4, pillW, pillH),
      const Radius.circular(11),
    );
    canvas.drawRRect(pillRect, Paint()..color = const Color(0xFF231B18));
    tp.paint(
      canvas,
      Offset(pillLeft + (pillW - tp.width) / 2, 4 + (pillH - tp.height) / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _HatchedCycleTrendPainter oldDelegate) =>
      oldDelegate.lengths != lengths ||
      oldDelegate.selectedIndex != selectedIndex;
}

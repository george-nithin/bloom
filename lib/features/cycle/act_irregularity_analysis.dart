import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';

import '../../domain/reproductive/reproductive.dart';
import '../../models/cycle.dart';
import '../../models/daily_log.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../../state/reproductive_input_adapter.dart';
import '../../theme/bloom_theme.dart';
import '../subscription/premium_gate.dart';
import 'dialogs/log_period_dialog.dart';

class CycleDeviationRow {
  final int cycleIndex;
  final DateTime startDate;
  final int lengthDays;
  final int deviationDays;

  const CycleDeviationRow({
    required this.cycleIndex,
    required this.startDate,
    required this.lengthDays,
    required this.deviationDays,
  });
}

/// Pure, accurate cycle analytics calculator grounded in standard clinical
/// regularity ranges (21–35 day cycle length, <= 7 day cycle-to-cycle spread).
class CycleAnalysisMetrics {
  final int totalCycles;
  final List<int> validCycleLengths;
  final List<int> periodLengths;
  final int averageCycleLength;
  final int averagePeriodLength;
  final int? shortestCycle;
  final int? longestCycle;
  final int? variationDays;
  final double regularityScore; // 0.0..1.0
  final String statusLabel;
  final Color statusColor;
  final DateTime? nextExpectedPeriod;
  final List<CycleDeviationRow> historyRows;
  final List<MapEntry<String, int>> topSymptoms;

  const CycleAnalysisMetrics({
    required this.totalCycles,
    required this.validCycleLengths,
    required this.periodLengths,
    required this.averageCycleLength,
    required this.averagePeriodLength,
    required this.shortestCycle,
    required this.longestCycle,
    required this.variationDays,
    required this.regularityScore,
    required this.statusLabel,
    required this.statusColor,
    required this.nextExpectedPeriod,
    required this.historyRows,
    required this.topSymptoms,
  });

  /// Builds [CycleAnalysisMetrics] directly from the authoritative central
  /// SSOT [NormalizedCycleHistory] and [CycleStatistics] without duplicating
  /// interval filtering or average formulas.
  static CycleAnalysisMetrics fromSsot({
    required NormalizedCycleHistory history,
    required CycleStatistics statistics,
    required Map<String, DailyLog> dailyLogs,
  }) {
    final validLengths = history.validIntervals
        .map((iv) => iv.lengthDays)
        .toList(growable: false);
    final intervalStarts = history.validIntervals
        .map((iv) => DateTime(iv.startDate.year, iv.startDate.month, iv.startDate.day))
        .toList(growable: false);
    final pLengths = history.statisticalCyclesAsc
        .map((c) => c.observedPeriodLength)
        .whereType<int>()
        .toList(growable: false);

    final avgCycle = statistics.effectiveCycleLength;
    final avgPeriod = statistics.effectivePeriodLength;
    final shortest = statistics.shortestCycleDays;
    final longest = statistics.longestCycleDays;
    final spread = statistics.variationSpreadDays;

    // Regularity classification (ACOG/FIGO: 21-35d length, <=7d variation)
    final double regScore;
    final String status;
    final Color color;

    if (validLengths.isEmpty) {
      regScore = 1.0;
      status = 'Building baseline';
      color = const Color(0xFFE85D8A);
    } else {
      final inTypicalRange = validLengths
          .where((l) => l >= 21 && l <= 35 && (l - avgCycle).abs() <= 4)
          .length;
      regScore = (inTypicalRange / validLengths.length).clamp(0.0, 1.0);

      if (spread! <= 7 && avgCycle >= 21 && avgCycle <= 35) {
        status = 'Regular';
        color = const Color(0xFF4EB89B);
      } else if (spread <= 10) {
        status = 'Slightly variable';
        color = const Color(0xFFE68A2E);
      } else {
        status = 'Variable';
        color = BloomColors.primary;
      }
    }

    // Deviation rows (newest first for scannability)
    final rows = <CycleDeviationRow>[];
    for (int i = 0; i < validLengths.length; i++) {
      rows.add(
        CycleDeviationRow(
          cycleIndex: i + 1,
          startDate: intervalStarts[i],
          lengthDays: validLengths[i],
          deviationDays: validLengths[i] - avgCycle,
        ),
      );
    }
    final sortedRows = rows.reversed.toList();

    // Next expected period
    DateTime? nextPeriod;
    final latest = history.latestCycle;
    if (latest != null) {
      final nextDate = latest.startDate.addDays(avgCycle);
      nextPeriod = DateTime(nextDate.year, nextDate.month, nextDate.day);
    }

    // Top logged symptoms across daily logs
    final freq = <String, int>{};
    for (final log in dailyLogs.values) {
      for (final s in log.symptoms) {
        final clean = s.trim();
        if (clean.isNotEmpty) {
          freq[clean] = (freq[clean] ?? 0) + 1;
        }
      }
    }
    final topSymptoms = freq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return CycleAnalysisMetrics(
      totalCycles: history.allCyclesAsc.length,
      validCycleLengths: validLengths,
      periodLengths: pLengths,
      averageCycleLength: avgCycle,
      averagePeriodLength: avgPeriod,
      shortestCycle: shortest,
      longestCycle: longest,
      variationDays: spread,
      regularityScore: regScore,
      statusLabel: status,
      statusColor: color,
      nextExpectedPeriod: nextPeriod,
      historyRows: sortedRows,
      topSymptoms: topSymptoms.take(4).toList(),
    );
  }

  /// Compatibility entrypoint delegating to SSOT [ReproductiveHealthEngine].
  static CycleAnalysisMetrics compute(
    List<Cycle> rawCycles,
    Map<String, DailyLog> dailyLogs, {
    required int fallbackCycleLength,
    required int fallbackPeriodLength,
  }) {
    final input = ReproductiveInputAdapter.fromRawData(
      cycles: rawCycles,
      dailyLogs: dailyLogs,
      fallbackCycleLength: fallbackCycleLength,
      fallbackPeriodLength: fallbackPeriodLength,
    );
    final engine = ReproductiveHealthEngine();
    final history = engine.normalize(input);
    final stats = engine.computeStatistics(history).value!;
    return fromSsot(
      history: history,
      statistics: stats,
      dailyLogs: dailyLogs,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Modern Redesigned Irregularity Analysis Screen
// ─────────────────────────────────────────────────────────────────────────────

class IrregularityAnalysisScreen extends StatefulWidget {
  const IrregularityAnalysisScreen({super.key});

  @override
  State<IrregularityAnalysisScreen> createState() =>
      _IrregularityAnalysisScreenState();
}

class _IrregularityAnalysisScreenState
    extends State<IrregularityAnalysisScreen> {
  int? _selectedBarIndex;

  @override
  Widget build(BuildContext context) {
    final cycleState = context.watch<CycleState>();
    final bloomState = context.watch<BloomState>();

    if (!bloomState.isPremium) {
      return const PremiumLockedScaffold(
        featureName: 'Cycle Irregularity Analysis',
        description:
            'Detect cycle length deviations, late-period patterns, and clinical irregularity signals across your history.',
        icon: Icons.analytics_rounded,
        highlights: [
          'Cycle-by-cycle deviation tracking',
          'Irregularity pattern detection & clinical flags',
          'Personalized recommendations based on your logs',
        ],
      );
    }

    final metrics = CycleAnalysisMetrics.fromSsot(
      history: bloomState.normalizedCycleHistory,
      statistics: bloomState.cycleStatistics,
      dailyLogs: cycleState.dailyLogs.isNotEmpty
          ? cycleState.dailyLogs
          : bloomState.dailyLogs,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F6),
      body: Column(
        children: [
          // ── Atmospheric Pastel Top Header ─────────────────────────────────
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
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: Row(
                  children: [
                    _SoftHeaderButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      size: 16,
                      onTap: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            'Cycle Regularity',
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
                            'Clinical range: 21–35 days',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.roboto(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF8C7E77),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _SoftHeaderButton(
                      icon: Icons.add_rounded,
                      size: 20,
                      dark: true,
                      onTap: () => showLogPeriodDialog(
                        context,
                        bloomState,
                        () => setState(() {}),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Body ──────────────────────────────────────────────────────────
          Expanded(
            child: metrics.totalCycles == 0
                ? _buildEmptyState(context, bloomState)
                : SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildRegularityHero(metrics),
                        const SizedBox(height: 18),
                        _buildMetricsGrid(metrics),
                        if (metrics.validCycleLengths.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          _buildVariationChartCard(metrics),
                        ],
                        if (metrics.historyRows.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          _buildDeviationHistoryCard(metrics),
                        ],
                        const SizedBox(height: 20),
                        _buildClinicalTakeawaysCard(metrics),
                        const SizedBox(height: 18),
                        _buildMedicalFooter(),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ── 1. Empty State ────────────────────────────────────────────────────────

  Widget _buildEmptyState(BuildContext context, BloomState bloomState) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFF0E6E2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 140,
                height: 96,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SvgPicture.asset(
                    'assets/images/assessments/pcod.svg',
                    fit: BoxFit.cover,
                    placeholderBuilder: (_) => const Icon(
                      Icons.insights_rounded,
                      size: 48,
                      color: BloomColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Start your regularity baseline',
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF231B18),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Log at least two period start dates so Bloom can measure your cycle spread, stability score, and phase regularity.',
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 13.5,
                  color: const Color(0xFF7A6D67),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => showLogPeriodDialog(
                    context,
                    bloomState,
                    () => setState(() {}),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: Text(
                    'Log Period',
                    style: GoogleFonts.roboto(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF231B18),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── 2. Animated Regularity Score Hero Card ────────────────────────────────

  Widget _buildRegularityHero(CycleAnalysisMetrics m) {
    final pct = (m.regularityScore * 100).round();
    final nextText = m.nextExpectedPeriod != null
        ? DateFormat('MMM d').format(m.nextExpectedPeriod!)
        : '—';

    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        children: [
          Row(
            children: [
              // Animated Circular Regularity Gauge
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: m.regularityScore),
                duration: const Duration(milliseconds: 780),
                curve: Curves.easeOutCubic,
                builder: (_, val, __) {
                  return SizedBox(
                    width: 112,
                    height: 112,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(112, 112),
                          painter: _RegularityRingPainter(
                            progress: val,
                            color: m.statusColor,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              m.validCycleLengths.isEmpty ? '—' : '$pct%',
                              style: GoogleFonts.roboto(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF231B18),
                                letterSpacing: -0.6,
                              ),
                            ),
                            Text(
                              'Score',
                              style: GoogleFonts.roboto(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF8C7E77),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: m.statusColor.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: m.statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              m.statusLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.roboto(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: m.statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${m.averageCycleLength}-day average',
                      style: GoogleFonts.roboto(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF231B18),
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      m.validCycleLengths.isEmpty
                          ? 'Log 1 more period start to calculate spread.'
                          : 'Next expected around $nextText · ${m.totalCycles} cycles tracked',
                      style: GoogleFonts.roboto(
                        fontSize: 12.5,
                        color: const Color(0xFF7A6D67),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── 3. 2×2 Clinical Breakdown Grid ────────────────────────────────────────

  Widget _buildMetricsGrid(CycleAnalysisMetrics m) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Cycle Spread',
            style: GoogleFonts.roboto(
              fontSize: 17.5,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF231B18),
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _SpreadStatCard(
                icon: Icons.south_rounded,
                accent: const Color(0xFF3DA6A6),
                label: 'Shortest',
                value: m.shortestCycle != null ? '${m.shortestCycle}' : '—',
                unit: m.shortestCycle != null ? 'days' : '',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SpreadStatCard(
                icon: Icons.north_rounded,
                accent: BloomColors.primary,
                label: 'Longest',
                value: m.longestCycle != null ? '${m.longestCycle}' : '—',
                unit: m.longestCycle != null ? 'days' : '',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _SpreadStatCard(
                icon: Icons.compare_arrows_rounded,
                accent: const Color(0xFFE59A28),
                label: 'Variation',
                value: m.variationDays != null ? '${m.variationDays}' : '—',
                unit: m.variationDays != null ? 'd spread' : '',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SpreadStatCard(
                icon: Icons.water_drop_rounded,
                accent: const Color(0xFF8C5CF2),
                label: 'Avg Period',
                value: '${m.averagePeriodLength}',
                unit: 'days',
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── 4. Hatched-Band Cycle Variation Chart ─────────────────────────────────

  Widget _buildVariationChartCard(CycleAnalysisMetrics m) {
    final lengths = m.validCycleLengths;
    final selIdx =
        (_selectedBarIndex ?? (lengths.length - 1)).clamp(0, lengths.length - 1);
    final selLen = lengths[selIdx];
    final diff = selLen - m.averageCycleLength;
    final diffStr = diff == 0 ? 'On average' : (diff > 0 ? '+${diff}d vs avg' : '${diff}d vs avg');

    return Container(
      padding: const EdgeInsets.all(18),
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
                  'Length Variation',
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6EFEA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${selLen}d · $diffStr',
                  style: GoogleFonts.roboto(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF231B18),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              return GestureDetector(
                onTapDown: (details) {
                  if (lengths.length <= 1) return;
                  final frac = (details.localPosition.dx / w).clamp(0.0, 1.0);
                  final idx = (frac * (lengths.length - 1)).round();
                  setState(() => _selectedBarIndex = idx);
                },
                child: SizedBox(
                  height: 164,
                  width: w,
                  child: CustomPaint(
                    painter: _VariationBandPainter(
                      lengths: lengths,
                      avgCycle: m.averageCycleLength,
                      selectedIndex: selIdx,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Hatched zone = 21–35d normal range',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    fontSize: 11,
                    color: const Color(0xFF9C8F89),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Tap to inspect',
                style: GoogleFonts.roboto(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: BloomColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── 5. Cycle-by-Cycle Deviation Rows ──────────────────────────────────────

  Widget _buildDeviationHistoryCard(CycleAnalysisMetrics m) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFF0E6E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cycle-by-Cycle Breakdown',
            style: GoogleFonts.roboto(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF231B18),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Deviation compared to your ${m.averageCycleLength}-day average',
            style: GoogleFonts.roboto(
              fontSize: 12,
              color: const Color(0xFF8C7E77),
            ),
          ),
          const SizedBox(height: 14),
          ...m.historyRows.take(6).map((row) {
            final inRange = row.lengthDays >= 21 &&
                row.lengthDays <= 35 &&
                row.deviationDays.abs() <= 4;
            final badgeColor = inRange
                ? const Color(0xFF3A8E62)
                : (row.deviationDays.abs() <= 7
                    ? const Color(0xFFD97D28)
                    : BloomColors.primary);
            final devText = row.deviationDays == 0
                ? '0d'
                : (row.deviationDays > 0
                    ? '+${row.deviationDays}d'
                    : '${row.deviationDays}d');

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF7F5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.13),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '#${row.cycleIndex}',
                      style: GoogleFonts.roboto(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: badgeColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('MMM d, yyyy').format(row.startDate),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.roboto(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF231B18),
                          ),
                        ),
                        Text(
                          inRange ? 'Within typical range' : 'Notable shift',
                          style: GoogleFonts.roboto(
                            fontSize: 11.5,
                            color: const Color(0xFF8C7E77),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${row.lengthDays}d',
                        style: GoogleFonts.roboto(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF231B18),
                        ),
                      ),
                      Text(
                        devText,
                        style: GoogleFonts.roboto(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: badgeColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── 6. Clinical Takeaways & Symptom Tags ──────────────────────────────────

  Widget _buildClinicalTakeawaysCard(CycleAnalysisMetrics m) {
    final bullets = <String>[
      if (m.variationDays == null)
        'Log one more period start date to unlock full cycle-to-cycle variation tracking.'
      else if (m.variationDays! <= 7 &&
          m.averageCycleLength >= 21 &&
          m.averageCycleLength <= 35)
        'Your ${m.variationDays}-day spread is within the typical clinical regularity threshold (≤ 7 days).'
      else
        'Your cycles varied by ${m.variationDays} days. Stress, sleep shifts, travel, or hormonal changes can influence cycle timing.',
      'Typical adult menstrual cycles range between 21 and 35 days with bleeding lasting 2–7 days.',
      if (m.statusLabel == 'Variable')
        'If wide cycle variation continues for 3 or more cycles, consider sharing this history with your gynecologist.',
    ];

    return Container(
      padding: const EdgeInsets.all(18),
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
              Text(
                'Key Takeaways',
                style: GoogleFonts.roboto(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF231B18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...bullets.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 7, right: 10),
                    decoration: const BoxDecoration(
                      color: BloomColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      b,
                      style: GoogleFonts.roboto(
                        fontSize: 13.5,
                        color: const Color(0xFF5D504B),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (m.topSymptoms.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Most Logged Symptoms',
              style: GoogleFonts.roboto(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF231B18),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: m.topSymptoms
                  .map(
                    (e) => Container(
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
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMedicalFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.info_outline_rounded,
          size: 14,
          color: Color(0xFF9C8F89),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            'For cycle awareness only — consult a doctor for medical diagnosis.',
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 11.5,
              color: const Color(0xFF9C8F89),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Reusable Sub-Widgets & Painters ─────────────────────────────────────────

class _SoftHeaderButton extends StatelessWidget {
  final IconData icon;
  final double size;
  final bool dark;
  final VoidCallback onTap;

  const _SoftHeaderButton({
    required this.icon,
    required this.size,
    this.dark = false,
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
          color: dark
              ? const Color(0xFF231B18)
              : Colors.white.withValues(alpha: 0.88),
          shape: BoxShape.circle,
          border: Border.all(
            color: dark ? const Color(0xFF231B18) : const Color(0xFFEDE4E0),
          ),
        ),
        child: Icon(
          icon,
          size: size,
          color: dark ? Colors.white : const Color(0xFF231B18),
        ),
      ),
    );
  }
}

class _SpreadStatCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String label;
  final String value;
  final String unit;

  const _SpreadStatCard({
    required this.icon,
    required this.accent,
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF8C7E77),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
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
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF231B18),
                    letterSpacing: -0.5,
                  ),
                ),
                if (unit.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  Text(
                    unit,
                    style: GoogleFonts.roboto(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF9C8F89),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RegularityRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _RegularityRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 8;
    const strokeW = 10.0;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW,
    );

    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      rect,
      -pi / 2,
      2 * pi * progress.clamp(0.05, 1.0),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RegularityRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _VariationBandPainter extends CustomPainter {
  final List<int> lengths;
  final int avgCycle;
  final int selectedIndex;

  const _VariationBandPainter({
    required this.lengths,
    required this.avgCycle,
    required this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const padTop = 28.0;
    const padBottom = 14.0;
    const padH = 14.0;
    final chartH = size.height - padTop - padBottom;
    final chartW = size.width - padH * 2;

    const minY = 16.0;
    const maxY = 42.0;

    double yFor(double val) {
      final norm = ((val - minY) / (maxY - minY)).clamp(0.0, 1.0);
      return padTop + chartH * (1.0 - norm);
    }

    double xFor(int i) {
      if (lengths.length <= 1) return size.width / 2;
      return padH + (chartW * i / (lengths.length - 1));
    }

    // 1. Diagonal hatched normal range band (21–35d)
    final bandRect = Rect.fromLTRB(
      padH,
      yFor(35),
      size.width - padH,
      yFor(21),
    );
    canvas.save();
    canvas.clipRect(bandRect);
    canvas.drawRect(
      bandRect,
      Paint()..color = const Color(0xFFF6EFEA).withValues(alpha: 0.6),
    );
    final hatchPaint = Paint()
      ..color = const Color(0xFFE7DDD6)
      ..strokeWidth = 2.0;
    for (double x = -bandRect.height;
        x < bandRect.width + bandRect.height;
        x += 12) {
      canvas.drawLine(
        Offset(bandRect.left + x, bandRect.bottom),
        Offset(bandRect.left + x + bandRect.height, bandRect.top),
        hatchPaint,
      );
    }
    canvas.restore();

    // 2. Subtle dashed average line
    final avgY = yFor(avgCycle.toDouble());
    final avgPaint = Paint()
      ..color = const Color(0xFF8C7E77).withValues(alpha: 0.35)
      ..strokeWidth = 1.2;
    double dx = padH;
    while (dx < size.width - padH) {
      canvas.drawLine(Offset(dx, avgY), Offset(dx + 4, avgY), avgPaint);
      dx += 8;
    }

    // 3. Trend line & nodes
    final pts = List.generate(
      lengths.length,
      (i) => Offset(xFor(i), yFor(lengths[i].toDouble())),
    );
    if (pts.length > 1) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (int i = 1; i < pts.length; i++) {
        path.lineTo(pts[i].dx, pts[i].dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = BloomColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    for (int i = 0; i < pts.length; i++) {
      final inRange = lengths[i] >= 21 && lengths[i] <= 35;
      final dotColor = inRange ? const Color(0xFF4EB89B) : BloomColors.primary;
      canvas.drawCircle(pts[i], 5, Paint()..color = Colors.white);
      canvas.drawCircle(pts[i], 3.4, Paint()..color = dotColor);
    }

    // 4. Selected cursor + dark charcoal value pill
    final selPt = pts[selectedIndex];
    final cursorPaint = Paint()
      ..color = const Color(0xFF231B18).withValues(alpha: 0.35)
      ..strokeWidth = 1.2;
    double cy = padTop - 2;
    while (cy < size.height - padBottom) {
      canvas.drawLine(Offset(selPt.dx, cy), Offset(selPt.dx, cy + 3), cursorPaint);
      cy += 6;
    }
    canvas.drawCircle(selPt, 6.5, Paint()..color = Colors.white);
    canvas.drawCircle(selPt, 4.2, Paint()..color = const Color(0xFF231B18));

    final tp = TextPainter(
      text: TextSpan(
        text: '${lengths[selectedIndex]}d',
        style: GoogleFonts.roboto(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final pillW = tp.width + 16;
    final pillH = 21.0;
    final pillLeft = (selPt.dx - pillW / 2).clamp(4.0, size.width - pillW - 4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(pillLeft, 2, pillW, pillH),
        const Radius.circular(11),
      ),
      Paint()..color = const Color(0xFF231B18),
    );
    tp.paint(
      canvas,
      Offset(pillLeft + (pillW - tp.width) / 2, 2 + (pillH - tp.height) / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _VariationBandPainter oldDelegate) =>
      oldDelegate.lengths != lengths ||
      oldDelegate.avgCycle != avgCycle ||
      oldDelegate.selectedIndex != selectedIndex;
}

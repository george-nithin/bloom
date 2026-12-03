import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/cycle.dart';
import '../../models/daily_log.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../../theme/bloom_theme.dart';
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

  static CycleAnalysisMetrics compute(
    List<Cycle> rawCycles,
    Map<String, DailyLog> dailyLogs, {
    required int fallbackCycleLength,
    required int fallbackPeriodLength,
  }) {
    final safeFallbackCycle = fallbackCycleLength > 0 ? fallbackCycleLength : 28;
    final safeFallbackPeriod = fallbackPeriodLength > 0 ? fallbackPeriodLength : 5;

    final dated = <({Cycle cycle, DateTime start})>[];
    for (final c in rawCycles) {
      final parsed = DateTime.tryParse(c.startDate);
      if (parsed != null) {
        dated.add((
          cycle: c,
          start: DateTime(parsed.year, parsed.month, parsed.day),
        ));
      }
    }
    dated.sort((a, b) => a.start.compareTo(b.start));

    // 1. Valid cycle intervals (filter out sub-15-day duplicate/spotting logs)
    final validLengths = <int>[];
    final intervalStarts = <DateTime>[];
    for (int i = 1; i < dated.length; i++) {
      final diff = dated[i].start.difference(dated[i - 1].start).inDays;
      if (diff >= 15 && diff <= 90) {
        validLengths.add(diff);
        intervalStarts.add(dated[i - 1].start);
      }
    }

    final avgCycle = validLengths.isNotEmpty
        ? (validLengths.reduce((a, b) => a + b) / validLengths.length).round()
        : safeFallbackCycle;

    // 2. Period durations (explicit endDate or recorded periodLength)
    final pLengths = <int>[];
    for (final entry in dated) {
      final endRaw = entry.cycle.endDate;
      if (endRaw != null && endRaw.isNotEmpty) {
        final end = DateTime.tryParse(endRaw);
        if (end != null) {
          final days = end.difference(entry.start).inDays + 1;
          if (days >= 1 && days <= 15) {
            pLengths.add(days);
            continue;
          }
        }
      }
      if (entry.cycle.periodLength != null &&
          entry.cycle.periodLength! >= 1 &&
          entry.cycle.periodLength! <= 15) {
        pLengths.add(entry.cycle.periodLength!);
      }
    }
    final avgPeriod = pLengths.isNotEmpty
        ? (pLengths.reduce((a, b) => a + b) / pLengths.length).round()
        : safeFallbackPeriod;

    final shortest = validLengths.isEmpty ? null : validLengths.reduce(min);
    final longest = validLengths.isEmpty ? null : validLengths.reduce(max);
    final spread = (shortest != null && longest != null) ? longest - shortest : null;

    // 3. Regularity classification (ACOG/FIGO: 21-35d length, <=7d variation)
    final double regScore;
    final String status;
    final Color color;

    if (validLengths.isEmpty) {
      regScore = 1.0;
      status = 'Building baseline';
      color = const Color(0xFFE85D8A);
    } else {
      final inTypicalRange =
          validLengths.where((l) => l >= 21 && l <= 35 && (l - avgCycle).abs() <= 4).length;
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

    // 4. Deviation rows (newest first for scannability)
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

    // 5. Next expected period
    final DateTime? nextPeriod = dated.isEmpty
        ? null
        : dated.last.start.add(Duration(days: avgCycle));

    // 6. Top logged symptoms across daily logs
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
      totalCycles: dated.length,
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
}

/// High-priority editorial Cycle Analysis page grounded in accurate cycle data,
/// using Bloom asset illustrations cleanly where visuals add clarity.
class IrregularityAnalysisScreen extends StatefulWidget {
  const IrregularityAnalysisScreen({super.key});

  @override
  State<IrregularityAnalysisScreen> createState() =>
      _IrregularityAnalysisScreenState();
}

class _IrregularityAnalysisScreenState
    extends State<IrregularityAnalysisScreen> {
  @override
  Widget build(BuildContext context) {
    final cycleState = context.watch<CycleState>();
    final bloomState = context.watch<BloomState>();

    final metrics = CycleAnalysisMetrics.compute(
      cycleState.cycles.isNotEmpty ? cycleState.cycles : bloomState.cycles,
      cycleState.dailyLogs.isNotEmpty
          ? cycleState.dailyLogs
          : bloomState.dailyLogs,
      fallbackCycleLength: bloomState.cyLen,
      fallbackPeriodLength: bloomState.pLen,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: BloomColors.textDark,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              BloomColors.primary,
              Color(0xFFE85D8A),
              BloomColors.gradientBottom,
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ).createShader(bounds),
          child: Text(
            'Cycle Analysis',
            style: GoogleFonts.roboto(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
        ),
      ),
      body: metrics.totalCycles == 0
          ? _buildEmptyState(context, bloomState)
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Editorial Hero Card with asset illustration
                  _buildHeroCard(metrics),
                  const SizedBox(height: 16),

                  // 2. Shortest / Average / Longest Metrics Strip
                  _buildRangeStrip(metrics),
                  const SizedBox(height: 20),

                  // 3. Cycle Length Bar Chart (when 2+ cycles exist)
                  if (metrics.validCycleLengths.isNotEmpty) ...[
                    _buildCycleChartCard(metrics),
                    const SizedBox(height: 20),
                  ],

                  // 4. Period & Symptom Patterns Card (with subtle SVG illustration)
                  _buildPeriodAndSymptomCard(metrics),
                  const SizedBox(height: 20),

                  // 5. Cycle-by-Cycle History Table
                  if (metrics.historyRows.isNotEmpty) ...[
                    _buildHistoryCard(metrics),
                    const SizedBox(height: 20),
                  ],

                  // 6. Short, Factual Takeaways (human tone, no AI fluff)
                  _buildTakeawaysCard(metrics),
                ],
              ),
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context, BloomState bloomState) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 150,
              child: Image.asset(
                'assets/images/woman_flat.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No cycle history yet',
              style: GoogleFonts.roboto(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Log your period dates to see accurate cycle averages, regularity, and symptom patterns.',
              textAlign: TextAlign.center,
              style: GoogleFonts.roboto(
                fontSize: 13.5,
                color: const Color(0xFF7B6B68),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: () {
                showLogPeriodDialog(context, bloomState, () {
                  if (mounted) setState(() {});
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: Text(
                'Log your first period',
                style: GoogleFonts.roboto(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard(CycleAnalysisMetrics m) {
    final nextText = m.nextExpectedPeriod != null
        ? 'Next period ~${DateFormat('MMM d').format(m.nextExpectedPeriod!)}'
        : '${m.totalCycles} ${m.totalCycles == 1 ? 'cycle' : 'cycles'} logged';

    return Container(
      key: const ValueKey('cycle_analysis_hero_card'),
      padding: const EdgeInsets.fromLTRB(20, 20, 14, 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFEEF5), Color(0xFFFFF8F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: BloomColors.primary.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: m.statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    m.statusLabel,
                    style: GoogleFonts.roboto(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: m.statusColor,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${m.averageCycleLength}-day cycle',
                  style: GoogleFonts.roboto(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${m.averagePeriodLength}-day periods • $nextText',
                  style: GoogleFonts.roboto(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6B5E59),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Based on ${m.totalCycles} logged ${m.totalCycles == 1 ? 'cycle' : 'cycles'}',
                  style: GoogleFonts.roboto(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF9C8B88),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 96,
            height: 112,
            child: Image.asset(
              'assets/images/woman_flat.png',
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRangeStrip(CycleAnalysisMetrics m) {
    return Row(
      children: [
        Expanded(
          child: _MetricBox(
            label: 'Shortest',
            value: m.shortestCycle != null ? '${m.shortestCycle}d' : '—',
            accent: const Color(0xFFE85D8A),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MetricBox(
            label: 'Average',
            value: '${m.averageCycleLength}d',
            accent: BloomColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MetricBox(
            label: 'Longest',
            value: m.longestCycle != null ? '${m.longestCycle}d' : '—',
            accent: const Color(0xFFE68A5C),
          ),
        ),
      ],
    );
  }

  Widget _buildCycleChartCard(CycleAnalysisMetrics m) {
    final displayLengths = m.validCycleLengths.length > 6
        ? m.validCycleLengths.sublist(m.validCycleLengths.length - 6)
        : m.validCycleLengths;
    final maxY = max(38.0, (displayLengths.reduce(max) + 5).toDouble());

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF3E4EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cycle Length History',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: BloomColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Typical adult range: 21–35 days',
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        color: const Color(0xFF8C7B78),
                      ),
                    ),
                  ],
                ),
              ),
              if (m.variationDays != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '±${m.variationDays}d spread',
                    style: GoogleFonts.roboto(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: BloomColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 170,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                minY: 0,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 10,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: const Color(0xFFF3E8EC),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: 10,
                      getTitlesWidget: (val, _) => Text(
                        '${val.toInt()}',
                        style: GoogleFonts.roboto(
                          fontSize: 10.5,
                          color: const Color(0xFF9C8B88),
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, _) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= displayLengths.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '${displayLengths[idx]}d',
                            style: GoogleFonts.roboto(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: BloomColors.textDark,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(displayLengths.length, (i) {
                  final len = displayLengths[i];
                  final isNormal = len >= 21 && len <= 35;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: len.toDouble(),
                        width: 22,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: isNormal
                              ? const [
                                  Color(0xFFF6B2C6),
                                  BloomColors.primary,
                                ]
                              : const [
                                  Color(0xFFF7C9A8),
                                  Color(0xFFE68A2E),
                                ],
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodAndSymptomCard(CycleAnalysisMetrics m) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF3E4EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Period & Symptom Patterns',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: BloomColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Average bleeding length: ${m.averagePeriodLength} days',
                      style: GoogleFonts.roboto(
                        fontSize: 12.5,
                        color: const Color(0xFF7B6B68),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 44,
                height: 44,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: SvgPicture.asset(
                  'assets/images/periods/hotwaterbag.svg',
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (m.topSymptoms.isEmpty)
            Text(
              'Log daily symptoms to see your most frequent patterns here.',
              style: GoogleFonts.roboto(
                fontSize: 12.5,
                color: const Color(0xFF8C7B78),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: m.topSymptoms.map((entry) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4F7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: BloomColors.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    '${entry.key} · ${entry.value}×',
                    style: GoogleFonts.roboto(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: BloomColors.textDark,
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(CycleAnalysisMetrics m) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF3E4EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Cycles',
            style: GoogleFonts.roboto(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: BloomColors.textDark,
            ),
          ),
          const SizedBox(height: 14),
          ...m.historyRows.take(6).map((row) {
            final dev = row.deviationDays;
            final devLabel = dev == 0
                ? 'On avg'
                : (dev > 0 ? '+${dev}d' : '${dev}d');
            final isClose = dev.abs() <= 3;
            final pillColor = isClose
                ? const Color(0xFF4EB89B)
                : const Color(0xFFE68A2E);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('MMM d, yyyy').format(row.startDate),
                          style: GoogleFonts.roboto(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: BloomColors.textDark,
                          ),
                        ),
                        Text(
                          'Cycle ${row.cycleIndex}',
                          style: GoogleFonts.roboto(
                            fontSize: 11.5,
                            color: const Color(0xFF8C7B78),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${row.lengthDays} days',
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: pillColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      devLabel,
                      style: GoogleFonts.roboto(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: pillColor,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTakeawaysCard(CycleAnalysisMetrics m) {
    final notes = <String>[];
    if (m.validCycleLengths.isEmpty) {
      notes.add(
        'Log one more period start to calculate your exact cycle length and variation.',
      );
    } else {
      notes.add(
        'Your recorded cycles ranged from ${m.shortestCycle} to ${m.longestCycle} days (${m.variationDays}-day spread).',
      );
      if (m.averageCycleLength >= 21 && m.averageCycleLength <= 35) {
        notes.add(
          'Your ${m.averageCycleLength}-day average sits comfortably inside the typical 21–35 day range.',
        );
      } else {
        notes.add(
          'Your ${m.averageCycleLength}-day average falls outside the typical 21–35 day range — worth sharing with a clinician if it persists.',
        );
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F8),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: BloomColors.primary.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Summary',
            style: GoogleFonts.roboto(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: BloomColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          ...notes.map(
            (n) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 6, right: 8),
                    child: CircleAvatar(
                      radius: 2.5,
                      backgroundColor: BloomColors.primary,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      n,
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        color: const Color(0xFF5D4E4A),
                        height: 1.4,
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

class _MetricBox extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;

  const _MetricBox({
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF3E4EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF8C7B78),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.roboto(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

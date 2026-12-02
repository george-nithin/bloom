import 'dart:math';
import 'dart:math' as math;
import 'dart:ui';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/cycle.dart';
import '../../models/daily_log.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../../theme/bloom_theme.dart';
import '../../intelligence/health_intelligence_service.dart';
import 'act_period_history.dart';
import 'dialogs/log_period_dialog.dart';
import '../subscription/act_subscription_plans.dart';
import '../../widgets/bloom_dial_chart.dart';
import 'package:provider/provider.dart';

class PeriodAnalyticsScreen extends StatefulWidget {
  final HealthIntelligenceService? intelligenceService;

  const PeriodAnalyticsScreen({Key? key, this.intelligenceService})
    : super(key: key);

  @override
  State<PeriodAnalyticsScreen> createState() => _PeriodAnalyticsScreenState();
}

class _PeriodAnalyticsScreenState extends State<PeriodAnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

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

  // ── Data helpers ──────────────────────────────────────────────────────────

  List<Cycle> get _sortedCycles {
    final c = List<Cycle>.from(context.read<BloomState>().cycles);
    c.sort((a, b) => a.startDate.compareTo(b.startDate));
    return c;
  }

  int get _avgCycleLen {
    final lens = _cycleLengths;
    if (lens.isNotEmpty) {
      return (lens.reduce((a, b) => a + b) / lens.length).round();
    }
    return context.read<BloomState>().cyLen > 0
        ? context.read<BloomState>().cyLen
        : 28;
  }

  int get _avgPeriodLen {
    final cycles = context
        .read<BloomState>()
        .cycles
        .where((c) => c.periodLength != null)
        .toList();
    if (cycles.isNotEmpty) {
      final total = cycles.fold<int>(0, (sum, c) => sum + c.periodLength!);
      return (total / cycles.length).round();
    }
    return context.read<BloomState>().pLen > 0
        ? context.read<BloomState>().pLen
        : 5;
  }

  List<int> get _cycleLengths {
    final cycles = _sortedCycles;
    final List<int> result = [];
    for (int i = 1; i < cycles.length; i++) {
      final prev = DateTime.parse(cycles[i - 1].startDate);
      final curr = DateTime.parse(cycles[i].startDate);
      result.add(curr.difference(prev).inDays);
    }
    return result;
  }

  List<int> get _periodLengths => _sortedCycles
      .where((c) => c.periodLength != null)
      .map((c) => c.periodLength!)
      .toList();

  /// All daily logs for period days (from daily logs + period cycles)
  List<DailyLog> get _periodLogs {
    final cycles = _sortedCycles;
    final logs = <DailyLog>[];
    for (final log in context.read<BloomState>().dailyLogs.values) {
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

  /// Symptom frequency map
  Map<String, int> get _symptomFreq {
    final map = <String, int>{};
    for (final log in _periodLogs) {
      for (final s in log.symptoms) {
        map[s] = (map[s] ?? 0) + 1;
      }
    }
    return map;
  }

  /// Pain levels over time (period day logs only, sorted)
  List<FlSpot> get _painSpots {
    final logs = _periodLogs.where((l) => l.painLevel != null).toList();
    return logs
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.painLevel!.toDouble()))
        .toList();
  }

  /// Flow by intensity counts
  Map<String, int> get _flowCounts {
    final map = <String, int>{
      'spotting': 0,
      'light': 0,
      'medium': 0,
      'heavy': 0,
    };
    for (final log in _periodLogs) {
      if (log.flow != null && map.containsKey(log.flow)) {
        map[log.flow!] = (map[log.flow!] ?? 0) + 1;
      }
    }
    return map;
  }

  bool _isIrregular(int index, List<Cycle> all) {
    if (index == 0) return false;
    final prev = DateTime.parse(all[index - 1].startDate);
    final predicted = prev.add(Duration(days: _avgCycleLen));
    final actual = DateTime.parse(all[index].startDate);
    return actual.difference(predicted).inDays.abs() > 2;
  }

  // ── Summary Cards ─────────────────────────────────────────────────────────

  Widget _buildSummaryCards() {
    final cycleLens = _cycleLengths;
    final periodLens = _periodLengths;
    final cycles = _sortedCycles;
    final irregCount = cycles
        .asMap()
        .entries
        .where((e) => _isIrregular(e.key, cycles))
        .length;
    final stabilityResult = widget.intelligenceService?.stabilityEngine
        .compute();
    final consistency =
        stabilityResult?.score ??
        (cycles.length > 1
            ? ((cycles.length - 1 - irregCount) / (cycles.length - 1) * 100)
                  .round()
            : 100);

    return SizedBox(
      height: 142,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        physics: const BouncingScrollPhysics(),
        children: [
          _summaryCard(
            '${cycles.length}',
            'Total\nCycles',
            BloomColors.primary,
            Icons.loop_rounded,
            svgAsset: 'assets/images/periods/hotwaterbag.svg',
          ),
          _summaryCard(
            cycleLens.isNotEmpty
                ? '${(cycleLens.reduce((a, b) => a + b) / cycleLens.length).round()}d'
                : '—',
            'Avg Cycle\nLength',
            const Color(0xFFE85D8A),
            Icons.calendar_month_rounded,
            svgAsset: 'assets/images/periods/moodswings.svg',
          ),
          _summaryCard(
            periodLens.isNotEmpty
                ? '${(periodLens.reduce((a, b) => a + b) / periodLens.length).round()}d'
                : '—',
            'Avg Period\nLength',
            const Color(0xFFF0788C),
            Icons.water_drop_rounded,
            svgAsset: 'assets/images/periods/discharge.svg',
          ),
          _summaryCard(
            '$consistency%',
            'Cycle\nConsistency',
            const Color(0xFFD96B8A),
            Icons.verified_rounded,
            svgAsset: 'assets/images/periods/notsleeping.svg',
          ),
          _summaryCard(
            '$irregCount',
            'Irregular\nCycles',
            const Color(0xFFE68A5C),
            Icons.auto_graph_rounded,
            svgAsset: 'assets/images/periods/acne.svg',
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
    String value,
    String label,
    Color color,
    IconData icon, {
    String? svgAsset,
  }) {
    return Container(
      width: 118,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.22)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            if (svgAsset != null)
              Positioned(
                right: -6,
                top: -4,
                child: Opacity(
                  opacity: 0.18,
                  child: SvgPicture.asset(
                    svgAsset,
                    width: 52,
                    height: 52,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 16),
                  ),
                  const Spacer(),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: GoogleFonts.roboto(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6B5E59),
                      height: 1.2,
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

  // ── Tab labels ────────────────────────────────────────────────────────────

  Widget _buildTab(String label, IconData icon) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ── Chart: Cycle Lengths ──────────────────────────────────────────────────

  Widget _buildCycleLengthChart() {
    final lengths = _cycleLengths;
    if (lengths.length < 2)
      return _emptyChart(
        'Not enough cycles yet.\nLog at least 3 cycles to see the chart.',
      );
    final cycles = _sortedCycles;
    final avg = lengths.reduce((a, b) => a + b) / lengths.length;

    return _chartCard(
      title: 'Cycle Length',
      subtitle: 'Last ${lengths.length} cycles (days)',
      child: SizedBox(
        height: 200,
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) => FlLine(
                color: const Color(0xFFFC5C82).withOpacity(0.08),
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (v, _) => Text(
                    '${v.round()}',
                    style: GoogleFonts.roboto(
                      fontSize: 10,
                      color: const Color(0xFFA89B94),
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (v, _) {
                    final idx = v.round();
                    if (idx < 0 || idx >= lengths.length)
                      return const SizedBox.shrink();
                    final cycle = idx + 1 < cycles.length
                        ? cycles[idx + 1]
                        : cycles[idx];
                    return Text(
                      DateFormat('MMM').format(DateTime.parse(cycle.startDate)),
                      style: GoogleFonts.roboto(
                        fontSize: 9,
                        color: const Color(0xFFA89B94),
                      ),
                    );
                  },
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            extraLinesData: ExtraLinesData(
              horizontalLines: [
                HorizontalLine(
                  y: avg,
                  color: const Color(0xFFFFA751).withOpacity(0.7),
                  strokeWidth: 1.5,
                  dashArray: [6, 4],
                  label: HorizontalLineLabel(
                    show: true,
                    alignment: Alignment.topRight,
                    labelResolver: (_) => '  avg ${avg.round()}d',
                    style: GoogleFonts.roboto(
                      fontSize: 10,
                      color: const Color(0xFFFFA751),
                    ),
                  ),
                ),
              ],
            ),
            lineBarsData: [
              LineChartBarData(
                spots: lengths
                    .asMap()
                    .entries
                    .map((e) => FlSpot(e.key.toDouble(), e.value.toDouble()))
                    .toList(),
                isCurved: true,
                curveSmoothness: 0.3,
                color: const Color(0xFFFC5C82),
                barWidth: 2.5,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                    radius: 4,
                    color: const Color(0xFFFC5C82),
                    strokeColor: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFFFC5C82).withOpacity(0.2),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Chart: Pain Levels ────────────────────────────────────────────────────

  Widget _buildPainChart() {
    final spots = _painSpots;
    if (spots.isEmpty)
      return _emptyChart(
        'No pain levels logged yet.\nTap a period day to log symptoms.',
      );

    return _chartCard(
      title: 'Pain Level',
      subtitle: 'Across all period days (0–10)',
      child: SizedBox(
        height: 200,
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) => FlLine(
                color: const Color(0xFFFF9F43).withOpacity(0.1),
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (v, _) => Text(
                    '${v.round()}',
                    style: GoogleFonts.roboto(
                      fontSize: 10,
                      color: const Color(0xFFA89B94),
                    ),
                  ),
                ),
              ),
              bottomTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            minY: 0,
            maxY: 10,
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.4,
                color: const Color(0xFFFF9F43),
                barWidth: 2.5,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                    radius: 3,
                    color: const Color(0xFFFF9F43),
                    strokeColor: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFFFF9F43).withOpacity(0.2),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Chart: Flow Distribution ──────────────────────────────────────────────

  Widget _buildFlowChart() {
    final flows = _flowCounts;
    final total = flows.values.fold(0, (a, b) => a + b);
    if (total == 0)
      return _emptyChart(
        'No flow data logged yet.\nLog your period flow to see the chart.',
      );

    final colors = {
      'spotting': const Color(0xFFFFADD2),
      'light': const Color(0xFFFF85A1),
      'medium': const Color(0xFFFC5C82),
      'heavy': const Color(0xFFCC1F52),
    };
    final labels = {
      'spotting': '💧 Spotting',
      'light': '🩸 Light',
      'medium': '🩸 Medium',
      'heavy': '🩸 Heavy',
    };

    return _chartCard(
      title: 'Flow Distribution',
      subtitle: 'Days by intensity',
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 55,
                sections: flows.entries.where((e) => e.value > 0).map((e) {
                  final pct = e.value / total * 100;
                  return PieChartSectionData(
                    value: e.value.toDouble(),
                    color: colors[e.key]!,
                    radius: 55,
                    title: '${pct.round()}%',
                    titleStyle: GoogleFonts.roboto(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: flows.entries.where((e) => e.value > 0).map((e) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: colors[e.key],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${labels[e.key]} (${e.value}d)',
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      color: const Color(0xFF6B5E59),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── Chart: Symptom Frequency ──────────────────────────────────────────────

  Widget _buildSymptomChart() {
    final freq = _symptomFreq;
    if (freq.isEmpty)
      return _emptyChart(
        'No symptoms logged yet.\nTap a period day on the calendar to log.',
      );

    final sorted = freq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxVal = sorted.first.value.toDouble();
    final top = sorted.take(8).toList();

    final barColors = [
      const Color(0xFFFC5C82),
      const Color(0xFFFFA751),
      const Color(0xFFFF85A1),
      const Color(0xFF1DD1A1),
      const Color(0xFF48DBFB),
      const Color(0xFF9B59B6),
      const Color(0xFFFF6B6B),
      const Color(0xFFFECA57),
    ];

    return _chartCard(
      title: 'Common Symptoms',
      subtitle: 'Frequency across all period days',
      child: SizedBox(
        height: 260,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: maxVal * 1.3,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: Colors.black.withOpacity(0.05), strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 48,
                  getTitlesWidget: (v, meta) {
                    final idx = v.round();
                    if (idx < 0 || idx >= top.length)
                      return const SizedBox.shrink();
                    final parts = top[idx].key.split(' ');
                    return SideTitleWidget(
                      meta: meta,
                      child: Column(
                        children: parts
                            .map(
                              (p) => Text(
                                p,
                                style: GoogleFonts.roboto(
                                  fontSize: 8,
                                  color: const Color(0xFF6B5E59),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    );
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (v, _) => Text(
                    '${v.round()}x',
                    style: GoogleFonts.roboto(
                      fontSize: 9,
                      color: const Color(0xFFA89B94),
                    ),
                  ),
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: top.asMap().entries.map((e) {
              return BarChartGroupData(
                x: e.key,
                barRods: [
                  BarChartRodData(
                    toY: e.value.value.toDouble(),
                    width: 22,
                    borderRadius: BorderRadius.circular(6),
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        barColors[e.key % barColors.length].withOpacity(0.6),
                        barColors[e.key % barColors.length],
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  // ── Chart card wrapper ────────────────────────────────────────────────────

  Widget _chartCard({
    required String title,
    required String subtitle,
    required Widget child,
    String? svgAsset,
  }) {
    final resolvedSvg = svgAsset ??
        (title.toLowerCase().contains('pain')
            ? 'assets/images/periods/hotwaterbag.svg'
            : title.toLowerCase().contains('flow')
                ? 'assets/images/periods/discharge.svg'
                : title.toLowerCase().contains('symptom')
                    ? 'assets/images/periods/acne.svg'
                    : 'assets/images/periods/moodswings.svg');

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: BloomColors.primary.withValues(alpha: 0.16),
            ),
            boxShadow: [
              BoxShadow(
                color: BloomColors.primary.withValues(alpha: 0.06),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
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
                          title,
                          style: GoogleFonts.roboto(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: BloomColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: GoogleFonts.roboto(
                            fontSize: 11.5,
                            color: BloomColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF0F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SvgPicture.asset(resolvedSvg, fit: BoxFit.contain),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              child,
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyChart(
    String msg, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFD6E4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF0F5),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bar_chart_rounded,
              color: Color(0xFFF9388F),
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            msg,
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 13,
              color: const Color(0xFF6B5E59),
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (onAction != null && actionLabel != null) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF9388F),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
              ),
              child: Text(
                actionLabel,
                style: GoogleFonts.roboto(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Regularity Timeline ───────────────────────────────────────────────────

  Widget _buildRegularityTimeline() {
    final cycles = _sortedCycles;
    if (cycles.length < 2) {
      return _emptyChart('Need at least 2 cycles to show regularity timeline.');
    }

    return _chartCard(
      title: 'Cycle Regularity Timeline',
      subtitle: 'Green = Regular  |  Red = Irregular (>2 day deviation)',
      child: Column(
        children: cycles.asMap().entries.skip(1).map((e) {
          final idx = e.key;
          final cycle = e.value;
          final irreg = _isIrregular(idx, cycles);
          final start = DateTime.parse(cycle.startDate);
          final prev = DateTime.parse(cycles[idx - 1].startDate);
          final len = start.difference(prev).inDays;
          final deviation = len - _avgCycleLen;
          final color = irreg
              ? const Color(0xFFFF6B6B)
              : const Color(0xFF1DD1A1);

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  DateFormat('MMM d').format(start),
                  style: GoogleFonts.roboto(
                    fontSize: 12,
                    color: const Color(0xFF6B5E59),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LinearProgressIndicator(
                    value: (len / max(_avgCycleLen * 1.5, 1)).clamp(0.0, 1.0),
                    backgroundColor: color.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${len}d  ${deviation == 0
                      ? ''
                      : deviation > 0
                      ? '+$deviation'
                      : '$deviation'}',
                  style: GoogleFonts.roboto(
                    fontSize: 11,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    context.watch<CycleState>();
    context.watch<BloomState>();
    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      body: Stack(
        children: [
          // Background gradient
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFFECF3),
                    Color(0xFFFFF8F0),
                    Color(0xFFF5F0FF),
                  ],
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
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 12),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF2D1B14),
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 4),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Period Analytics',
                            style: GoogleFonts.roboto(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2D1B14),
                            ),
                          ),
                          Text(
                            'Insights from your cycle data',
                            style: GoogleFonts.roboto(
                              fontSize: 12,
                              color: const Color(0xFFA89B94),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Summary cards
                _buildSummaryCards(),
                const SizedBox(height: 16),

                // Tab bar (no bottom divider line)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: BloomColors.primary.withValues(alpha: 0.14),
                    ),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    dividerColor: Colors.transparent,
                    tabAlignment: TabAlignment.start,
                    indicator: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [BloomColors.primary, BloomColors.gradientBottom],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: Colors.white,
                    unselectedLabelColor: const Color(0xFF6B5E59),
                    tabs: [
                      _buildTab('Cycles', Icons.loop_rounded),
                      _buildTab('Pain', Icons.healing_rounded),
                      _buildTab('Flow', Icons.water_drop_rounded),
                      _buildTab('Symptoms', Icons.spa_rounded),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Tab views
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // Tab 1: Cycles
                      SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 32),
                        child: Column(
                          children: [
                            _buildHeroDialCard(),
                            const SizedBox(height: 24),
                            _buildHeaderStats(),
                            const SizedBox(height: 16),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: _buildHealthReportBtn(),
                            ),
                            const SizedBox(height: 32),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: _buildCycleTrendsHeader(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildCycleHistoryCard(),
                            const SizedBox(height: 24),
                            _buildCycleGraphCard(),
                            const SizedBox(height: 32),
                            _buildCycleLengthChart(),
                            _buildRegularityTimeline(),
                          ],
                        ),
                      ),
                      // Tab 2: Pain
                      SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 32),
                        child: _buildPainChart(),
                      ),
                      // Tab 3: Flow
                      SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 32),
                        child: _buildFlowChart(),
                      ),
                      // Tab 4: Symptoms
                      SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 32),
                        child: _buildSymptomChart(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Reference Image Arc Dial & Segmented Gauges ────────────────────────────

  Widget _buildHeroDialCard() {
    final state = context.watch<BloomState>();
    final ci = state.cycInfo();
    final cycles = _sortedCycles;
    final hasData = cycles.isNotEmpty;
    final avgCycle = _avgCycleLen;
    final avgPeriod = _avgPeriodLen;

    final stabilityResult = widget.intelligenceService?.stabilityEngine
        .compute();
    final irregCount = cycles
        .asMap()
        .entries
        .where((e) => _isIrregular(e.key, cycles))
        .length;
    final consistency =
        stabilityResult?.score ??
        (cycles.length > 1
            ? ((cycles.length - 1 - irregCount) / (cycles.length - 1) * 100)
                  .round()
            : (hasData ? 100 : 0));

    final double progress = hasData
        ? (ci.day / avgCycle.clamp(1, 100)).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: const Color(0xFFF0EAE6)),
      ),
      child: Column(
        children: [
          // Header Row with title and shortcut
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFF0F5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.track_changes_rounded,
                      color: Color(0xFFF9388F),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Cycle Rhythm Dial',
                    style: GoogleFonts.roboto(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: Color(0xFFF9388F),
                  size: 24,
                ),
                tooltip: 'Log Period',
                onPressed: () => showLogPeriodDialog(context, state, () {
                  setState(() {});
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Arc Dial
          BloomArcGauge(
            progress: progress,
            heroValue: hasData ? 'Day ${ci.day}' : '—',
            subtitle: hasData ? '${ci.phase} Phase' : 'No Period Logged',
            statusLabel: hasData ? '${ci.phase}' : 'No Data',
            statusIcon: hasData
                ? (ci.phase == 'Menstrual'
                      ? Icons.water_drop_rounded
                      : ci.phase == 'Ovulation'
                      ? Icons.wb_sunny_rounded
                      : Icons.spa_rounded)
                : Icons.info_outline,
            statusColor: hasData
                ? const Color(0xFFF9388F)
                : const Color(0xFF8A93A0),
            thumbLabel: hasData ? 'Day ${ci.day}' : null,
            minLabel: 'Day 1',
            maxLabel: 'Day $avgCycle',
            activeGradient: const [Color(0xFFFC5C82), Color(0xFFFFA751)],
            size: 260,
          ),

          const SizedBox(height: 14),

          // Dual Dark Metric Pills from reference design
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BloomMetricPill(
                icon: Icons.calendar_month_rounded,
                label: hasData ? '${avgCycle}d Avg Cycle' : '— d Cycle',
              ),
              const SizedBox(width: 12),
              BloomMetricPill(
                icon: Icons.water_drop_rounded,
                label: hasData ? '${avgPeriod}d Avg Period' : '— d Period',
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Segmented Tick Bar from reference design
          BloomSegmentedTickBar(
            progress: hasData ? consistency / 100.0 : 0.0,
            icon: Icons.graphic_eq_rounded,
            activeColor: const Color(0xFFFC5C82),
            trailingText: hasData ? '$consistency% Stability' : '0% Stability',
          ),

          const SizedBox(height: 20),

          // Mode Selector circular buttons from reference design
          BloomModeSelector(
            items: const [
              BloomModeItem(label: 'Cycles', icon: Icons.loop),
              BloomModeItem(
                label: 'Pain',
                icon: Icons.sentiment_very_dissatisfied,
              ),
              BloomModeItem(label: 'Flow', icon: Icons.water_drop),
              BloomModeItem(
                label: 'Symptoms',
                icon: Icons.medical_services_outlined,
              ),
            ],
            selectedIndex: _tabController.index,
            activeColor: const Color(0xFFF9388F),
            onSelected: (index) {
              setState(() {
                _tabController.animateTo(index);
              });
            },
          ),
        ],
      ),
    );
  }

  // ── New Designs ────────────────────────────────────────────────────────────

  Widget _buildHeaderStats() {
    final cycles = _sortedCycles;
    final hasData = cycles.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFF2F7), Colors.white],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: BloomColors.primary.withValues(alpha: 0.16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Average cycle length',
                          style: GoogleFonts.roboto(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6B5E59),
                          ),
                        ),
                      ),
                      SvgPicture.asset(
                        'assets/images/periods/moodswings.svg',
                        width: 24,
                        height: 24,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hasData ? '$_avgCycleLen days' : '—',
                    style: GoogleFonts.roboto(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                    ),
                  ),
                  if (!hasData)
                    Text(
                      'No cycles logged yet',
                      style: GoogleFonts.roboto(
                        fontSize: 10,
                        color: BloomColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFF4EE), Colors.white],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: BloomColors.gradientBottom.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Average period duration',
                          style: GoogleFonts.roboto(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6B5E59),
                          ),
                        ),
                      ),
                      SvgPicture.asset(
                        'assets/images/periods/hotwaterbag.svg',
                        width: 24,
                        height: 24,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hasData ? '$_avgPeriodLen days' : '—',
                    style: GoogleFonts.roboto(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                    ),
                  ),
                  if (!hasData)
                    Text(
                      'No periods logged yet',
                      style: GoogleFonts.roboto(
                        fontSize: 10,
                        color: BloomColors.textMuted,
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

  Widget _buildHealthReportBtn() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFEEF5), Color(0xFFFFF5F0)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: BloomColors.primary.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              'assets/images/woman_flat.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Health report for doctor',
                  style: GoogleFonts.roboto(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Cycle & symptom summary ready to share',
                  style: GoogleFonts.roboto(
                    fontSize: 11.5,
                    color: const Color(0xFF7B6B68),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: BloomColors.primary),
        ],
      ),
    );
  }

  Widget _buildCycleTrendsHeader() {
    return Text(
      'CYCLE TRENDS',
      style: GoogleFonts.roboto(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF908A87),
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildCycleHistoryCard() {
    final cycles = _sortedCycles.reversed.take(3).toList();
    if (cycles.isEmpty) {
      return _emptyChart(
        'No cycle history recorded yet.\nLog your period on the calendar to view your cycle history here.',
        actionLabel: 'Log Period',
        onAction: () =>
            showLogPeriodDialog(context, context.read<BloomState>(), () {
              setState(() {});
            }),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Cycle History',
                style: GoogleFonts.roboto(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PeriodHistoryScreen()),
                  );
                },
                child: Text(
                  'All',
                  style: GoogleFonts.roboto(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: BloomColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildCycleLegend(),
          const SizedBox(height: 24),
          ...cycles.asMap().entries.map((e) {
            final cycle = e.value;
            final isCurrent = e.key == 0;
            return _buildCycleRow(cycle, isCurrent);
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildCycleLegend() {
    return Row(
      children: [
        _legendItem(BloomColors.primary, 'Period'),
        const SizedBox(width: 12),
        _legendItem(const Color(0xFFF6B8A8), 'Fertility window'),
        const SizedBox(width: 12),
        _legendItem(const Color(0xFFE68A2E), 'Ovulation'),
      ],
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.roboto(
            fontSize: 12,
            color: const Color(0xFF6B5E59),
          ),
        ),
      ],
    );
  }

  Widget _buildCycleRow(Cycle cycle, bool isCurrent) {
    final start = DateTime.parse(cycle.startDate);

    // Estimate end date for display
    int length = _avgCycleLen;
    DateTime end = start.add(Duration(days: length - 1));

    // Find next cycle to get actual length if not current
    final cycles = _sortedCycles;
    final idx = cycles.indexOf(cycle);
    if (idx < cycles.length - 1) {
      final nextCycleStart = DateTime.parse(cycles[idx + 1].startDate);
      length = nextCycleStart.difference(start).inDays;
      end = nextCycleStart.subtract(const Duration(days: 1));
    }

    String dateText = '';
    if (isCurrent) {
      dateText = 'Started ${DateFormat('d MMM').format(start)}';
    } else {
      dateText =
          '${DateFormat('d MMM').format(start)} - ${DateFormat('d MMM').format(end)}';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$length days ${isCurrent ? "(Current cycle)" : ""}',
                style: GoogleFonts.roboto(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFF908A87)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            dateText,
            style: GoogleFonts.roboto(
              fontSize: 14,
              color: const Color(0xFF908A87),
            ),
          ),
          const SizedBox(height: 12),
          _buildDotsVisualization(length, cycle.periodLength ?? _avgPeriodLen),
        ],
      ),
    );
  }

  Widget _buildDotsVisualization(int cycleLength, int periodLength) {
    int ovulationDay = cycleLength - 14;
    if (ovulationDay < 1) ovulationDay = cycleLength ~/ 2;

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: List.generate(math.min(cycleLength, 35), (index) {
        final day = index + 1;
        Color color = const Color(0xFFE0E0E0); // default grey

        if (day <= periodLength) {
          color = BloomColors.primary; // Period
        } else if (day == ovulationDay) {
          color = const Color(0xFFE68A2E); // Ovulation
        } else if (day >= ovulationDay - 5 && day < ovulationDay) {
          color = const Color(0xFFF6B8A8); // Fertility window
        }

        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        );
      }),
    );
  }

  Widget _buildCycleGraphCard() {
    final cycles = _sortedCycles; // already chronological (ascending)
    final List<FlSpot> spots = [];

    for (int i = 0; i < cycles.length - 1; i++) {
      final start = DateTime.parse(cycles[i].startDate);
      final nextStart = DateTime.parse(cycles[i + 1].startDate);
      final diff = nextStart.difference(start).inDays.toDouble();
      spots.add(FlSpot(i.toDouble(), diff));
    }

    if (spots.length < 2) {
      return _emptyChart(
        'Not enough cycle data.\nLog at least 2 consecutive cycles to see your cycle graph.',
        actionLabel: 'Log Period',
        onAction: () =>
            showLogPeriodDialog(context, context.read<BloomState>(), () {
              setState(() {});
            }),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cycle graph',
            style: GoogleFonts.roboto(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  getDrawingHorizontalLine: (value) =>
                      FlLine(color: Colors.grey.shade200, strokeWidth: 1),
                  getDrawingVerticalLine: (value) => FlLine(
                    color: Colors.grey.shade200,
                    strokeWidth: 1,
                    dashArray: [5, 5],
                  ),
                ),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                minY: 15,
                maxY: 45,
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: 35,
                      color: Colors.transparent,
                      label: HorizontalLineLabel(
                        show: true,
                        alignment: Alignment.topRight,
                        style: GoogleFonts.roboto(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF6B5E59),
                        ),
                        labelResolver: (_) => 'ABNORMAL',
                      ),
                    ),
                    HorizontalLine(
                      y: 21,
                      color: Colors.transparent,
                      label: HorizontalLineLabel(
                        show: true,
                        alignment: Alignment.bottomLeft,
                        style: GoogleFonts.roboto(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF6B5E59),
                        ),
                        labelResolver: (_) => 'ABNORMAL',
                      ),
                    ),
                  ],
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.35,
                    color: BloomColors.primary,
                    barWidth: 2.8,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        if (spot.y > 35 || spot.y < 21) {
                          return FlDotCirclePainter(
                            radius: 6,
                            color: const Color(0xFFE68A5C),
                            strokeWidth: 2,
                            strokeColor: Colors.white,
                          );
                        }
                        return FlDotCirclePainter(
                          radius: 4.5,
                          color: BloomColors.primary,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: BloomColors.primary.withValues(alpha: 0.08),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'The chart will help you track the dynamics of your cycles. Upgrade to Premium to notice deviations as early as possible and have the ability to share the data with your doctor',
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 13,
              color: const Color(0xFF6B5E59),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const SubscriptionPlansScreen(isUpgrade: true),
                  ),
                );
              },
              icon: const Icon(
                Icons.diamond_outlined,
                color: Colors.white,
                size: 18,
              ),
              label: Text(
                'Unlock PRO',
                style: GoogleFonts.roboto(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF4D94),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

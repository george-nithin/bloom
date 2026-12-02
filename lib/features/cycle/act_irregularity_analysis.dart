import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../../models/cycle.dart';
import 'package:provider/provider.dart';

class IrregularityAnalysisScreen extends StatefulWidget {
  const IrregularityAnalysisScreen({Key? key})
      : super(key: key);

  @override
  State<IrregularityAnalysisScreen> createState() => _IrregularityAnalysisScreenState();

  }

class _IrregularityAnalysisScreenState extends State<IrregularityAnalysisScreen> {
  BloomState get state => context.read<BloomState>();

  // ── Pure computation (unchanged) ──────────────────────────────────────────

  List<Cycle> get _sortedCycles {
    final c = List<Cycle>.from(context.read<BloomState>().cycles);
    c.sort((a, b) => a.startDate.compareTo(b.startDate));
    return c;
  }

  int get _avgCycleLen => context.read<BloomState>().cyLen > 0 ? context.read<BloomState>().cyLen : 28;
  int get _avgPeriodLen => context.read<BloomState>().pLen > 0 ? context.read<BloomState>().pLen : 5;

  List<int> get _computedCycleLengths {
    final cycles = _sortedCycles;
    final List<int> lengths = [];
    for (int i = 1; i < cycles.length; i++) {
      final prev = DateTime.parse(cycles[i - 1].startDate);
      final curr = DateTime.parse(cycles[i].startDate);
      lengths.add(curr.difference(prev).inDays);
    }
    return lengths;
  }

  List<int> get _computedPeriodLengths {
    return _sortedCycles
        .where((c) => c.endDate != null)
        .map((c) {
          final s = DateTime.parse(c.startDate);
          final e = DateTime.parse(c.endDate!);
          return e.difference(s).inDays + 1;
        })
        .toList();
  }

  int get _longestCycle =>
      _computedCycleLengths.isEmpty ? 0 : _computedCycleLengths.reduce(max);
  int get _shortestCycle =>
      _computedCycleLengths.isEmpty ? 0 : _computedCycleLengths.reduce(min);

  List<_CycleDeviation> get _deviations {
    final cycles = _sortedCycles;
    final List<_CycleDeviation> result = [];
    for (int i = 1; i < cycles.length; i++) {
      final prevStart = DateTime.parse(cycles[i - 1].startDate);
      final predicted = prevStart.add(Duration(days: _avgCycleLen));
      final actual = DateTime.parse(cycles[i].startDate);
      final diff = actual.difference(predicted).inDays;
      result.add(_CycleDeviation(
        cycleNumber: i + 1,
        predictedDate: predicted,
        actualDate: actual,
        deviation: diff,
        cycle: cycles[i],
      ));
    }
    return result;
  }

  /// A period is considered IRREGULAR if actual start is more than 2 days
  /// earlier or later than the predicted start date.
  int get _missedPeriods => _deviations.where((d) => d.deviation > 7).length;

  double get _consistencyPercent {
    final lengths = _computedCycleLengths;
    if (lengths.isEmpty) return 1.0;
    // Consistent if within 2 days of average (matches 2-day irregularity window)
    final onTime = lengths.where((l) => (l - _avgCycleLen).abs() <= 2).length;
    return onTime / lengths.length;
  }

  String get _consistencyLabel {
    final p = _consistencyPercent;
    if (p >= 0.8) return 'Regular';
    if (p >= 0.5) return 'Slightly Irregular';
    return 'Irregular';
  }

  Color get _consistencyColor {
    final p = _consistencyPercent;
    if (p >= 0.8) return const Color(0xFF6BAA5C);
    if (p >= 0.5) return const Color(0xFFE8A035);
    return const Color(0xFFE85D75);
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      body: context.read<BloomState>().cycles.isEmpty
          ? _buildEmpty(context)
          : CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildAppBar(context),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: 4),
                      _buildHeroNumbers(),
                      const SizedBox(height: 28),
                      _buildConsistencyBar(),
                      const SizedBox(height: 28),
                      _buildCycleBarChart(),
                      const SizedBox(height: 28),
                      _buildDeviationLineChart(),
                      const SizedBox(height: 28),
                      _buildPredictedVsActualTable(),
                      const SizedBox(height: 28),
                      _buildSummaryCards(),
                      const SizedBox(height: 32),
                      _buildInsightsSection(),
                    ]),
                  ),
                ),
              ],
            ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      elevation: 0,
      backgroundColor: const Color(0xFFF7F7FA),
      surfaceTintColor: Colors.transparent,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)],
          ),
          child: const Icon(Icons.arrow_back_ios_new, size: 16, color: Color(0xFF2D1B14)),
        ),
      ),
      title: Text(
        'Cycle Analysis',
        style: GoogleFonts.roboto(fontSize: 17, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14)),
      ),
      centerTitle: true,
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────

  Widget _buildEmpty(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FA),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)],
            ),
            child: const Icon(Icons.arrow_back_ios_new, size: 16, color: Color(0xFF2D1B14)),
          ),
        ),
        title: Text('Cycle Analysis',
            style: GoogleFonts.roboto(fontSize: 17, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20)]),
              child: const Icon(Icons.bar_chart_rounded, size: 56, color: Color(0xFFD6C9FF)),
            ),
            const SizedBox(height: 24),
            Text('No cycle data yet',
                style: GoogleFonts.roboto(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
            const SizedBox(height: 8),
            Text('Start logging your periods to see\nyour cycle analysis here.',
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(fontSize: 14, color: const Color(0xFFA89B94), height: 1.5)),
          ],
        ),
      ),
    );
  }

  // ── Hero Numbers ──────────────────────────────────────────────────────────

  Widget _buildHeroNumbers() {
    final lengths = _computedCycleLengths;
    final periodLens = _computedPeriodLengths;
    final avgActual = lengths.isEmpty
        ? _avgCycleLen
        : (lengths.reduce((a, b) => a + b) / lengths.length).round();
    final avgPeriod = periodLens.isEmpty
        ? _avgPeriodLen
        : (periodLens.reduce((a, b) => a + b) / periodLens.length).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Big stat: total cycles
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '${_sortedCycles.length}',
                style: GoogleFonts.roboto(fontSize: 64, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14), height: 1),
              ),
              TextSpan(
                text: ' cycles tracked',
                style: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.w500, color: const Color(0xFFA89B94)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _consistencyLabel,
          style: GoogleFonts.roboto(fontSize: 15, fontWeight: FontWeight.w600, color: _consistencyColor),
        ),
        const SizedBox(height: 20),
        // Quick stats row
        Row(
          children: [
            _bigStatPill('Avg cycle', '$avgActual d', const Color(0xFFB07FD4)),
            const SizedBox(width: 10),
            _bigStatPill('Avg period', '$avgPeriod d', const Color(0xFFFC5C82)),
            const SizedBox(width: 10),
            _bigStatPill('Longest', '${_longestCycle > 0 ? _longestCycle : "--"} d', const Color(0xFFE8A035)),
            const SizedBox(width: 10),
            _bigStatPill('Shortest', '${_shortestCycle > 0 ? _shortestCycle : "--"} d', const Color(0xFF6BAA5C)),
          ],
        ),
      ],
    );
  }

  Widget _bigStatPill(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Column(
          children: [
            Text(value, style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 3),
            Text(label, style: GoogleFonts.roboto(fontSize: 9, color: const Color(0xFFA89B94), fontWeight: FontWeight.w500),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  // ── Consistency Bar ───────────────────────────────────────────────────────

  Widget _buildConsistencyBar() {
    final percent = _consistencyPercent;
    final color = _consistencyColor;
    final missed = _missedPeriods;
    final irregular = _deviations.where((d) => d.deviation.abs() > 5).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Consistency Score',
                style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
            Text('${(percent * 100).round()}%',
                style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 10),
        // Track
        Container(
          height: 10,
          decoration: BoxDecoration(
            color: const Color(0xFFEEEEEE),
            borderRadius: BorderRadius.circular(10),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: percent.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Three inline summary stats
        Row(
          children: [
            _inlineStat('${(percent * 100).round()}%', 'on time', const Color(0xFF6BAA5C)),
            _divider(),
            _inlineStat('$missed', 'possibly missed', const Color(0xFFE85D75)),
            _divider(),
            _inlineStat('$irregular', 'irregular', const Color(0xFFE8A035)),
          ],
        ),
      ],
    );
  }

  Widget _inlineStat(String val, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(val, style: GoogleFonts.roboto(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 2),
          Text(label, style: GoogleFonts.roboto(fontSize: 10, color: const Color(0xFFA89B94)), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 32, color: const Color(0xFFEEEEEE));

  // ── Cycle Bar Chart (fl_chart) ────────────────────────────────────────────

  Widget _buildCycleBarChart() {
    final lengths = _computedCycleLengths;
    if (lengths.isEmpty) return const SizedBox.shrink();
    final maxLen = lengths.reduce(max).toDouble();
    final avgDouble = _avgCycleLen.toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Cycle Length History',
            style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
        const SizedBox(height: 4),
        Text('Days between each period start',
            style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFFA89B94))),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 14, offset: const Offset(0, 4))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _legendDot(const Color(0xFFB07FD4)),
                  const SizedBox(width: 5),
                  Text('On time (±3 days)',
                      style: GoogleFonts.roboto(fontSize: 11, color: const Color(0xFF8A7B76))),
                  const SizedBox(width: 16),
                  _legendDot(const Color(0xFFE8A035)),
                  const SizedBox(width: 5),
                  Text('Irregular',
                      style: GoogleFonts.roboto(fontSize: 11, color: const Color(0xFF8A7B76))),
                  const SizedBox(width: 16),
                  Container(width: 20, height: 1.5,
                      color: const Color(0xFFB07FD4).withValues(alpha: 0.5)),
                  const SizedBox(width: 5),
                  Text('avg', style: GoogleFonts.roboto(fontSize: 11, color: const Color(0xFFB07FD4))),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 180,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: (maxLen * 1.25).ceilToDouble(),
                    extraLinesData: ExtraLinesData(
                      horizontalLines: [
                        HorizontalLine(
                          y: avgDouble,
                          color: const Color(0xFFB07FD4).withValues(alpha: 0.5),
                          strokeWidth: 1.5,
                          dashArray: [6, 4],
                          label: HorizontalLineLabel(
                            show: true,
                            alignment: Alignment.topRight,
                            style: GoogleFonts.roboto(fontSize: 9, color: const Color(0xFFB07FD4)),
                            labelResolver: (_) => 'avg ${_avgCycleLen}d',
                          ),
                        ),
                      ],
                    ),
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipItem: (group, _, rod, __) {
                          final len = lengths[group.x];
                          return BarTooltipItem(
                            '${len}d',
                            GoogleFonts.roboto(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (v, meta) {
                            final idx = v.round();
                            if (idx < 0 || idx >= lengths.length) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text('C${idx + 2}',
                                  style: GoogleFonts.roboto(fontSize: 9, color: const Color(0xFFA89B94))),
                            );
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          getTitlesWidget: (v, _) => Text(
                            '${v.round()}',
                            style: GoogleFonts.roboto(fontSize: 9, color: const Color(0xFFA89B94)),
                          ),
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (_) => FlLine(
                          color: Colors.black.withValues(alpha: 0.05), strokeWidth: 1),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: lengths.asMap().entries.map((e) {
                      final isNormal = (e.value - _avgCycleLen).abs() <= 3;
                      final barColor = isNormal ? const Color(0xFFB07FD4) : const Color(0xFFE8A035);
                      return BarChartGroupData(
                        x: e.key,
                        barRods: [
                          BarChartRodData(
                            toY: e.value.toDouble(),
                            width: 18,
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6), bottom: Radius.circular(2)),
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [barColor.withValues(alpha: 0.6), barColor],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _legendDot(Color color) => Container(
      width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle));

  // ── Deviation Line Chart (fl_chart) ───────────────────────────────────────

  Widget _buildDeviationLineChart() {
    final devs = _deviations;
    if (devs.isEmpty) return const SizedBox.shrink();

    final spots = devs.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.deviation.toDouble());
    }).toList();

    final minY = spots.map((s) => s.y).reduce(min);
    final maxY = spots.map((s) => s.y).reduce(max);
    final padding = 5.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Deviation from Predicted',
            style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
        const SizedBox(height: 4),
        Text('Days early (−) or late (+) vs prediction',
            style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFFA89B94))),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 20, 16, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 14, offset: const Offset(0, 4))],
          ),
          child: SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: (devs.length - 1).toDouble(),
                minY: minY - padding,
                maxY: maxY + padding,
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (spots) => spots.map((s) {
                      final d = devs[s.x.round()].deviation;
                      final label = d == 0
                          ? 'On time'
                          : d < 0
                              ? '${d.abs()}d early'
                              : '${d}d late';
                      return LineTooltipItem(
                        label,
                        GoogleFonts.roboto(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                      );
                    }).toList(),
                  ),
                ),
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: 0,
                      color: const Color(0xFF6BAA5C).withValues(alpha: 0.5),
                      strokeWidth: 1.5,
                      dashArray: [6, 4],
                      label: HorizontalLineLabel(
                        show: true,
                        alignment: Alignment.topRight,
                        style: GoogleFonts.roboto(fontSize: 9, color: const Color(0xFF6BAA5C)),
                        labelResolver: (_) => 'on time',
                      ),
                    ),
                  ],
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                      color: Colors.black.withValues(alpha: 0.05), strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, meta) {
                        final idx = v.round();
                        if (idx < 0 || idx >= devs.length) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('C${devs[idx].cycleNumber}',
                              style: GoogleFonts.roboto(fontSize: 9, color: const Color(0xFFA89B94))),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (v, _) => Text(
                        '${v.round()}d',
                        style: GoogleFonts.roboto(fontSize: 9, color: const Color(0xFFA89B94)),
                      ),
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.3,
                    color: const Color(0xFFFC5C82),
                    barWidth: 2.5,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, _, __, ___) {
                        final d = devs[spot.x.round()].deviation;
                        final Color c = d.abs() <= 2
                            ? const Color(0xFF6BAA5C)
                            : d.abs() <= 5
                                ? const Color(0xFFE8A035)
                                : const Color(0xFFE85D75);
                        return FlDotCirclePainter(radius: 4, color: c, strokeWidth: 0);
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFFFC5C82).withValues(alpha: 0.15),
                          const Color(0xFFFC5C82).withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Predicted vs Actual ───────────────────────────────────────────────────

  Widget _buildPredictedVsActualTable() {
    final devs = _deviations;
    if (devs.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Predicted vs Actual',
            style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
        const SizedBox(height: 4),
        Text('How accurately your cycle was predicted',
            style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFFA89B94))),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 14, offset: const Offset(0, 4))],
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: const BoxDecoration(
                  color: Color(0xFFF7F7FA),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text('Cycle', style: GoogleFonts.roboto(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFFA89B94)))),
                    Expanded(child: Text('Predicted', style: GoogleFonts.roboto(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFFA89B94)))),
                    Expanded(child: Text('Actual', style: GoogleFonts.roboto(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFFA89B94)))),
                    SizedBox(width: 64, child: Text('Diff', textAlign: TextAlign.center, style: GoogleFonts.roboto(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFFA89B94)))),
                  ],
                ),
              ),
              ...devs.asMap().entries.map((e) {
                final isLast = e.key == devs.length - 1;
                return _deviationRow(e.value, isLast: isLast);
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _deviationRow(_CycleDeviation d, {bool isLast = false}) {
    final abs = d.deviation.abs();
    final Color diffColor;
    final String diffLabel;
    if (abs <= 2) {
      diffColor = const Color(0xFF6BAA5C);
      diffLabel = 'On time';
    } else if (abs <= 5) {
      diffColor = const Color(0xFFE8A035);
      diffLabel = d.deviation < 0 ? '${abs}d early' : '${abs}d late';
    } else {
      diffColor = const Color(0xFFE85D75);
      diffLabel = d.deviation < 0 ? '${abs}d early' : '${abs}d late';
    }

    return Column(
      children: [
        const Divider(height: 1, color: Color(0xFFF0F0F0), indent: 18, endIndent: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text('Cycle ${d.cycleNumber}',
                    style: GoogleFonts.roboto(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF2D1B14))),
              ),
              Expanded(
                child: Text(DateFormat('MMM d').format(d.predictedDate),
                    style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFF6B5E59))),
              ),
              Expanded(
                child: Text(DateFormat('MMM d').format(d.actualDate),
                    style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFF6B5E59))),
              ),
              SizedBox(
                width: 64,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: diffColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(diffLabel,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.roboto(fontSize: 10, fontWeight: FontWeight.bold, color: diffColor)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Summary Cards ─────────────────────────────────────────────────────────

  Widget _buildSummaryCards() {
    final missed = _missedPeriods;
    final irregular = _deviations.where((d) => d.deviation.abs() > 5).length;
    final total = _sortedCycles.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Irregularity Summary',
            style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
        const SizedBox(height: 14),
        Row(
          children: [
            _summaryCard('$missed', 'Possibly\nmissed', const Color(0xFFE85D75), Icons.warning_amber_rounded),
            const SizedBox(width: 10),
            _summaryCard('$irregular', 'Significantly\nirregular', const Color(0xFFE8A035), Icons.swap_horiz),
            const SizedBox(width: 10),
            _summaryCard('$total', 'Total\ncycles', const Color(0xFF6BAA5C), Icons.check_circle_outline),
          ],
        ),
        const SizedBox(height: 16),
        // Disclaimer
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8F0),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFFDFB0)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('⚕️', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'For medical advice about irregular cycles, always consult a healthcare provider.',
                  style: GoogleFonts.roboto(fontSize: 11, color: const Color(0xFF8A7B76), height: 1.45),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(String value, String label, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 10),
            Text(value, style: GoogleFonts.roboto(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(label,
                style: GoogleFonts.roboto(fontSize: 10, color: const Color(0xFFA89B94), height: 1.3),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
  // ── Insights & Awareness ──────────────────────────────────────────────────

  Widget _buildInsightsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFE8D5FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.lightbulb_outline_rounded, color: Color(0xFFB07FD4), size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Insights & Awareness',
                    style: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
                Text('What your cycle is telling you',
                    style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFFA89B94))),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Personalized tip banner
        _buildPersonalisedBanner(),
        const SizedBox(height: 20),

        // What is an irregular cycle?
        _insightExpandable(
          emoji: '🔬',
          title: 'What is an irregular cycle?',
          body:
              'A typical cycle lasts 21–35 days. Irregular cycles are those that vary more than 7–9 days in length from cycle to cycle, or that fall outside the 21–35 day window.\n\nOccasional variation is completely normal — stress, illness, or travel can shift a cycle by a few days. Persistent irregularity lasting more than 3 months is worth tracking closely.',
          color: const Color(0xFFB07FD4),
        ),
        const SizedBox(height: 10),

        // Common causes
        Text('Common Causes', style: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
        const SizedBox(height: 10),
        _causesGrid(),
        const SizedBox(height: 20),

        // Myth vs Fact
        Text('Myth vs Fact', style: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
        const SizedBox(height: 10),
        _mythFactCard(
          myth: 'Irregular periods always mean something is seriously wrong.',
          fact: 'Many cases of cycle variation are caused by lifestyle factors like stress, diet, or exercise — all manageable.',
        ),
        const SizedBox(height: 8),
        _mythFactCard(
          myth: 'You can\'t get pregnant with irregular cycles.',
          fact: 'You can still ovulate and conceive with irregular cycles, though timing may be harder to predict.',
        ),
        const SizedBox(height: 8),
        _mythFactCard(
          myth: 'A 28-day cycle is the only normal cycle.',
          fact: 'Any cycle between 21–35 days is considered normal. The 28-day cycle is just an average.',
        ),
        const SizedBox(height: 20),

        // When to see a doctor
        _whenToSeeDoctor(),
        const SizedBox(height: 20),

        // Lifestyle tips
        Text('Lifestyle Tips', style: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
        const SizedBox(height: 10),
        _lifestyleTips(),
      ],
    );
  }

  // ── Personalised Banner ──────────────────────────────────────────────────

  Widget _buildPersonalisedBanner() {
    final p = _consistencyPercent;
    final String emoji;
    final String title;
    final String body;
    final Color color;

    if (p >= 0.8) {
      emoji = '🎉';
      title = 'Your cycle looks healthy!';
      body = 'Over ${(p * 100).round()}% of your cycles fall within 3 days of your average. Keep logging to maintain this accuracy.';
      color = const Color(0xFF6BAA5C);
    } else if (p >= 0.5) {
      emoji = '📊';
      title = 'Slight variability detected';
      body = 'About ${(p * 100).round()}% of your cycles are on time. This is common and often linked to lifestyle factors — stress, sleep, or diet.';
      color = const Color(0xFFE8A035);
    } else {
      emoji = '⚠️';
      title = 'Significant irregularity noticed';
      body = 'Only ${(p * 100).round()}% of your tracked cycles are on time. Read the insights below and consider speaking to a healthcare provider.';
      color = const Color(0xFFE85D75);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
                const SizedBox(height: 4),
                Text(body,
                    style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFF6B5E59), height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Insight Expandable Card ───────────────────────────────────────────────

  Widget _insightExpandable({
    required String emoji,
    required String title,
    required String body,
    required Color color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title,
                    style: GoogleFonts.roboto(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
              ),
              Container(width: 3, height: 36, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
            ],
          ),
          const SizedBox(height: 10),
          Text(body,
              style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFF6B5E59), height: 1.55)),
        ],
      ),
    );
  }

  // ── Causes Grid ──────────────────────────────────────────────────────────

  Widget _causesGrid() {
    final causes = [
      ('😰', 'Stress', 'High cortisol disrupts the hormones that trigger ovulation.', const Color(0xFFE85D75)),
      ('🏃', 'Exercise', 'Intense or sudden changes in activity can delay ovulation.', const Color(0xFFFC5C82)),
      ('🍔', 'Diet & weight', 'Low BMI or sudden weight changes affect oestrogen levels.', const Color(0xFFE8A035)),
      ('🌙', 'Sleep', 'Poor sleep disrupts melatonin, which regulates your cycle.', const Color(0xFF5BBFDE)),
      ('🦋', 'Thyroid', 'Both hypo and hyperthyroidism can cause irregular cycles.', const Color(0xFFB07FD4)),
      ('💊', 'PCOS', 'Polycystic ovary syndrome is one of the most common causes.', const Color(0xFF6BAA5C)),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: causes.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.55,
      ),
      itemBuilder: (_, i) {
        final c = causes[i];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(c.$1, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(c.$2,
                        style: GoogleFonts.roboto(fontSize: 12, fontWeight: FontWeight.bold, color: c.$4)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(c.$3,
                  style: GoogleFonts.roboto(fontSize: 10, color: const Color(0xFF8A7B76), height: 1.4),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        );
      },
    );
  }

  // ── Myth vs Fact ─────────────────────────────────────────────────────────

  Widget _mythFactCard({required String myth, required String fact}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          // Myth row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF0F0),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE85D75),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('MYTH',
                      style: GoogleFonts.roboto(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(myth,
                      style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFF6B5E59), height: 1.4,
                          decoration: TextDecoration.lineThrough, decorationColor: const Color(0xFFE85D75))),
                ),
              ],
            ),
          ),
          // Fact row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6BAA5C),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('FACT',
                      style: GoogleFonts.roboto(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(fact,
                      style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFF2D1B14), height: 1.4, fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── When to See a Doctor ─────────────────────────────────────────────────

  Widget _whenToSeeDoctor() {
    final checks = [
      'Your cycles are consistently shorter than 21 days or longer than 35 days',
      'You have missed 3 or more consecutive periods',
      'You experience very heavy bleeding (soaking a pad/tampon every hour)',
      'You have severe pelvic pain during or between periods',
      'Your cycles have changed significantly after previously being regular',
      'You have been trying to conceive for 12+ months without success',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFDFB0)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('🩺', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('When to See a Doctor',
                        style: GoogleFonts.roboto(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
                    Text('Consult if any of the following apply',
                        style: GoogleFonts.roboto(fontSize: 10, color: const Color(0xFFA89B94))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...checks.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.radio_button_checked, size: 14, color: Color(0xFFE8A035)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(item,
                      style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFF6B5E59), height: 1.4)),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  // ── Lifestyle Tips ───────────────────────────────────────────────────────

  Widget _lifestyleTips() {
    final tips = [
      ('😴', 'Prioritise sleep', 'Aim for 7–9 hours. Poor sleep is one of the biggest disruptors of the hormonal cycle.', const Color(0xFF5BBFDE)),
      ('🥗', 'Balanced nutrition', 'Iron, zinc, magnesium and Vitamin D all play a role in healthy hormone production.', const Color(0xFF6BAA5C)),
      ('🧘', 'Manage stress', 'Yoga, meditation, or simply walking outdoors can significantly lower cortisol levels.', const Color(0xFFB07FD4)),
      ('💧', 'Stay hydrated', 'Dehydration can worsen cramps and affect hormonal balance. Aim for 2–3L daily.', const Color(0xFF5BBFDE)),
      ('📅', 'Track consistently', 'The more data you log, the more accurate your predictions become. Log every cycle.', const Color(0xFFFC5C82)),
      ('🚫', 'Limit alcohol & caffeine', 'Excess caffeine or alcohol can interfere with oestrogen metabolism.', const Color(0xFFE8A035)),
    ];

    return Column(
      children: tips.map((tip) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tip.$4.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(child: Text(tip.$1, style: const TextStyle(fontSize: 18))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tip.$2,
                        style: GoogleFonts.roboto(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
                    const SizedBox(height: 2),
                    Text(tip.$3,
                        style: GoogleFonts.roboto(fontSize: 11, color: const Color(0xFF8A7B76), height: 1.4)),
                  ],
                ),
              ),
              Container(width: 3, height: 40,
                  decoration: BoxDecoration(color: tip.$4, borderRadius: BorderRadius.circular(4))),
            ],
          ),
        ),
      )).toList(),
    );
  }
}

// ── Data model (unchanged) ────────────────────────────────────────────────────

class _CycleDeviation {
  final int cycleNumber;
  final DateTime predictedDate;
  final DateTime actualDate;
  final int deviation;
  final Cycle cycle;

  const _CycleDeviation({
    required this.cycleNumber,
    required this.predictedDate,
    required this.actualDate,
    required this.deviation,
    required this.cycle});
}

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../models/daily_log.dart';
import '../../widgets/whoop_analytics_card.dart';
import 'package:provider/provider.dart';

class WeightAnalyticsScreen extends StatefulWidget {

  const WeightAnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<WeightAnalyticsScreen> createState() => _WeightAnalyticsScreenState();
}

class _WeightAnalyticsScreenState extends State<WeightAnalyticsScreen> {
  String _selectedRange = '3 Months'; // 7 Days, 30 Days, 3 Months, 6 Months, Year, All Time

  List<DailyLog> _getWeightLogs() {
    final logs = context.read<BloomState>().dailyLogs.values.where((log) => log.weight != null).toList();
    logs.sort((a, b) => a.date.compareTo(b.date));
    return logs;
  }

  List<DailyLog> _getFilteredLogs(List<DailyLog> allLogs) {
    if (allLogs.isEmpty) return [];
    
    final now = DateTime.now();
    DateTime cutoff;

    switch (_selectedRange) {
      case '7 Days':
        cutoff = now.subtract(const Duration(days: 7));
        break;
      case '30 Days':
        cutoff = now.subtract(const Duration(days: 30));
        break;
      case '3 Months':
        cutoff = now.subtract(const Duration(days: 90));
        break;
      case '6 Months':
        cutoff = now.subtract(const Duration(days: 180));
        break;
      case 'Year':
        cutoff = now.subtract(const Duration(days: 365));
        break;
      case 'All Time':
      default:
        return allLogs;
    }

    return allLogs.where((log) => DateTime.parse(log.date).isAfter(cutoff)).toList();
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final allLogs = _getWeightLogs();
    final filteredLogs = _getFilteredLogs(allLogs);
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BloomColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Body Metrics",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: BloomColors.textDark,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRangeSelector(),
            const SizedBox(height: 20),
            WhoopWaveCard(
              title: "Body Composition",
              score: (context.read<BloomState>().weight ?? 0) > 0 ? "${(context.read<BloomState>().weight ?? 0).toStringAsFixed(1)}kg" : "60kg",
              startTime: "Min",
              startLabel: "lower\nbound",
              endTime: "Max",
              endLabel: "upper\nbound",
              peakLabel: "optimal zone",
              peakValue: "BMI 21.5",
              buttonText: "log weight entry",
              theme: WhoopCardTheme.cyanSleep,
              showStackedHeaders: false,
              onButtonPressed: () {
                // Show modal or action
              },
            ),
            const SizedBox(height: 28),
            if (filteredLogs.isEmpty)
              _buildEmptyState()
            else ...[
              _buildChart(filteredLogs),
              const SizedBox(height: 32),
              _buildStatistics(allLogs),
              const SizedBox(height: 24),
              _buildBMISection(),
              const SizedBox(height: 24),
              _buildInsights(allLogs),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.monitor_weight_outlined, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            "No weight data for this period.",
            style: TextStyle(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRangeSelector() {
    final ranges = ['7 Days', '30 Days', '3 Months', '6 Months', 'Year', 'All Time'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: ranges.map((range) {
          final isSelected = _selectedRange == range;
          return GestureDetector(
            onTap: () => setState(() => _selectedRange = range),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? BloomColors.primary : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                range,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey.shade700,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChart(List<DailyLog> logs) {
    if (logs.length < 2) {
      return Container(
        height: 250,
        alignment: Alignment.center,
        child: Text(
          "Log weight at least twice to see the trend.",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    List<FlSpot> spots = [];
    double minX = double.infinity;
    double maxX = double.negativeInfinity;
    double minY = double.infinity;
    double maxY = double.negativeInfinity;

    for (var log in logs) {
      final date = DateTime.parse(log.date);
      final x = date.millisecondsSinceEpoch.toDouble();
      final y = log.weight!;
      
      spots.add(FlSpot(x, y));
      
      if (x < minX) minX = x;
      if (x > maxX) maxX = x;
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
    }

    // Add padding to Y axis
    minY = (minY - 2).floorToDouble();
    maxY = (maxY + 2).ceilToDouble();

    // Create background spots for periods
    List<HorizontalLine> periodLines = [];
    // Could add vertical zones for periods using fl_chart ExtraLinesData but for simplicity we rely on the line coloring

    return SizedBox(
      height: 250,
      child: LineChart(
        LineChartData(
          minX: minX,
          maxX: maxX,
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 2,
            getDrawingHorizontalLine: (value) {
              return FlLine(color: Colors.grey.shade200, strokeWidth: 1);
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  final date = DateTime.fromMillisecondsSinceEpoch(value.toInt());
                  final formatted = "${date.month}/${date.day}";
                  // Simple logic to prevent overlapping (not perfect, but works for mock)
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(formatted, style: TextStyle(color: Colors.grey.shade600, fontSize: 10)),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: BloomColors.primary,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  final log = logs[index];
                  // Highlight period days with red dots
                  if (log.isPeriodDay) {
                    return FlDotCirclePainter(
                      radius: 4,
                      color: Colors.red,
                      strokeWidth: 2,
                      strokeColor: Colors.white,
                    );
                  }
                  return FlDotCirclePainter(
                    radius: 4,
                    color: BloomColors.primary,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                color: BloomColors.primary.withOpacity(0.1),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (touchedSpot) => Colors.white,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final log = logs[spot.spotIndex];
                  final phase = log.isPeriodDay ? " (Period)" : "";
                  return LineTooltipItem(
                    "${log.weight} kg$phase\n",
                    TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                    children: [
                      TextSpan(
                        text: log.date,
                        style: TextStyle(color: Colors.grey, fontSize: 10),
                      ),
                    ],
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatistics(List<DailyLog> allLogs) {
    if (allLogs.isEmpty) return const SizedBox.shrink();

    final currentWeight = allLogs.last.weight!;
    final startingWeight = allLogs.first.weight!;
    double highest = allLogs.first.weight!;
    double lowest = allLogs.first.weight!;
    double sum = 0;

    for (var log in allLogs) {
      if (log.weight! > highest) highest = log.weight!;
      if (log.weight! < lowest) lowest = log.weight!;
      sum += log.weight!;
    }

    final average = sum / allLogs.length;
    final diff = currentWeight - startingWeight;
    final diffStr = diff > 0 ? "+${diff.toStringAsFixed(1)}" : diff.toStringAsFixed(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Statistics",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: BloomColors.textDark,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildStatCard("Current", "${currentWeight.toStringAsFixed(1)} kg", diff != 0 ? "$diffStr total" : "")),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard("Average", "${average.toStringAsFixed(1)} kg", "")),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildStatCard("Highest", "${highest.toStringAsFixed(1)} kg", "")),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard("Lowest", "${lowest.toStringAsFixed(1)} kg", "")),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: BloomColors.textDark)),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(subtitle, style: TextStyle(fontSize: 12, color: BloomColors.textMuted)),
          ]
        ],
      ),
    );
  }

  Widget _buildBMISection() {
    if (context.read<BloomState>().height == null || _getWeightLogs().isEmpty) return const SizedBox.shrink();

    final weight = _getWeightLogs().last.weight!;
    final heightInMeters = context.read<BloomState>().height! / 100;
    final bmi = weight / (heightInMeters * heightInMeters);

    String category = "Normal";
    Color catColor = Colors.green;
    if (bmi < 18.5) { category = "Underweight"; catColor = Colors.blue; }
    else if (bmi >= 25 && bmi < 30) { category = "Overweight"; catColor = Colors.orange; }
    else if (bmi >= 30) { category = "Obese"; catColor = Colors.red; }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: catColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Current BMI", style: TextStyle(fontSize: 14, color: catColor.withOpacity(0.8))),
              Text(bmi.toStringAsFixed(1), style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: catColor)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: catColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(category, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildInsights(List<DailyLog> logs) {
    if (logs.length < 3) return const SizedBox.shrink();
    
    // Calculate real correlations
    double periodWeightSum = 0;
    int periodDaysCount = 0;
    double nonPeriodWeightSum = 0;
    int nonPeriodDaysCount = 0;

    for (var log in logs) {
      if (log.weight != null) {
        if (log.isPeriodDay) {
          periodWeightSum += log.weight!;
          periodDaysCount++;
        } else {
          nonPeriodWeightSum += log.weight!;
          nonPeriodDaysCount++;
        }
      }
    }

    String periodInsight = "";
    if (periodDaysCount > 0 && nonPeriodDaysCount > 0) {
      final periodAvg = periodWeightSum / periodDaysCount;
      final nonPeriodAvg = nonPeriodWeightSum / nonPeriodDaysCount;
      final diff = periodAvg - nonPeriodAvg;
      if (diff > 0.5) {
        periodInsight = "Your weight typically increases by about ${diff.toStringAsFixed(1)} kg during your period, likely due to water retention.";
      } else if (diff < -0.5) {
        periodInsight = "Your weight typically decreases by about ${diff.abs().toStringAsFixed(1)} kg during your period.";
      } else {
        periodInsight = "Your weight remains relatively stable during your period compared to other days.";
      }
    }

    String trendInsight = "";
    if (logs.length >= 4) {
      final firstHalf = logs.sublist(0, logs.length ~/ 2);
      final secondHalf = logs.sublist(logs.length ~/ 2);
      
      final firstAvg = firstHalf.map((l) => l.weight!).reduce((a, b) => a + b) / firstHalf.length;
      final secondAvg = secondHalf.map((l) => l.weight!).reduce((a, b) => a + b) / secondHalf.length;
      
      final diff = secondAvg - firstAvg;
      if (diff > 1.0) {
        trendInsight = "You're seeing an upward trend in your average weight recently.";
      } else if (diff < -1.0) {
        trendInsight = "You're seeing a downward trend in your average weight recently.";
      } else {
        trendInsight = "You have maintained a very stable average weight over this period.";
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Smart Insights",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: BloomColors.textDark,
          ),
        ),
        const SizedBox(height: 16),
        if (periodInsight.isNotEmpty) _buildInsightItem(Icons.water_drop, periodInsight),
        if (trendInsight.isNotEmpty) _buildInsightItem(Icons.show_chart, trendInsight),
      ],
    );
  }

  Widget _buildInsightItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: BloomColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 14, color: BloomColors.textMuted)),
          ),
        ],
      ),
    );
  }
}

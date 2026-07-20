import 'dart:math' as math;
import 'package:flutter/material.dart';

class WorkoutInsightsScreen extends StatefulWidget {
  const WorkoutInsightsScreen({Key? key}) : super(key: key);

  @override
  State<WorkoutInsightsScreen> createState() => _WorkoutInsightsScreenState();
}

class _WorkoutInsightsScreenState extends State<WorkoutInsightsScreen>
    with SingleTickerProviderStateMixin {
  int _periodIndex = 1; // 0=Day, 1=Week, 2=Month, 3=Year
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this, initialIndex: 1);
    _tabCtrl.addListener(() {
      if (!_tabCtrl.indexIsChanging) {
        setState(() => _periodIndex = _tabCtrl.index);
      }
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  List<double> get _barData {
    switch (_periodIndex) {
      case 0:
        return [0.5, 0.8, 0.6, 0.9, 0.4, 0.7, 1.0];
      case 1:
        return [0.6, 0.9, 0.4, 0.8, 0.7, 0.3, 0.72];
      case 2:
        return [0.4, 0.6, 0.8, 0.5, 0.7, 0.9, 0.6, 0.4, 0.8, 0.7, 0.5, 0.9];
      default:
        return [0.5, 0.6, 0.4, 0.8, 0.9, 0.7, 0.6, 0.8, 0.5, 0.7, 0.9, 0.8];
    }
  }

  List<String> get _barLabels {
    switch (_periodIndex) {
      case 0:
        return ['9a', '10', '11', '12', '1p', '2', '3'];
      case 1:
        return ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
      case 2:
        return ['1', '5', '10', '15', '20', '25', '30', '5', '10', '15', '20', '25'];
      default:
        return ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Insights',
            style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 20)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPeriodTabs(),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBarChart(),
                  const SizedBox(height: 20),
                  _buildFrequencyCards(),
                  const SizedBox(height: 20),
                  _buildCorrelationSection(),
                  const SizedBox(height: 20),
                  _buildPersonalRecords(),
                  const SizedBox(height: 20),
                  _buildHeatmapSection(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodTabs() {
    final periods = ['Day', 'Week', 'Month', 'Year'];
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabCtrl,
        labelColor: const Color(0xFFB07FD4),
        unselectedLabelColor: Colors.black54,
        indicatorColor: const Color(0xFFB07FD4),
        indicatorWeight: 3,
        tabs: periods.map((p) => Tab(text: p)).toList(),
      ),
    );
  }

  Widget _buildBarChart() {
    final data = _barData;
    final labels = _barLabels;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Workout Frequency',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEFD3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('+12% vs last week',
                    style: TextStyle(fontSize: 11, color: Color(0xFF4CAF50))),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(data.length, (i) {
                final barH = (data[i] * 100).clamp(4.0, 100.0);
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: data.length > 8 ? 2 : 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOut,
                          height: barH,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                const Color(0xFFB07FD4),
                                const Color(0xFFB07FD4).withOpacity(0.5),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          labels.length > i ? labels[i] : '',
                          style: const TextStyle(
                              fontSize: 10, color: Colors.black38),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrequencyCards() {
    final cards = [
      ('🧘', 'Workouts', '5', 'this week', const Color(0xFFD9C7F0)),
      ('🌅', 'Yoga', '3', 'this week', const Color(0xFFDCEFD3)),
      ('🔥', 'Calories', '2,450', 'burned', const Color(0xFFFFD1D9)),
      ('📊', 'Consistency', '86%', 'score', const Color(0xFFFBE4D6)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Overview',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: List.generate(cards.length, (i) {
            final c = cards[i];
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: i < cards.length - 1 ? 10 : 0),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.$5,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.$1, style: const TextStyle(fontSize: 20)),
                    const SizedBox(height: 6),
                    Text(c.$3,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                    Text(c.$4,
                        style: const TextStyle(
                            fontSize: 10, color: Colors.black54)),
                    Text(c.$2,
                        style: const TextStyle(
                            fontSize: 10, color: Colors.black38)),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCorrelationSection() {
    final correlations = [
      ('😴', 'Sleep', 'Better sleep → stronger workouts', 0.82, const Color(0xFFD9C7F0)),
      ('😊', 'Mood', 'Active days improve your mood by 40%', 0.75, const Color(0xFFFFD1D9)),
      ('🌸', 'Cycle', 'Follicular phase = peak performance', 0.68, const Color(0xFFDCEFD3)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Correlations',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...correlations.map((c) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2)),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: c.$5,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                        child: Text(c.$1,
                            style: const TextStyle(fontSize: 22))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.$2,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 2),
                        Text(c.$3,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.black54)),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: c.$4,
                            backgroundColor:
                                Colors.grey.withOpacity(0.15),
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(
                                    Color(0xFFB07FD4)),
                            minHeight: 4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${(c.$4 * 100).toInt()}%',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB07FD4),
                        fontSize: 16),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildPersonalRecords() {
    final records = [
      ('🏆', 'Longest streak', '12 days', 'Jun 2026'),
      ('⚡', 'Most calories', '420 kcal', 'Jul 10'),
      ('⏱', 'Longest session', '52 min', 'Jul 8'),
      ('💪', 'Most workouts', '6 in a week', 'Jun W3'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Personal Records',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            children: List.generate(records.length, (i) {
              final r = records[i];
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Text(r.$1, style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(r.$2,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14)),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(r.$3,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFB07FD4),
                                    fontSize: 15)),
                            Text(r.$4,
                                style: const TextStyle(
                                    fontSize: 10, color: Colors.black38)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (i < records.length - 1)
                    Divider(height: 1, color: Colors.grey.withOpacity(0.1)),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildHeatmapSection() {
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Activity Heatmap',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _miniHeatmap(now.subtract(const Duration(days: 60))),
              _miniHeatmap(now.subtract(const Duration(days: 30))),
              _miniHeatmap(now),
            ],
          ),
        ),
      ],
    );
  }

  Widget _miniHeatmap(DateTime monthDate) {
    final rng = math.Random(monthDate.month);
    final firstDay = DateTime(monthDate.year, monthDate.month, 1);
    final startOffset = firstDay.weekday - 1;
    final daysInMonth = DateTime(monthDate.year, monthDate.month + 1, 0).day;
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(months[monthDate.month - 1],
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.black54)),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(5, (weekIndex) {
            return Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Column(
                children: List.generate(7, (dayIndex) {
                  final dayNumber =
                      (weekIndex * 7) + dayIndex - startOffset + 1;
                  final isValid =
                      dayNumber > 0 && dayNumber <= daysInMonth;
                  final isDone = isValid && rng.nextDouble() > 0.5;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: !isValid
                          ? Colors.transparent
                          : isDone
                              ? const Color(0xFF9059C3)
                              : const Color(0xFFF0F0F0),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
            );
          }),
        ),
      ],
    );
  }
}

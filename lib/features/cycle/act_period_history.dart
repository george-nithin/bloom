import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/cycle.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import 'act_day_details.dart';
import 'dialogs/log_period_dialog.dart';
import 'package:provider/provider.dart';

class PeriodHistoryScreen extends StatefulWidget {
  const PeriodHistoryScreen({Key? key}) : super(key: key);

  @override
  State<PeriodHistoryScreen> createState() => _PeriodHistoryScreenState();
}

class _PeriodHistoryScreenState extends State<PeriodHistoryScreen> {

  List<Cycle> get _sortedCycles {
    final c = List<Cycle>.from(context.read<BloomState>().cycles);
    c.sort((a, b) => b.startDate.compareTo(a.startDate)); // descending
    return c;
  }

  int get _avgCycleLen => context.read<BloomState>().cyLen > 0 ? context.read<BloomState>().cyLen : 28;

  int get _avgPeriodLen {
    final cycles = context.read<BloomState>().cycles.where((c) => c.periodLength != null).toList();
    if (cycles.isEmpty) return 5;
    final total = cycles.fold<int>(0, (sum, c) => sum + c.periodLength!);
    return (total / cycles.length).round();
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    final cycles = _sortedCycles;
    
    // Group by year
    final groupedCycles = <int, List<Cycle>>{};
    for (var cycle in cycles) {
       final year = DateTime.parse(cycle.startDate).year;
       groupedCycles.putIfAbsent(year, () => []).add(cycle);
    }
    
    final sortedYears = groupedCycles.keys.toList()..sort((a,b) => b.compareTo(a));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Cycle History', style: GoogleFonts.roboto(fontSize: 22, color: Colors.black)),
      ),
      body: cycles.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFF0F5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.calendar_today_rounded,
                        size: 50,
                        color: Color(0xFFF9388F),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'No Cycle History Yet',
                      style: GoogleFonts.roboto(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Log your period dates to track your cycle length, period duration, and regularity history.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        color: const Color(0xFFA89B94),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        showLogPeriodDialog(
                          context,
                          context.read<BloomState>(),
                          () => setState(() {}),
                        );
                      },
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Log Period'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF9388F),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              physics: const BouncingScrollPhysics(),
              child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 15,
                offset: const Offset(0, 5),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCycleLegend(),
              const SizedBox(height: 24),
              ...sortedYears.map((year) {
                 return Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                      Text('$year', style: GoogleFonts.roboto(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
                      const SizedBox(height: 16),
                      ...groupedCycles[year]!.map((cycle) {
                         final idx = cycles.indexOf(cycle);
                         final isCurrent = idx == 0;
                         return _buildCycleRow(cycle, isCurrent);
                      }).toList(),
                      const SizedBox(height: 8),
                   ]
                 );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCycleLegend() {
    return Row(
      children: [
        _legendItem(const Color(0xFFFF66A3), 'Period'),
        const SizedBox(width: 12),
        _legendItem(const Color(0xFFB3E5FC), 'Fertility window'),
        const SizedBox(width: 12),
        _legendItem(const Color(0xFF29B6F6), 'Ovulation'),
      ],
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFF6B5E59))),
      ],
    );
  }

  Widget _buildCycleRow(Cycle cycle, bool isCurrent) {
    final start = DateTime.parse(cycle.startDate);
    
    int length = _avgCycleLen;
    DateTime end = start.add(Duration(days: length - 1));
    
    final cycles = _sortedCycles;
    final idx = cycles.indexOf(cycle);
    if (idx > 0 && idx < cycles.length) {
      final nextCycleStart = DateTime.parse(cycles[idx - 1].startDate);
      length = nextCycleStart.difference(start).inDays;
      end = nextCycleStart.subtract(const Duration(days: 1));
    }

    String dateText = '';
    if (isCurrent) {
      dateText = 'Started ${DateFormat('d MMM').format(start)}';
    } else {
      dateText = '${DateFormat('d MMM').format(start)} - ${DateFormat('d MMM').format(end)}';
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
                style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFF908A87)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            dateText,
            style: GoogleFonts.roboto(fontSize: 14, color: const Color(0xFF908A87)),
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
          color = const Color(0xFFFF66A3); // Period
        } else if (day == ovulationDay) {
          color = const Color(0xFF29B6F6); // Ovulation
        } else if (day >= ovulationDay - 5 && day < ovulationDay) {
          color = const Color(0xFFB3E5FC); // Fertility window
        }

        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}

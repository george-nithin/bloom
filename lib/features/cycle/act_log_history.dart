import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../../theme/bloom_theme.dart';
import '../../models/daily_log.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class LogHistoryScreen extends StatelessWidget {

  const LogHistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    // Get all logs and sort them chronologically (newest first)
    final allLogs = state.dailyLogs.values.toList();
    allLogs.sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D1B14)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Log History",
          style: TextStyle(
            color: Color(0xFF2D1B14),
            fontWeight: FontWeight.bold,
            fontSize: 20,
            fontFamily: 'Outfit',
          ),
        ),
      ),
      body: allLogs.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: const Color(0xFFA89B94).withOpacity(0.5)),
                  const SizedBox(height: 16),
                  const Text(
                    "No logs yet",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFA89B94),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Your daily health logs will appear here.",
                    style: TextStyle(color: Color(0xFFA89B94)),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: allLogs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final log = allLogs[index];
                DateTime? date;
                try {
                  date = DateTime.parse(log.date);
                } catch (_) {
                  final parts = log.date.split('-');
                  if (parts.length == 3) {
                    date = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
                  }
                }
                
                if (date == null) return const SizedBox.shrink();
                
                return _buildLogCard(log, date);
              },
            ),
    );
  }

  Widget _buildLogCard(DailyLog log, DateTime date) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFF0E0DA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  DateFormat('EEEE, MMM d, yyyy').format(date),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF2D1B14),
                  ),
                ),
              ),
              if (log.isPeriodDay)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5CCFF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    "Period",
                    style: TextStyle(
                      color: Color(0xFF8B4DCC),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          
          if (log.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              "\"${log.notes}\"",
              style: const TextStyle(
                fontStyle: FontStyle.italic,
                color: Color(0xFF6B5E59),
              ),
            ),
          ],

          const SizedBox(height: 12),
          
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (log.flow != null && log.flow!.isNotEmpty) _buildChip(log.flow!, const Color(0xFFFF4081)),
              ...log.symptoms.map((s) => _buildChip(s, const Color(0xFFFFA751))),
              if (log.mood != null && log.mood!.isNotEmpty) _buildChip(log.mood!, const Color(0xFF4FC3F7)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

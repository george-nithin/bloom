import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';

import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../models/baby_models.dart';
import 'act_feeding_tracker.dart';

class BabyTrackerScreen extends StatefulWidget {
  final BloomState state;
  const BabyTrackerScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<BabyTrackerScreen> createState() => _BabyTrackerScreenState();
}

class _BabyTrackerScreenState extends State<BabyTrackerScreen> {
  final _uuid = const Uuid();

  void _logDiaper(DiaperType type) {
    final log = DiaperLog(
      id: _uuid.v4(),
      timestamp: DateTime.now(),
      type: type,
    );
    widget.state.addDiaperLog(log);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text("Diaper logged successfully", style: GoogleFonts.outfit()),
      backgroundColor: BloomColors.primary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ));
  }

  void _logSleep() {
    showDialog(
      context: context,
      builder: (context) {
        int hours = 2;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Text("Log Sleep", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("$hours Hours", style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: BloomColors.primary)),
                Slider(
                  value: hours.toDouble(),
                  min: 1,
                  max: 12,
                  divisions: 11,
                  activeColor: BloomColors.primary,
                  onChanged: (val) => setDialogState(() => hours = val.toInt()),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel", style: GoogleFonts.outfit(color: Colors.grey))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BloomColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  final log = BabySleepLog(
                    id: _uuid.v4(),
                    startTime: DateTime.now().subtract(Duration(hours: hours)),
                    endTime: DateTime.now(),
                  );
                  widget.state.addBabySleepLog(log);
                  Navigator.pop(context);
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text("Sleep logged successfully", style: GoogleFonts.outfit()),
                    backgroundColor: BloomColors.primary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ));
                },
                child: Text("Save", style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final todayFeedings = widget.state.feedingLogs.where((l) => l.timestamp.day == DateTime.now().day && l.timestamp.month == DateTime.now().month).length;
    final todayDiapers = widget.state.diaperLogs.where((l) => l.timestamp.day == DateTime.now().day && l.timestamp.month == DateTime.now().month).length;
    
    int totalSleepMins = 0;
    for (var log in widget.state.babySleepLogs.where((l) => l.startTime.day == DateTime.now().day && l.startTime.month == DateTime.now().month)) {
      if (log.endTime != null) {
        totalSleepMins += log.endTime!.difference(log.startTime).inMinutes;
      }
    }
    final sleepHours = totalSleepMins ~/ 60;
    final sleepMins = totalSleepMins % 60;

    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BloomColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Baby Care",
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: BloomColors.textDark,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Today's Summary
            Text("Today's Summary", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: BloomColors.textDark)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildSummaryCard("Feedings", "$todayFeedings logs", Icons.restaurant, const Color(0xFFE85D75))),
                const SizedBox(width: 16),
                Expanded(child: _buildSummaryCard("Diapers", "$todayDiapers changes", Icons.baby_changing_station, const Color(0xFF6BCB9B))),
              ],
            ),
            const SizedBox(height: 16),
            _buildSummaryCard("Sleep", "${sleepHours}h ${sleepMins}m today", Icons.nightlight_round, const Color(0xFFB07FD4)),
            const SizedBox(height: 32),

            // Quick Loggers
            Text("Quick Log", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: BloomColors.textDark)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: BloomColors.primary.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Diaper Change", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: BloomColors.textDark)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildQuickActionBtn("Wet", Icons.water_drop, Colors.blue, () => _logDiaper(DiaperType.wet)),
                      _buildQuickActionBtn("Dirty", Icons.coronavirus, Colors.brown, () => _logDiaper(DiaperType.dirty)),
                      _buildQuickActionBtn("Mixed", Icons.merge_type, Colors.purple, () => _logDiaper(DiaperType.mixed)),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 16),
                  Text("Baby Sleep", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: BloomColors.textDark)),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.bedtime, color: Colors.white),
                      label: Text("Log Sleep Session", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB07FD4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: _logSleep,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Go to feeding tracker
            SizedBox(
              width: double.infinity,
              height: 64,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.restaurant, color: BloomColors.primary),
                label: Text("Open Feeding Tracker", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: BloomColors.primary)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: BloomColors.primary, width: 2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => FeedingTrackerScreen(state: widget.state)),
                  );
                  setState(() {}); // refresh stats on return
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(value, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          Text(title, style: GoogleFonts.outfit(fontSize: 14, color: color.withValues(alpha: 0.8))),
        ],
      ),
    );
  }

  Widget _buildQuickActionBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w500, color: BloomColors.textDark)),
        ],
      ),
    );
  }
}

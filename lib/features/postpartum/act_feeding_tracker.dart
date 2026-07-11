import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:uuid/uuid.dart';

import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../models/baby_models.dart';

class FeedingTrackerScreen extends StatefulWidget {
  final BloomState state;
  const FeedingTrackerScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<FeedingTrackerScreen> createState() => _FeedingTrackerScreenState();
}

class _FeedingTrackerScreenState extends State<FeedingTrackerScreen> {
  Timer? _timer;
  int _elapsedSeconds = 0;
  FeedingType? _activeTimerType;
  final _uuid = const Uuid();

  void _toggleTimer(FeedingType type) {
    if (_activeTimerType == type) {
      // Stop timer and save
      _timer?.cancel();
      final log = FeedingLog(
        id: _uuid.v4(),
        timestamp: DateTime.now().subtract(Duration(seconds: _elapsedSeconds)),
        type: type,
        durationMinutes: (_elapsedSeconds / 60).round(),
      );
      widget.state.addFeedingLog(log);
      setState(() {
        _timer = null;
        _activeTimerType = null;
        _elapsedSeconds = 0;
      });
    } else if (_activeTimerType == null) {
      // Start timer
      setState(() {
        _activeTimerType = type;
        _elapsedSeconds = 0;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _elapsedSeconds++;
        });
      });
    }
  }

  void _logBottle() {
    showDialog(
      context: context,
      builder: (context) {
        double amount = 60; // default 60ml
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Text("Log Bottle", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("${amount.toInt()} ml", style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: BloomColors.primary)),
                Slider(
                  value: amount,
                  min: 10,
                  max: 300,
                  divisions: 29,
                  activeColor: BloomColors.primary,
                  onChanged: (val) => setDialogState(() => amount = val),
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
                  final log = FeedingLog(
                    id: _uuid.v4(),
                    timestamp: DateTime.now(),
                    type: FeedingType.bottle,
                    durationMinutes: 5,
                    amountMl: amount.toInt(),
                  );
                  widget.state.addFeedingLog(log);
                  Navigator.pop(context);
                  setState(() {});
                },
                child: Text("Save", style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTimer(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logs = widget.state.feedingLogs;
    final todayLogs = logs.where((l) => l.timestamp.day == DateTime.now().day && l.timestamp.month == DateTime.now().month).toList();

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
          "Feeding Tracker",
          style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: BloomColors.textDark),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Timers
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(color: BloomColors.primary.withOpacity(0.05), blurRadius: 16, offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              children: [
                Text("Breastfeeding", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: BloomColors.textDark)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildTimerButton("Left", FeedingType.leftBreast),
                    _buildTimerButton("Right", FeedingType.rightBreast),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _logBottle,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: BloomColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.local_drink, color: BloomColors.primary),
                        const SizedBox(width: 8),
                        Text("Log Bottle", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: BloomColors.primary)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // History
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text("Today's Logs", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: BloomColors.textDark)),
                  ),
                  Expanded(
                    child: todayLogs.isEmpty
                        ? Center(child: Text("No feedings logged today", style: GoogleFonts.outfit(color: BloomColors.textMuted)))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            itemCount: todayLogs.length,
                            itemBuilder: (context, index) {
                              final log = todayLogs[index];
                              IconData icon = Icons.water_drop;
                              String title = "Left Breast";
                              if (log.type == FeedingType.rightBreast) title = "Right Breast";
                              if (log.type == FeedingType.bottle) {
                                icon = Icons.local_drink;
                                title = "Bottle (${log.amountMl} ml)";
                              }

                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: BloomColors.scaffoldBg,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                      child: Icon(icon, color: BloomColors.primary),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: BloomColors.textDark)),
                                          Text(DateFormat('h:mm a').format(log.timestamp), style: GoogleFonts.outfit(color: BloomColors.textMuted)),
                                        ],
                                      ),
                                    ),
                                    Text("${log.durationMinutes} min", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: BloomColors.textDark)),
                                  ],
                                ),
                              );
                            },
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

  Widget _buildTimerButton(String label, FeedingType type) {
    final isActive = _activeTimerType == type;
    final isDisabled = _activeTimerType != null && _activeTimerType != type;

    return GestureDetector(
      onTap: isDisabled ? null : () => _toggleTimer(type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: isActive ? BloomColors.primary : (isDisabled ? Colors.grey.shade200 : BloomColors.primary.withOpacity(0.1)),
          shape: BoxShape.circle,
          boxShadow: isActive ? [BoxShadow(color: BloomColors.primary.withOpacity(0.4), blurRadius: 16, spreadRadius: 4)] : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: isActive ? Colors.white : (isDisabled ? Colors.grey : BloomColors.primary))),
            if (isActive) ...[
              const SizedBox(height: 8),
              Text(_formatTimer(_elapsedSeconds), style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            ]
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../services/hydration_state.dart';
import '../models/hydration_models.dart';
import 'package:intl/intl.dart';

class HydrationHistoryScreen extends StatelessWidget {
  final HydrationState hydrationState;

  const HydrationHistoryScreen({Key? key, required this.hydrationState}) : super(key: key);

  String _getTimeOfDay(DateTime time) {
    final hour = time.hour;
    if (hour >= 5 && hour < 12) return 'Morning';
    if (hour >= 12 && hour < 17) return 'Noon';
    if (hour >= 17 && hour < 21) return 'Evening';
    return 'Night';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        title: const Text('History', style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: AnimatedBuilder(
        animation: hydrationState,
        builder: (context, child) {
          final today = hydrationState.today;
          
          // Group entries by time of day
          final Map<String, List<HydrationEntry>> grouped = {
            'Morning': [],
            'Noon': [],
            'Evening': [],
            'Night': [],
          };
          
          for (var entry in today.entries) {
            grouped[_getTimeOfDay(entry.timestamp)]!.add(entry);
          }

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // Summary Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4A34E8), Color(0xFF388DF8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Text(
                      DateFormat.yMMMMd().format(today.date),
                      style: const TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "${today.actualConsumedMl} ml",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      "Total Drank Today",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Grouped History
              ...['Morning', 'Noon', 'Evening', 'Night'].map((timeOfDay) {
                final list = grouped[timeOfDay]!;
                if (list.isEmpty) return const SizedBox.shrink();
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      timeOfDay,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...list.reversed.map((entry) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFE0F7FF),
                            child: Icon(Icons.water_drop, color: Color(0xFF48CAE4)),
                          ),
                          title: Text("${entry.amountMl} ml", style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(DateFormat.jm().format(entry.timestamp)),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.grey),
                            onPressed: () {
                              hydrationState.deleteDrink(entry.id);
                            },
                          ),
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 24),
                  ],
                );
              }).toList(),
              
              if (today.entries.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: Text(
                      "No drinks logged today.",
                      style: TextStyle(color: Colors.black54, fontSize: 16),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

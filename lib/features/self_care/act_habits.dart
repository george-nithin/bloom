import 'package:flutter/material.dart';
import '../../theme/bloom_theme.dart';
import '../../state/bloom_state.dart';
import '../../widgets/generic_modals.dart';
import '../../widgets/self_care_dialog.dart';
import '../../models/self_care_log.dart';

class HabitsScreen extends StatefulWidget {
  final BloomState state;

  const HabitsScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  Color _parseHexColor(String hexStr) {
    final hex = hexStr.replaceFirst('#', '');
    return Color(int.parse("FF$hex", radix: 16));
  }

  IconData _mapIcon(String name) {
    switch (name) {
      case 'spa': return Icons.spa;
      case 'favorite': return Icons.favorite;
      case 'directions_walk': return Icons.directions_walk;
      case 'movie': return Icons.movie;
      case 'restaurant': return Icons.restaurant;
      case 'soap': return Icons.soap;
      case 'auto_awesome': return Icons.auto_awesome;
      case 'face_retouching_natural': return Icons.face_retouching_natural;
      case 'style': return Icons.style;
      case 'weekend': return Icons.weekend;
      case 'menu_book': return Icons.menu_book;
      case 'phonelink_erase': return Icons.phonelink_erase;
      default: return Icons.star;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final todayStr = DateTime.now().toIso8601String().split('T')[0];
    int activeCount = 0;
    int totalCount = CARE_HABITS.length;
    for (var habit in CARE_HABITS) {
      if (state.sc[habit.id]?.contains(todayStr) == true) {
        activeCount++;
      }
    }
    
    final completedRoutines = state.selfCareLogs.where((s) => s.lastDone == todayStr).length;
    final totalRoutines = state.selfCareLogs.length;
    
    final completedTotal = activeCount + completedRoutines;
    final grandTotal = totalCount + totalRoutines;
    
    final pct = grandTotal > 0 ? ((completedTotal / grandTotal) * 100).round() : 0;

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
          "Habits & Self-Care",
          style: TextStyle(
            fontFamily: 'Outfit',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D1B14),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFF0E0DA)),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2D1B14).withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Self-Care Progress",
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D1B14),
                        ),
                      ),
                      Text(
                        "$pct%",
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: BloomColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: grandTotal > 0 ? completedTotal / grandTotal : 0.0,
                      backgroundColor: const Color(0xFFF0E0DA),
                      valueColor: const AlwaysStoppedAnimation<Color>(BloomColors.primary),
                      minHeight: 5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Core Habits Section Header
            const Text(
              "DAILY TRACKERS",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFFA89B94),
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),

            // Core Habits list
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: CARE_HABITS.length,
              itemBuilder: (context, idx) {
                final c = CARE_HABITS[idx];
                final isToggled = state.sc[c.id]?.contains(todayStr) ?? false;
                final streak = state.getHabitStreak(c.id);
                final iconBgColor = _parseHexColor(c.bg);
                final iconColor = _parseHexColor(c.color);

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFF0E0DA)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: iconBgColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _mapIcon(c.icon),
                          color: iconColor,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.name,
                              style: const TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2D1B14),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Text(
                                  c.freq,
                                  style: const TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 10,
                                    color: Color(0xFFA89B94),
                                  ),
                                ),
                                if (streak > 0) ...[
                                  const SizedBox(width: 8),
                                  const Icon(Icons.local_fire_department, size: 10, color: BloomColors.primary),
                                  const SizedBox(width: 2),
                                  Text(
                                    "$streak streak",
                                    style: const TextStyle(
                                      fontFamily: 'Outfit',
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: BloomColors.primary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      GestureDetector(
                        onTap: () {
                          state.toggleHabit(c.id);
                          setState(() {});
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 44,
                          height: 26,
                          decoration: BoxDecoration(
                            color: isToggled ? BloomColors.primary : const Color(0xFFF0E0DA),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          padding: const EdgeInsets.all(3),
                          child: AnimatedAlign(
                            duration: const Duration(milliseconds: 200),
                            alignment: isToggled ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 3,
                                    offset: Offset(0, 1),
                                  )
                                ]
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // Custom Routines Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "MY SELF-CARE ROUTINES",
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFA89B94),
                    letterSpacing: 1.2,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => AddSelfCareDialog(state: state),
                    ).then((_) => setState(() {}));
                  },
                  icon: const Icon(Icons.add, size: 12),
                  label: const Text("Add Routine", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (state.selfCareLogs.isEmpty) ...[
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32.0),
                  child: Column(
                    children: const [
                      Text("🌸", style: TextStyle(fontSize: 32)),
                      SizedBox(height: 10),
                      Text(
                        "No custom routines scheduled yet.\nTap 'Add Routine' to start tracking streak rewards!",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: 'Outfit', fontSize: 11, color: Color(0xFFA89B94)),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: state.selfCareLogs.length,
                itemBuilder: (context, idx) {
                  final log = state.selfCareLogs[idx];
                  final doneToday = log.lastDone == todayStr;

                  IconData catIcon = Icons.star;
                  Color catColor = BloomColors.primary;
                  Color catBg = const Color(0xFFFFE4EC);

                  if (log.category == 'face') {
                    catIcon = Icons.face_retouching_natural;
                    catColor = BloomColors.primary;
                    catBg = const Color(0xFFFFE4EC);
                  } else if (log.category == 'hair') {
                    catIcon = Icons.spa;
                    catColor = BloomColors.gradientBottom;
                    catBg = const Color(0xFFFFF0E6);
                  } else if (log.category == 'nail') {
                    catIcon = Icons.brush;
                    catColor = const Color(0xFFB07FD4);
                    catBg = const Color(0xFFF0E6FF);
                  } else if (log.category == 'body') {
                    catIcon = Icons.bathtub;
                    catColor = const Color(0xFF6BCB9B);
                    catBg = const Color(0xFFE6F5F0);
                  } else if (log.category == 'workout') {
                    catIcon = Icons.directions_run;
                    catColor = const Color(0xFF6B9FD4);
                    catBg = const Color(0xFFE8F0F8);
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFF0E0DA)),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: catBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(catIcon, color: catColor, size: 16),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                log.activityName,
                                style: const TextStyle(fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Every ${log.frequencyDays} days  •  Next due: ${log.nextDue}",
                                style: const TextStyle(fontFamily: 'Outfit', fontSize: 10, color: Color(0xFFA89B94)),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            doneToday ? Icons.check_circle : Icons.radio_button_unchecked,
                            color: BloomColors.primary,
                            size: 20,
                          ),
                          onPressed: () {
                            if (doneToday) return;
                            
                            final freq = log.frequencyDays;
                            final nextDueStr = DateTime.now().add(Duration(days: freq)).toIso8601String().split('T')[0];
                            
                            final updated = SelfCareLog(
                              id: log.id,
                              activityName: log.activityName,
                              category: log.category,
                              lastDone: todayStr,
                              nextDue: nextDueStr,
                              frequencyDays: freq,
                              photoUrls: log.photoUrls,
                              notes: log.notes,
                            );
                            
                            state.addOrUpdateSelfCareLog(updated);
                            state.gainXP(10);
                            setState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Streak kept! Gained +10 XP! 🌟")),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Color(0xFFA89B94), size: 18),
                          onPressed: () {
                            state.deleteSelfCareLog(log.id);
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

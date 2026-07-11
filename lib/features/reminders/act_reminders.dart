import 'package:flutter/material.dart';
import '../../theme/bloom_theme.dart';
import '../../state/bloom_state.dart';
import '../../widgets/generic_modals.dart';
import '../../models/reminder.dart';

class RemindersScreen extends StatefulWidget {
  final BloomState state;

  const RemindersScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  IconData _mapReminderIcon(String category) {
    switch (category) {
      case 'water': return Icons.local_drink_outlined;
      case 'medicine': return Icons.medical_services_outlined;
      case 'self_care': return Icons.spa_outlined;
      case 'exercise': return Icons.directions_run_outlined;
      default: return Icons.alarm_on_outlined;
    }
  }

  Color _getReminderColor(String category) {
    switch (category) {
      case 'water': return const Color(0xFF6B9FD4);
      case 'medicine': return const Color(0xFFD94F4F);
      case 'self_care': return BloomColors.primary;
      case 'exercise': return const Color(0xFF6BCB9B);
      default: return const Color(0xFFA89B94);
    }
  }

  Color _getReminderBg(String category) {
    switch (category) {
      case 'water': return const Color(0xFFE8F0F8);
      case 'medicine': return const Color(0xFFFDE8E8);
      case 'self_care': return const Color(0xFFFFE4EC);
      case 'exercise': return const Color(0xFFE6F5F0);
      default: return const Color(0xFFF0ECE8);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final List<Reminder> list = state.reminders;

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
          "Reminders",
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
            // Add Button Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Today's Agenda",
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D1B14),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => AddReminderDialog(state: state),
                    ).then((_) => setState(() {}));
                  },
                  icon: const Icon(Icons.add, size: 14),
                  label: const Text("Add New"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            if (list.isEmpty) ...[
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48.0),
                  child: Column(
                    children: [
                      const Icon(Icons.checklist, size: 48, color: Color(0xFFF0E0DA)),
                      const SizedBox(height: 14),
                      const Text(
                        "All reminders cleared!\nSchedule tasks to sync with your phases.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 12,
                          height: 1.6,
                          color: Color(0xFFA89B94),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: list.length,
                itemBuilder: (context, idx) {
                  final r = list[idx];
                  final iconColor = _getReminderColor(r.category);
                  final iconBg = _getReminderBg(r.category);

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
                            color: iconBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            _mapReminderIcon(r.category),
                            color: iconColor,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.title,
                                style: TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  decoration: r.completed ? TextDecoration.lineThrough : null,
                                  color: r.completed ? const Color(0xFFA89B94) : const Color(0xFF2D1B14),
                                ),
                              ),
                              if (r.description != null && r.description!.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  r.description!,
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 10,
                                    decoration: r.completed ? TextDecoration.lineThrough : null,
                                    color: const Color(0xFFA89B94),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 2),
                              Text(
                                "${r.repeat_interval.toUpperCase()}  •  ${r.scheduled_time.substring(0, 5)}",
                                style: const TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: BloomColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),

                        IconButton(
                          icon: Icon(
                            r.completed ? Icons.check_circle : Icons.radio_button_unchecked,
                            color: BloomColors.primary,
                            size: 20,
                          ),
                          onPressed: () {
                            state.toggleReminder(r.id);
                            setState(() {});
                          },
                        ),

                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Color(0xFFA89B94),
                            size: 18,
                          ),
                          onPressed: () {
                            state.deleteReminder(r.id);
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

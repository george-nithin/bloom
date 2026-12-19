import 'package:flutter/material.dart';
import '../../theme/bloom_theme.dart';
import '../../state/bloom_state.dart';
import '../../widgets/generic_modals.dart';
import '../../widgets/bloom_paper_schedule_card.dart';
import '../subscription/premium_gate.dart';
import '../../models/reminder.dart';
import '../../utils/calendar_utils.dart';
import 'package:provider/provider.dart';

class RemindersScreen extends StatefulWidget {

  const RemindersScreen({Key? key}) : super(key: key);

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
      final state = context.watch<BloomState>();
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
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D1B14),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    if (list.length >= PremiumGate.freeReminderLimit &&
                        !PremiumGate.requirePremium(
                          context,
                          featureName: 'Unlimited Reminders',
                          description:
                              'Free accounts include up to ${PremiumGate.freeReminderLimit} reminders. Upgrade to Bloom Premium for unlimited alerts.',
                          icon: Icons.notifications_active_rounded,
                        )) {
                      return;
                    }
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => AddReminderDialog(),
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
              BloomNotebookGridShell(
                padding: const EdgeInsets.fromLTRB(16, 36, 16, 30),
                child: const BloomFloatingReminderBanner(
                  icon: Icons.event_available_rounded,
                  title: 'All reminders cleared!',
                  subtitle: 'Schedule tasks to sync with your cycle phases.',
                  accentColor: BloomColors.primary,
                ),
              ),
            ] else ...[
              BloomNotebookGridShell(
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: list.length,
                  itemBuilder: (context, idx) {
                    final r = list[idx];
                    final iconColor = _getReminderColor(r.category);
                    final iconBg = _getReminderBg(r.category);
                    final timeStr = r.scheduled_time.length >= 5
                        ? r.scheduled_time.substring(0, 5)
                        : r.scheduled_time;

                    return BloomPaperScheduleCard(
                      headerLeft: r.category.replaceAll('_', ' '),
                      headerRight: '${r.repeat_interval} • $timeStr',
                      title: r.title,
                      subtitle: (r.description != null && r.description!.isNotEmpty)
                          ? r.description
                          : 'Scheduled at $timeStr',
                      accentColor: r.is_active ? iconColor : Colors.grey,
                      tintColor: r.is_active ? iconBg : const Color(0xFFF3F1F2),
                      strikethrough: r.completed,
                      onTap: () => _showReminderDetails(context, r, state),
                      headerTrailing: SizedBox(
                        height: 24,
                        child: Transform.scale(
                          scale: 0.72,
                          child: Switch(
                            value: r.is_active,
                            activeThumbColor: BloomColors.primary,
                            onChanged: (val) {
                              final updated = Reminder(
                                id: r.id,
                                title: r.title,
                                description: r.description,
                                category: r.category,
                                repeat_interval: r.repeat_interval,
                                scheduled_time: r.scheduled_time,
                                notifications_enabled: val,
                                is_active: val,
                                completed_dates: r.completed_dates,
                                skipped_dates: r.skipped_dates,
                                missed_dates: r.missed_dates,
                                created_at: r.created_at,
                              );
                              state.addReminder(updated);
                              setState(() {});
                            },
                          ),
                        ),
                      ),
                      trailingBadge: GestureDetector(
                        onTap: r.is_active
                            ? () {
                                state.toggleReminder(r.id);
                                setState(() {});
                              }
                            : null,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: r.completed
                                ? BloomColors.primary
                                : Colors.white.withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: r.is_active
                                  ? iconColor.withValues(alpha: 0.5)
                                  : Colors.grey.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Icon(
                            r.completed
                                ? Icons.check_rounded
                                : _mapReminderIcon(r.category),
                            color: r.completed
                                ? Colors.white
                                : (r.is_active ? iconColor : Colors.grey),
                            size: 16,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _syncReminderToGoogleCalendar(Reminder r) async {
    final now = DateTime.now();
    final timeParts = r.scheduled_time.split(':');
    int hour = 9;
    int minute = 0;
    if (timeParts.length >= 2) {
      hour = int.tryParse(timeParts[0]) ?? 9;
      minute = int.tryParse(timeParts[1]) ?? 0;
    }
    
    final startDateTime = DateTime(now.year, now.month, now.day, hour, minute);
    final endDateTime = startDateTime.add(const Duration(minutes: 30));
    
    String? recurParam;
    if (r.repeat_interval == 'daily') {
      recurParam = 'FREQ=DAILY';
    } else if (r.repeat_interval == 'weekly') {
      recurParam = 'FREQ=WEEKLY';
    } else if (r.repeat_interval == 'monthly') {
      recurParam = 'FREQ=MONTHLY';
    } else if (r.repeat_interval == 'yearly') {
      recurParam = 'FREQ=YEARLY';
    }
    
    final title = "${r.category.toUpperCase()} Reminder: ${r.title}";
    final description = r.description ?? "Reminder scheduled via Bloom App.";
    
    await CalendarUtils.syncEvent(
      title: title,
      description: description,
      startDate: startDateTime,
      endDate: endDateTime,
      recurrenceRule: recurParam,
    );
  }

  void _showReminderDetails(BuildContext context, Reminder r, BloomState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _getReminderBg(r.category),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(_mapReminderIcon(r.category), color: _getReminderColor(r.category)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D1B14),
                            ),
                          ),
                          Text(
                            r.category.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: BloomColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (r.description != null && r.description!.isNotEmpty) ...[
                  const Text(
                    "Details",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    r.description!,
                    style: const TextStyle(fontSize: 14, color: Color(0xFFA89B94)),
                  ),
                  const SizedBox(height: 24),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Time", style: TextStyle(fontSize: 12, color: Color(0xFFA89B94))),
                        Text(
                          r.scheduled_time.substring(0, 5),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Repeats", style: TextStyle(fontSize: 12, color: Color(0xFFA89B94))),
                        Text(
                          r.repeat_interval.toUpperCase(),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _syncReminderToGoogleCalendar(r);
                    },
                    icon: const Icon(Icons.calendar_month),
                    label: const Text("Sync with Google Calendar", style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BloomColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      state.deleteReminder(r.id);
                      Navigator.pop(context);
                      setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Reminder deleted")),
                      );
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text("Delete Reminder", style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFDE8E8),
                      foregroundColor: const Color(0xFFD94F4F),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

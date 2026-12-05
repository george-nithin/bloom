import 'package:flutter/material.dart';

import '../../../../theme/bloom_theme.dart';

import '../theme/week_detail_theme.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';
import '../widgets/week_detail_sheets.dart';


class MedicalCareSection extends StatefulWidget {
  final String text;
  final Color color;
  final Map<String, bool> checkedItems;
  final int week;
  const MedicalCareSection({
    Key? key,
    required this.text,
    required this.color,
    required this.checkedItems,
    required this.week,
  }) : super(key: key);
  @override
  State<MedicalCareSection> createState() => _MedicalCareSectionState();
}

class _MedicalCareSectionState extends State<MedicalCareSection> {
  IconData _getMedicalIcon(String text) {
    final t = text.toLowerCase();
    if (t.contains('blood') || t.contains('test')) return Icons.water_drop_rounded;
    if (t.contains('ultrasound') || t.contains('scan')) return Icons.monitor_heart_rounded;
    if (t.contains('glucose')) return Icons.science_rounded;
    if (t.contains('vaccine') || t.contains('shot')) return Icons.vaccines_rounded;
    if (t.contains('heartbeat')) return Icons.favorite_rounded;
    return Icons.medical_information_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final points = _splitSentences(widget.text);
    return SectionCard(
      title: 'Medical Care',
      color: widget.color,
      icon: Icons.medical_services_rounded,
      pattern: PatternType.burst,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...points.map((p) {
            final reminderOn = widget.checkedItems['reminder::$p'] == true;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: widget.color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: widget.color.withOpacity(0.2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: widget.color.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      _getMedicalIcon(p),
                      color: widget.color,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        p,
                        style: AppTextStyles.sf(
                          fontSize: 14.5,
                          height: 1.5,
                          color: const Color(0xFF2D1B14),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: () => setState(() {
                      widget.checkedItems['reminder::$p'] = !reminderOn;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          duration: const Duration(milliseconds: 1400),
                          content: Text(
                            !reminderOn
                                ? 'Reminder set'
                                : 'Reminder removed',
                          ),
                        ),
                      );
                    }),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: reminderOn
                            ? widget.color
                            : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: reminderOn ? widget.color : widget.color.withOpacity(0.3),
                        ),
                      ),
                      child: Icon(
                        reminderOn
                            ? Icons.notifications_active_rounded
                            : Icons.add_alert_rounded,
                        size: 20,
                        color: reminderOn ? Colors.white : widget.color,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: InkWell(
              onTap: () => _showAppointmentBooking(context, widget.color),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      widget.color,
                      widget.color.withOpacity(0.85),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      size: 22,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Book Your Appointment',
                      style: AppTextStyles.sf(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAppointmentBooking(BuildContext context, Color color) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) =>
          AppointmentBookingSheet(week: widget.week, color: color),
    );
  }

  List<String> _splitSentences(String text) {
    return text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }
}

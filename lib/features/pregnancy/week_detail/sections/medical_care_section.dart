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
  @override
  Widget build(BuildContext context) {
    final points = _splitSentences(widget.text);
    return SectionCard(
      title: 'Medical Care',
      color: widget.color,
      emoji: '🏥',
      pattern: PatternType.burst,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...points.map((p) {
            final reminderOn = widget.checkedItems['reminder::$p'] == true;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: widget.color.withValues(alpha: 0.15)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 7),
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: widget.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      p,
                      style: AppTextStyles.sf(
                        fontSize: 14.5,
                        color: BloomColors.textDark,
                        height: 1.55,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => setState(() {
                      widget.checkedItems['reminder::$p'] = !reminderOn;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          duration: const Duration(milliseconds: 1400),
                          content: Text(
                            !reminderOn
                                ? 'Reminder set 🔔'
                                : 'Reminder removed',
                          ),
                        ),
                      );
                    }),
                    borderRadius: BorderRadius.circular(20),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: reminderOn
                            ? widget.color
                            : widget.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            reminderOn
                                ? Icons.notifications_active
                                : Icons.notifications_none,
                            size: 14,
                            color: reminderOn ? Colors.white : widget.color,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            reminderOn ? 'Set' : 'Remind',
                            style: AppTextStyles.sf(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: reminderOn ? Colors.white : widget.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: InkWell(
              onTap: () => _showAppointmentBooking(context, widget.color),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      widget.color,
                      widget.color.withValues(alpha: 0.75),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      size: 17,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Book Your Appointment',
                      style: AppTextStyles.sf(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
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

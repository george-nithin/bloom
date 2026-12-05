import 'package:flutter/material.dart';

import '../../../../theme/bloom_theme.dart';

import '../theme/week_detail_theme.dart';

class TherapyBookingSheet extends StatefulWidget {
  final int week;
  const TherapyBookingSheet({required this.week});
  @override
  State<TherapyBookingSheet> createState() => _TherapyBookingSheetState();
}

class _TherapyBookingSheetState extends State<TherapyBookingSheet> {
  int? _selectedMood;
  bool _confirmed = false;
  static const _moodIcons = [
    Icons.sentiment_very_satisfied_rounded,
    Icons.sentiment_neutral_rounded,
    Icons.psychology_alt_rounded,
    Icons.sentiment_dissatisfied_rounded,
    Icons.mood_bad_rounded,
  ];
  static const _moodLabels = ['Good', 'Okay', 'Anxious', 'Sad', 'Frustrated'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          if (!_confirmed) ...[
            Text(
              "What's bothering you today?",
              style: AppTextStyles.sf(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'This helps us match you with the right therapist',
              style: AppTextStyles.sf(
                fontSize: 13,
                color: BloomColors.textMuted,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_moodIcons.length, (i) {
                final selected = _selectedMood == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedMood = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 6,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFFE85D75).withValues(alpha: 0.15)
                          : Colors.grey.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected
                            ? const Color(0xFFE85D75)
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _moodIcons[i],
                          size: 26,
                          color: selected
                              ? const Color(0xFFE85D75)
                              : BloomColors.textMuted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _moodLabels[i],
                          style: AppTextStyles.sf(
                            fontSize: 10,
                            color: BloomColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => setState(() => _confirmed = true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE85D75),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Book Your Session',
                  style: AppTextStyles.sf(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ] else ...[
            const Center(
              child: Icon(
                Icons.celebration_rounded,
                size: 48,
                color: BloomColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "You're all set!",
              textAlign: TextAlign.center,
              style: AppTextStyles.sf(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "A therapist will reach out within 24 hours to schedule your\nWeek ${widget.week} check-in.",
              textAlign: TextAlign.center,
              style: AppTextStyles.sf(
                fontSize: 13,
                color: BloomColors.textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Done',
                  style: AppTextStyles.sf(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class AppointmentBookingSheet extends StatefulWidget {
  final int week;
  final Color color;
  const AppointmentBookingSheet({required this.week, required this.color});
  @override
  State<AppointmentBookingSheet> createState() =>
      _AppointmentBookingSheetState();
}

class _AppointmentBookingSheetState extends State<AppointmentBookingSheet> {
  int? _selectedDay;
  int? _selectedSlot;
  bool _confirmed = false;
  static const _slots = ['9:00 AM', '11:30 AM', '2:00 PM', '4:30 PM'];

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    final now = DateTime.now();
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          if (!_confirmed) ...[
            Text(
              'Book Your Appointment',
              style: AppTextStyles.sf(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Week ${widget.week} prenatal check-in',
              style: AppTextStyles.sf(
                fontSize: 13,
                color: BloomColors.textMuted,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Choose a day',
              style: AppTextStyles.sf(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 68,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 7,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final day = now.add(Duration(days: i));
                  final selected = _selectedDay == i;
                  const weekday = [
                    'Mon',
                    'Tue',
                    'Wed',
                    'Thu',
                    'Fri',
                    'Sat',
                    'Sun',
                  ];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedDay = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 52,
                      decoration: BoxDecoration(
                        color: selected ? color : color.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            weekday[day.weekday - 1],
                            style: AppTextStyles.sf(
                              fontSize: 11,
                              color: selected
                                  ? Colors.white70
                                  : BloomColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${day.day}',
                            style: AppTextStyles.sf(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: selected
                                  ? Colors.white
                                  : BloomColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Choose a time',
              style: AppTextStyles.sf(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(_slots.length, (i) {
                final selected = _selectedSlot == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedSlot = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? color : color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _slots[i],
                      style: AppTextStyles.sf(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : BloomColors.textDark,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_selectedDay != null && _selectedSlot != null)
                    ? () => setState(() => _confirmed = true)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Confirm Appointment',
                  style: AppTextStyles.sf(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ] else ...[
            const Center(
              child: Icon(
                Icons.check_circle_rounded,
                size: 48,
                color: Color(0xFF56A86B),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Appointment booked!',
              textAlign: TextAlign.center,
              style: AppTextStyles.sf(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "We'll send you a reminder before your visit.",
              textAlign: TextAlign.center,
              style: AppTextStyles.sf(
                fontSize: 13,
                color: BloomColors.textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Done',
                  style: AppTextStyles.sf(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

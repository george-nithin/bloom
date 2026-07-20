import 'package:flutter/material.dart';

import '../../../../theme/bloom_theme.dart';

import '../theme/week_detail_theme.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';
import '../components/internal_components.dart';
import '../widgets/week_detail_sheets.dart';


class MentalHealthSection extends StatelessWidget {
  final String text;
  final int week;
  const MentalHealthSection({Key? key, required this.text, required this.week})
    : super(key: key);
  @override
  Widget build(BuildContext context) {
    const color = Color(0xFFE85D75);
    return SectionCard(
      title: 'Mental Health',
      color: color,
      emoji: '🧠',
      pattern: PatternType.wave,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 36,
            width: double.infinity,
            child: CustomPaint(painter: MoodWavePainter(color)),
          ),
          const SizedBox(height: 12),
          Text(
            text,
            style: AppTextStyles.sf(
              fontSize: 15,
              color: BloomColors.textDark,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 16),
          TherapyBookingCard(onBook: () => _showTherapyBooking(context)),
        ],
      ),
    );
  }

  void _showTherapyBooking(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => TherapyBookingSheet(week: week),
    );
  }
}

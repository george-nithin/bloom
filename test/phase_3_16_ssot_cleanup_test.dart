import 'package:bloom/features/partner/screens/partner_cycle_timeline.dart';
import 'package:bloom/models/partner_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Phase 3.16 F — PartnerCalendarEngine SSOT Alignment', () {
    test('UI1.1 PartnerCalendarEngine delegates to ReproductiveHealthEngine (32-day cycle Day-18 ovulation & pregnancy mode)', () {
      final today = DateTime(2026, 11, 1); // Day 1 of 32-day cycle
      const data = PartnerData(
        name: 'Maya',
        cyclePhase: 'Menstrual',
        cycleDay: 1,
        cycleLength: 32,
      );

      // Day 1 -> period
      expect(PartnerCalendarEngine.cycleDayForDate(today, data, todayRef: today), 1);
      expect(PartnerCalendarEngine.phaseForDate(today, data, todayRef: today), 'period');

      // Day 18 (Nov 18) -> SSOT ovulation on a 32-day cycle (32 - 14 = 18)
      final day18 = DateTime(2026, 11, 18);
      expect(PartnerCalendarEngine.cycleDayForDate(day18, data, todayRef: today), 18);
      expect(PartnerCalendarEngine.phaseForDate(day18, data, todayRef: today), 'ovulation');

      // Pregnancy mode -> always 'pregnancy'
      const pregData = PartnerData(
        name: 'Maya',
        cyclePhase: 'Pregnancy',
        cycleDay: 0,
        isPregnant: true,
        pregnancyWeek: 15,
      );
      expect(PartnerCalendarEngine.phaseForDate(day18, pregData, todayRef: today), 'pregnancy');
    });
  });
}

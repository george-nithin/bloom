import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/doctors/services/appointment_service.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Architecture & State Management Audit Tests', () {
    test('SafeChangeNotifier prevents post-dispose notifyListeners crashes across all controllers', () {
      final cycle = CycleState();
      final yoga = YogaState();
      final pregnancy = PregnancyState();
      final partner = PartnerState();
      final journal = JournalState();
      final assessment = AssessmentState();
      final appointments = AppointmentService();

      cycle.dispose();
      yoga.dispose();
      pregnancy.dispose();
      partner.dispose();
      journal.dispose();
      assessment.dispose();
      appointments.dispose();

      // None of these should throw "used after being disposed"
      expect(() => cycle.notifyListeners(), returnsNormally);
      expect(() => yoga.notifyListeners(), returnsNormally);
      expect(() => pregnancy.notifyListeners(), returnsNormally);
      expect(() => partner.notifyListeners(), returnsNormally);
      expect(() => journal.notifyListeners(), returnsNormally);
      expect(() => assessment.notifyListeners(), returnsNormally);
      expect(() => appointments.notifyListeners(), returnsNormally);
    });

    test('BloomState.addOrUpdateCycle emits exactly 1 notification instead of 7-step cascade', () async {
      SharedPreferences.setMockInitialValues({});
      final cycleState = CycleState();
      final bloomState = BloomState();
      bloomState.attachControllers(
        yoga: YogaState(),
        cycle: cycleState,
        pregnancy: PregnancyState(),
        partner: PartnerState(),
        journal: JournalState(),
        assessment: AssessmentState(),
      );

      // Wait for initial load to settle
      await Future.delayed(const Duration(milliseconds: 100));

      int bloomNotifications = 0;
      int cycleNotifications = 0;
      bloomState.addListener(() => bloomNotifications++);
      cycleState.addListener(() => cycleNotifications++);

      bloomState.addOrUpdateCycle(Cycle(
        id: 'c-batch',
        startDate: '2026-11-01',
        endDate: '2026-11-05', // 5 period days
        periodLength: 5,
        createdAt: DateTime.now().toIso8601String(),
      ));

      expect(bloomNotifications, 1);
      expect(cycleNotifications, 1);
      expect(cycleState.dailyLogs.length, 5);
      bloomState.dispose();
    });

    test('Re-attaching controllers does not duplicate listeners and dispose detaches cleanly', () async {
      SharedPreferences.setMockInitialValues({});
      final cycleState = CycleState();
      final partnerState = PartnerState();
      final bloomState = BloomState();

      final yoga = YogaState();
      final pregnancy = PregnancyState();
      final journal = JournalState();
      final assessment = AssessmentState();

      // Attach twice to verify idempotency
      bloomState.attachControllers(
        yoga: yoga,
        cycle: cycleState,
        pregnancy: pregnancy,
        partner: partnerState,
        journal: journal,
        assessment: assessment,
      );
      bloomState.attachControllers(
        yoga: yoga,
        cycle: cycleState,
        pregnancy: pregnancy,
        partner: partnerState,
        journal: journal,
        assessment: assessment,
      );

      await Future.delayed(const Duration(milliseconds: 100));

      int notifications = 0;
      bloomState.addListener(() => notifications++);
      cycleState.updatePeriodLength(6);
      expect(notifications, 1);

      // Disposing BloomState should detach listeners from CycleState cleanly
      bloomState.dispose();
      expect(() => cycleState.updatePeriodLength(5), returnsNormally);
      expect(notifications, 1);
    });
  });
}

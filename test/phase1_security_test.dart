import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/lab_report.dart';
import 'package:bloom/models/partner_model.dart';
import 'package:bloom/models/subscription_plan.dart';
import 'package:bloom/services/ai_bestie_service.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 1 Security & Privacy Lock-Down', () {
    test('C3: AIBestieService fails safely when NVIDIA_API_KEY is not injected', () async {
      final reply = await AIBestieService.sendMessage([
        ChatMessage(role: 'user', content: 'Hello'),
      ]);
      expect(reply, contains("isn't configured"));
    });

    test('C6: generatePartnerCode produces high-entropy non-linear 6-char codes', () async {
      SharedPreferences.setMockInitialValues({});
      final bloomState = BloomState();
      bloomState.attachControllers(
        yoga: YogaState(),
        cycle: CycleState(),
        pregnancy: PregnancyState(),
        partner: PartnerState(),
        journal: JournalState(),
        assessment: AssessmentState(),
      );

      const allowed = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
      final codes = <String>{};
      bool hasNonLinearStep = false;

      for (int i = 0; i < 10; i++) {
        final code = await bloomState.generatePartnerCode();
        expect(code.length, 6);
        for (int j = 0; j < code.length; j++) {
          expect(allowed.contains(code[j]), isTrue);
        }
        // Old weak formula always had (idx[1] - idx[0]) % 32 == 7
        final idx0 = allowed.indexOf(code[0]);
        final idx1 = allowed.indexOf(code[1]);
        if ((idx1 - idx0 + allowed.length) % allowed.length != 7) {
          hasNonLinearStep = true;
        }
        codes.add(code);
      }

      expect(codes.length, greaterThan(1));
      expect(hasNonLinearStep, isTrue);
    });

    test('C7: signOut wipes all user-scoped controllers, in-memory state, and SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({
        'bloom_v2': '{"name":"Alice"}',
        'onboarding_completed_device': true,
        'labReports': '[]',
        'assessmentHistory': '{}',
        'doctor_appointments': '[{"id":"1"}]',
        'bloom_hydration_settings': '{"dailyGoalMl":2500}',
        'bloom_hydration_daily_2026-10-01': '{"date":"2026-10-01T00:00:00.000","intakeMl":1000,"goalMl":2500}',
      });

      final cycleState = CycleState();
      final pregnancyState = PregnancyState();
      final partnerState = PartnerState();
      final journalState = JournalState();
      final assessmentState = AssessmentState();
      final yogaState = YogaState();

      final bloomState = BloomState();
      bloomState.attachControllers(
        yoga: yogaState,
        cycle: cycleState,
        pregnancy: pregnancyState,
        partner: partnerState,
        journal: journalState,
        assessment: assessmentState,
      );

      // Populate sensitive user data
      bloomState.addOrUpdateCycle(Cycle(
        id: 'c1',
        startDate: '2026-11-01',
        endDate: '2026-11-05',
        periodLength: 5,
        createdAt: DateTime.now().toIso8601String(),
      ));
      await bloomState.purchasePlan(BloomPlanTier.premium, isYearly: true);
      bloomState.addLabReport(LabReport(
        id: 'r1',
        fileName: 'blood.pdf',
        reportDate: DateTime.now(),
        title: 'Hormone Panel',
        overallScore: 80,
        overallStatus: 'Normal',
        biomarkers: const [],
        keyFindings: const [],
        dietRecommendations: const [],
        supplementRecommendations: const [],
        lifestyleRecommendations: const [],
        questionsForDoctor: const [],
        rawExtractedText: 'sensitive text',
        createdAt: DateTime.now(),
      ));
      await pregnancyState.updatePregnancyState(true, DateTime(2026, 9, 1));
      partnerState.setPartnerConnection(const PartnerConnection(
        status: PartnerStatus.connected,
        partnerName: 'Alex',
        partnerCode: 'ABC123',
      ));

      expect(bloomState.cycles, isNotEmpty);
      expect(bloomState.labReports, isNotEmpty);
      expect(bloomState.activeSubscription, isNotNull);
      expect(pregnancyState.isPregnant, isTrue);
      expect(partnerState.hasPartner, isTrue);

      // Perform signOut
      await bloomState.signOut();

      // Verify all in-memory state is wiped
      expect(bloomState.cycles, isEmpty);
      expect(bloomState.labReports, isEmpty);
      expect(bloomState.assessmentHistory, isEmpty);
      expect(bloomState.activeSubscription, isNull);
      expect(bloomState.hasCompletedOnboarding, isFalse);
      expect(pregnancyState.isPregnant, isFalse);
      expect(partnerState.hasPartner, isFalse);
      expect(partnerState.partner.partnerName, isNull);

      // Verify all user-scoped SharedPreferences keys are removed
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('bloom_v2'), isFalse);
      expect(prefs.containsKey('onboarding_completed_device'), isFalse);
      expect(prefs.containsKey('labReports'), isFalse);
      expect(prefs.containsKey('assessmentHistory'), isFalse);
      expect(prefs.containsKey('doctor_appointments'), isFalse);
      expect(prefs.containsKey('bloom_hydration_settings'), isFalse);
      expect(prefs.containsKey('bloom_hydration_daily_2026-10-01'), isFalse);
    });
  });
}

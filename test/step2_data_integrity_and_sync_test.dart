import 'dart:convert';
import 'package:bloom/services/local_encryption_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/assessments/models/assessment_result.dart';
import 'package:bloom/models/partner_model.dart';
import 'package:bloom/models/wellness_profile.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  ({
    BloomState bloom,
    CycleState cycle,
    PregnancyState pregnancy,
    JournalState journal,
    PartnerState partner,
    YogaState yoga,
    AssessmentState assessment,
  }) buildWiredState() {
    final bloom = BloomState();
    final cycle = CycleState();
    final pregnancy = PregnancyState();
    final journal = JournalState();
    final partner = PartnerState();
    final yoga = YogaState();
    final assessment = AssessmentState();
    bloom.attachControllers(
      cycle: cycle,
      pregnancy: pregnancy,
      journal: journal,
      partner: partner,
      yoga: yoga,
      assessment: assessment,
    );
    return (
      bloom: bloom,
      cycle: cycle,
      pregnancy: pregnancy,
      journal: journal,
      partner: partner,
      yoga: yoga,
      assessment: assessment,
    );
  }

  group('Step 2: Data Integrity & State Synchronization', () {
    test('1. Updating partner nickname stores partner-specific state and never overwrites user profile name', () async {
      final s = buildWiredState();
      s.bloom.setName('Elena');
      s.partner.syncFromBloomState(
        s.bloom,
        const PartnerConnection(status: PartnerStatus.connected, partnerName: 'OldName'),
        false,
        'OldName',
        const {},
      );

      await s.partner.updatePartnerNickname('Sammy');

      expect(s.bloom.name, 'Elena');
      expect(s.partner.partnerNickname, 'Sammy');
      expect(s.bloom.partner.partnerName, 'Sammy');

      // Verify local persistence preserves user name and partner nickname independently
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final prefs = await SharedPreferences.getInstance();
      final decrypted = await LocalEncryptionService.decrypt(prefs.getString('bloom_v2')!, prefs);
      final decoded = jsonDecode(decrypted!) as Map<String, dynamic>;
      expect(decoded['name'], 'Elena');
      expect(decoded['partnerNickname'], 'Sammy');
      expect((decoded['partner'] as Map)['partnerName'], 'Sammy');
    });

    test('2. Repeated profile synchronization preserves original joined_date and omits it when unresolved', () {
      final s = buildWiredState();

      // Simulate cloud restoration of an existing user who joined in 2024
      s.bloom.applyCloudProfileSnapshot({
        'name': 'Priya',
        'joined_date': '2024-03-15',
      });
      expect(s.bloom.joinedDate, '2024-03-15');

      // Repeated profile sync payloads must keep the exact original joined_date
      final payload1 = s.bloom.buildProfileSyncPayload(
        'user-1',
        email: 'priya@example.com',
        resolvedJoinedDate: s.bloom.joinedDate,
      );
      final payload2 = s.bloom.buildProfileSyncPayload(
        'user-1',
        email: 'priya@example.com',
        resolvedJoinedDate: s.bloom.joinedDate,
      );
      expect(payload1['joined_date'], '2024-03-15');
      expect(payload2['joined_date'], '2024-03-15');

      // Verify no accidental camelCase columns leak into Supabase payload
      expect(payload1.containsKey('totalXp'), isFalse);
      expect(payload1.containsKey('unlockedAchievements'), isFalse);
      expect(payload1.containsKey('achievementProgress'), isFalse);

      // When joined_date could not be pre-checked (e.g. offline/error), omit it
      final payloadWithoutJoined = s.bloom.buildProfileSyncPayload(
        'user-1',
        email: 'priya@example.com',
        resolvedJoinedDate: null,
      );
      expect(payloadWithoutJoined.containsKey('joined_date'), isFalse);
    });

    test('3. wellness_profile survives save, cloud restoration (Map & legacy JSON string), and ignores null/malformed payloads', () async {
      final s = buildWiredState();
      await s.bloom.saveWellnessTopicAnswer(WellnessTopicId.sleepQuality, ['Light or interrupted']);
      await s.bloom.saveWellnessTopicAnswer(WellnessTopicId.nutritionFocus, ['Iron & energy foods']);
      final savedJson = s.bloom.wellnessProfile.toJson();

      // Restore into a fresh BloomState from a cloud Map payload
      final restored = BloomState();
      restored.applyCloudProfileSnapshot({
        'name': 'Maya',
        'wellness_profile': savedJson,
      });
      expect(restored.wellnessProfile.sleepQuality, 'Light or interrupted');
      expect(restored.wellnessProfile.nutritionFocus, contains('Iron & energy foods'));

      // Restore from an older-format JSON string payload
      final restoredFromStr = BloomState();
      restoredFromStr.applyCloudProfileSnapshot({
        'name': 'Maya',
        'wellness_profile': jsonEncode(savedJson),
      });
      expect(restoredFromStr.wellnessProfile.sleepQuality, 'Light or interrupted');

      // Null or malformed cloud payloads must NOT overwrite valid local data
      restored.applyCloudProfileSnapshot({'wellness_profile': null});
      expect(restored.wellnessProfile.sleepQuality, 'Light or interrupted');

      restored.applyCloudProfileSnapshot({'wellness_profile': '{not-valid-json'});
      expect(restored.wellnessProfile.sleepQuality, 'Light or interrupted');
    });

    test('4. Confirmed EDD and confirmation metadata restore into PregnancyState even when pregnancy_outcomes is empty', () {
      final s = buildWiredState();
      expect(s.pregnancy.pregnancyOutcomes, isEmpty);

      final lmp = DateTime.utc(2026, 2, 1);
      final confirmedEdd = DateTime.utc(2026, 11, 12);
      final confirmedAt = DateTime.utc(2026, 3, 20);

      s.bloom.applyCloudProfileSnapshot({
        'is_pregnant': true,
        'pregnancy_start_date': lmp.toIso8601String(),
        'estimated_due_date': confirmedEdd.toIso8601String(),
        'is_due_date_confirmed': true,
        'pregnancy_confirmation_date': confirmedAt.toIso8601String(),
        'pregnancy_confirmation_method': 'ultrasound',
        'updated_at': DateTime.utc(2026, 4, 1).toIso8601String(),
      });

      expect(s.bloom.isPregnant, isTrue);
      expect(s.bloom.estimatedDueDate, confirmedEdd);
      expect(s.bloom.isDueDateConfirmed, isTrue);
      expect(s.bloom.pregnancyConfirmationDate, confirmedAt);
      expect(s.bloom.pregnancyConfirmationMethod, 'ultrasound');

      // PregnancyState MUST receive all EDD & confirmation fields even with 0 outcomes
      expect(s.pregnancy.isPregnant, isTrue);
      expect(s.pregnancy.estimatedDueDate, confirmedEdd);
      expect(s.pregnancy.isDueDateConfirmed, isTrue);
      expect(s.pregnancy.pregnancyConfirmationDate, confirmedAt);
      expect(s.pregnancy.pregnancyConfirmationMethod, 'ultrasound');
      expect(s.pregnancy.pregnancyOutcomes, isEmpty);
    });

    test('5. AssessmentState.saveAssessmentResult updates authoritative state and survives local reload', () async {
      final s = buildWiredState();
      final result = AssessmentResult(
        id: 'res-pcos-1',
        assessmentId: 'pcos',
        completedAt: DateTime.utc(2026, 12, 1),
        totalScore: 14,
        maxScore: 20,
        normalizedScore: 70,
        resultLevel: 4,
        summary: 'Elevated indicators',
        doctorRecommendation: 'Consult OB/GYN',
        disclaimer: 'Informational only',
        answers: const [
          AssessmentAnswerRecord(
            questionId: 'q1',
            question: 'Irregular cycles?',
            answer: 'Yes',
            score: 3,
            severity: 'High',
          ),
        ],
      );

      await s.assessment.saveAssessmentResult(result);

      // Authoritative state on both AssessmentState and BloomState must match
      expect(s.assessment.assessmentHistory['pcos']?.length, 1);
      expect(s.bloom.assessmentHistory['pcos']?.first.id, 'res-pcos-1');

      // Serialized bloom_v2 must contain the newly saved assessment result
      final prefs = await SharedPreferences.getInstance();
      final decrypted = await LocalEncryptionService.decrypt(prefs.getString('bloom_v2')!, prefs);
      final decoded = jsonDecode(decrypted!) as Map<String, dynamic>;
      final savedHistory = decoded['assessmentHistory'] as Map<String, dynamic>;
      expect((savedHistory['pcos'] as List).length, 1);
      expect(((savedHistory['pcos'] as List).first as Map)['id'], 'res-pcos-1');

      // Reloading a fresh BloomState + AssessmentState must restore it
      final reloaded = buildWiredState();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(reloaded.bloom.assessmentHistory['pcos']?.first.id, 'res-pcos-1');
      expect(reloaded.assessment.assessmentHistory['pcos']?.first.id, 'res-pcos-1');
    });

    test('6. JournalState.updateJournalTheme survives local persistence, Supabase payload serialization, and cloud restoration', () async {
      final s = buildWiredState();
      s.journal.updateJournalTheme('midnight_botanical', 'assets/bg/botanical.png');

      expect(s.journal.journalThemeId, 'midnight_botanical');
      expect(s.journal.journalBgImage, 'assets/bg/botanical.png');
      expect(s.bloom.journalThemeId, 'midnight_botanical');
      expect(s.bloom.journalBgImage, 'assets/bg/botanical.png');

      // Supabase sync payload must include the latest theme
      final payload = s.bloom.buildProfileSyncPayload('user-1');
      expect(payload['journal_theme_id'], 'midnight_botanical');
      expect(payload['journal_bg_image'], 'assets/bg/botanical.png');

      // Local SharedPreferences persistence must reflect the latest theme
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final prefs = await SharedPreferences.getInstance();
      final decrypted = await LocalEncryptionService.decrypt(prefs.getString('bloom_v2')!, prefs);
      final decoded = jsonDecode(decrypted!) as Map<String, dynamic>;
      expect(decoded['journalThemeId'], 'midnight_botanical');
      expect(decoded['journalBgImage'], 'assets/bg/botanical.png');

      // Reload into fresh state
      final reloaded = buildWiredState();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(reloaded.bloom.journalThemeId, 'midnight_botanical');
      expect(reloaded.journal.journalThemeId, 'midnight_botanical');
      expect(reloaded.journal.journalBgImage, 'assets/bg/botanical.png');

      // Cloud restoration must update both BloomState and JournalState
      reloaded.bloom.applyCloudProfileSnapshot({
        'journal_theme_id': 'lavender_mist',
        'journal_bg_image': null,
      });
      expect(reloaded.bloom.journalThemeId, 'lavender_mist');
      expect(reloaded.bloom.journalBgImage, isNull);
      expect(reloaded.journal.journalThemeId, 'lavender_mist');
      expect(reloaded.journal.journalBgImage, isNull);
    });

    test('7. Account switching clears profile, joined_date, wellness, assessment, and journal state cleanly', () async {
      final s = buildWiredState();
      s.bloom.isolateCacheForUser('user-a');
      s.bloom.applyCloudProfileSnapshot({
        'name': 'User A',
        'joined_date': '2024-01-10',
        'wellness_profile': const WellnessProfile(
          sleepQuality: 'Usually under 6 hours',
        ).toJson(),
        'journal_theme_id': 'rose_gold',
        'journal_bg_image': 'assets/bg/rose.png',
      });
      await s.assessment.saveAssessmentResult(
        AssessmentResult(
          id: 'res-a',
          assessmentId: 'pms',
          completedAt: DateTime.utc(2026, 12, 1),
          totalScore: 8,
          maxScore: 20,
          normalizedScore: 40,
          resultLevel: 2,
          summary: 'Mild',
          doctorRecommendation: 'Monitor',
          disclaimer: 'Info',
          answers: const [],
        ),
      );

      expect(s.bloom.name, 'User A');
      expect(s.bloom.joinedDate, '2024-01-10');
      expect(s.bloom.wellnessProfile.sleepQuality, 'Usually under 6 hours');
      expect(s.bloom.assessmentHistory['pms']?.length, 1);
      expect(s.journal.journalThemeId, 'rose_gold');

      // Switch to User B
      s.bloom.isolateCacheForUser('user-b');

      expect(s.bloom.name, isEmpty);
      expect(s.bloom.joinedDate, isNull);
      expect(s.bloom.wellnessProfile.isEmpty, isTrue);
      expect(s.bloom.assessmentHistory, isEmpty);
      expect(s.assessment.assessmentHistory, isEmpty);
      expect(s.bloom.journalThemeId, 'coquette');
      expect(s.bloom.journalBgImage, isNull);
      expect(s.journal.journalThemeId, 'coquette');
      expect(s.journal.journalBgImage, isNull);
    });
  });
}

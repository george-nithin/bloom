import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/features/notifications/act_notifications.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/pregnancy_outcome.dart';
import 'package:bloom/services/push_notification_service.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

BloomState _makeState({required Clock clock}) {
  SharedPreferences.setMockInitialValues({});
  final bloom = BloomState();
  bloom.setReproductiveClockForTesting(clock);
  bloom.attachControllers(
    yoga: YogaState(),
    cycle: CycleState(),
    pregnancy: PregnancyState(),
    partner: PartnerState(),
    journal: JournalState(),
    assessment: AssessmentState(),
  );
  return bloom;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 3.16 C1 & C2 — Notification Feed & Lifecycle Safety', () {
    test('C1.1 Normal cycle emits exactly ONE daily log reminder (no duplicate Daily check-in)', () {
      final bloom = _makeState(clock: FixedClock.onDate(2026, 11, 15));
      addTearDown(bloom.dispose);

      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655443101',
          startDate: '2026-10-29',
          endDate: '2026-11-02',
          periodLength: 5,
          createdAt: '2026-10-29T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 11, 15),
      );

      final feed = NotificationFeedBuilder.buildAll(bloom);
      final dailyPrompts = feed.where(
        (n) =>
            n.title.toLowerCase().contains('daily log') ||
            n.title.toLowerCase().contains('daily check-in'),
      );
      expect(dailyPrompts.length, 1);
    });

    test('C1.2 Pregnancy and pre-first-period postpartum emit no flow or cycle-prediction copy', () async {
      final bloom = _makeState(clock: FixedClock.onDate(2026, 12, 12));
      addTearDown(bloom.dispose);

      await bloom.startPregnancy(
        startDate: DateTime.utc(2026, 8, 29),
        confirmationDate: DateTime.utc(2026, 10, 5),
        estimatedDueDate: DateTime.utc(2027, 6, 12),
        isDueDateConfirmed: true,
        confirmationMethod: 'Ultrasound',
      );

      final pregFeed = NotificationFeedBuilder.buildAll(bloom);
      for (final item in pregFeed) {
        final combined = '${item.title} ${item.body}'.toLowerCase();
        expect(combined.contains('flow'), isFalse, reason: 'Pregnancy copy leaked flow: $combined');
        expect(combined.contains('cycle prediction'), isFalse, reason: 'Pregnancy copy leaked cycle prediction: $combined');
        expect(combined.contains('keep your predictions'), isFalse, reason: 'Pregnancy copy leaked predictions: $combined');
      }

      // Transition to postpartum before first period
      await bloom.endPregnancy(
        PregnancyOutcome(
          startDate: DateTime.utc(2026, 8, 29),
          endDate: DateTime.utc(2027, 6, 10),
          gestationalAgeAtEnd: 39,
          actualOutcome: 'Birth',
          userSelectedReason: 'Gave birth',
          postpartumJourneyStarted: true,
        ),
      );
      bloom.setReproductiveClockForTesting(FixedClock.onDate(2027, 7, 1));
      final ppFeed = NotificationFeedBuilder.buildAll(bloom);
      for (final item in ppFeed) {
        final combined = '${item.title} ${item.body}'.toLowerCase();
        expect(combined.contains('flow'), isFalse, reason: 'Postpartum copy leaked flow: $combined');
        expect(combined.contains('cycle prediction'), isFalse, reason: 'Postpartum copy leaked cycle prediction: $combined');
        expect(combined.contains('keep your predictions'), isFalse, reason: 'Postpartum copy leaked predictions: $combined');
      }
    });

    test('C1.3 Explicit now override is respected when building SSOT snapshot in NotificationFeedBuilder', () {
      // Clock is Nov 10, but we pass now = Nov 26 (exact predicted next period start for 28d cycle starting Oct 29)
      final bloom = _makeState(clock: FixedClock.onDate(2026, 11, 10));
      addTearDown(bloom.dispose);

      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655443102',
          startDate: '2026-10-01',
          endDate: '2026-10-05',
          periodLength: 5,
          createdAt: '2026-10-01T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 11, 26),
      );
      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655443103',
          startDate: '2026-10-29',
          endDate: '2026-11-02',
          periodLength: 5,
          createdAt: '2026-10-29T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 11, 26),
      );

      final feed = NotificationFeedBuilder.buildAll(
        bloom,
        now: DateTime(2026, 11, 26),
      );
      expect(
        feed.any((n) => n.title.contains('Period Expected Today')),
        isTrue,
      );
    });

    test('C2.1 PushNotificationService cancels obsolete timers on reschedule, pregnancy activation, and notificationsEnabled=false', () async {
      final bloom = _makeState(clock: FixedClock.onDate(2026, 11, 26));
      addTearDown(bloom.dispose);
      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655443104',
          startDate: '2026-10-29',
          endDate: '2026-11-02',
          periodLength: 5,
          createdAt: '2026-10-29T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 11, 26),
      );

      final cancelledIds = <int>[];
      final service = PushNotificationService(
        GlobalKey<NavigatorState>(),
        bloom,
        nowProvider: () => DateTime(2026, 11, 26, 7, 0), // before 8:00 AM morning & 8:00 PM evening reminders
        onShowLocalNotification: ({required id, required title, required body, payload}) async {},
        onCancelLocalNotification: (id) async {
          cancelledIds.add(id);
        },
      );
      addTearDown(service.dispose);

      // 1. Initial schedule creates tracked timers (Period Expected Today + Daily Log Reminder + Away)
      await service.generateLocalReminders();
      final initialCount = service.activeScheduledTimerCount;
      expect(initialCount, greaterThan(0));
      final firstIds = Set<int>.from(service.scheduledSmartNotificationIds);

      // 2. Repeated generation cancels prior IDs and never duplicates timers
      await service.generateLocalReminders();
      expect(cancelledIds, containsAll(firstIds));
      expect(service.activeScheduledTimerCount, initialCount);

      // 3. Activating pregnancy cancels obsolete period timers and reschedules pregnancy-safe logging only
      final fpBeforePreg = service.buildReminderFingerprint();
      await bloom.startPregnancy(
        startDate: DateTime.utc(2026, 10, 29),
        confirmationDate: DateTime.utc(2026, 11, 26),
        estimatedDueDate: DateTime.utc(2027, 8, 5),
        isDueDateConfirmed: true,
        confirmationMethod: 'Ultrasound',
      );
      expect(service.buildReminderFingerprint(), isNot(fpBeforePreg));
      await service.generateLocalReminders();
      expect(service.activeScheduledTimerCount, lessThan(initialCount));

      // 4. Disabling notifications cancels all timers and leaves 0 active
      await bloom.updateNotificationsEnabled(false);
      await service.generateLocalReminders();
      expect(service.activeScheduledTimerCount, 0);
      expect(service.scheduledSmartNotificationIds, isEmpty);
    });
  });
}

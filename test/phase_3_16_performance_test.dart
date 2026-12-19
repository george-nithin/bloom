import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/features/cycle/cycle_repository.dart';
import 'package:bloom/features/notifications/act_notifications.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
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

  group('Phase 3.16 E1, E2 & S5 — Measured UI Performance & Date-Aware Caching', () {
    testWidgets('E2.1 NotificationsScreen memoizes feed across filter switches and invalidates on reproductive revision change', (WidgetTester tester) async {
      final bloom = _makeState(clock: FixedClock.onDate(2026, 11, 15));
      addTearDown(bloom.dispose);
      final partner = PartnerState();
      addTearDown(partner.dispose);

      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655445101',
          startDate: '2026-10-29',
          endDate: '2026-11-02',
          periodLength: 5,
          createdAt: '2026-10-29T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 11, 15),
      );

      NotificationFeedBuilder.debugFeedBuildCount = 0;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<BloomState>.value(value: bloom),
            ChangeNotifierProvider<PartnerState>.value(value: partner),
          ],
          child: const MaterialApp(home: NotificationsScreen()),
        ),
      );
      await tester.pump();

      expect(NotificationFeedBuilder.debugFeedBuildCount, 1);

      // Tap filter tabs repeatedly -> ZERO extra feed rebuilds!
      for (final label in ['Cycle', 'Reminders', 'Partner', 'All']) {
        final finder = find.text(label);
        if (finder.evaluate().isNotEmpty) {
          await tester.tap(finder.first);
          await tester.pump();
        }
      }
      expect(NotificationFeedBuilder.debugFeedBuildCount, 1);

      // Mutate reproductive state -> immediately invalidates and rebuilds feed (count == 2)
      bloom.setTryingToConceive(true);
      await tester.pump();
      expect(NotificationFeedBuilder.debugFeedBuildCount, 2);
    });

    test('S5.1 CycleRepository.intelligenceService caches by (revision, date) and invalidates on midnight rollover', () {
      final bloom = _makeState(clock: FixedClock.onDate(2026, 11, 15));
      addTearDown(bloom.dispose);
      final repo = CycleRepository(bloom);
      addTearDown(repo.dispose);

      final first = repo.intelligenceService;
      final second = repo.intelligenceService;
      expect(identical(first, second), isTrue);

      // Roll clock past midnight without changing revision
      bloom.setReproductiveClockForTesting(FixedClock.onDate(2026, 11, 16));
      final third = repo.intelligenceService;
      expect(identical(first, third), isFalse);
      expect(third.snapshot.referenceDate, const CalendarDate(2026, 11, 16));
    });
  });
}

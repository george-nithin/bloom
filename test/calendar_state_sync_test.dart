import 'package:flutter_test/flutter_test.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/yoga_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/features/cycle/cycle_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Calendar State & Reactive Synchronization', () {
    late BloomState bloomState;
    late CycleState cycleState;
    final formatter = DateFormat('yyyy-MM-dd');

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      bloomState = BloomState();
      cycleState = CycleState();

      bloomState.attachControllers(
        yoga: YogaState(),
        cycle: cycleState,
        pregnancy: PregnancyState(),
        partner: PartnerState(),
        journal: JournalState(),
        assessment: AssessmentState(),
      );
    });

    test('Initial state: empty cycles produces no logged periods', () {
      final repo = CycleRepository(bloomState);
      final dayState = repo.getDayState(DateTime.now());
      expect(dayState.isLoggedPeriod, isFalse);
      repo.dispose();
    });

    test(
      'Onboarding hydration: initial cycle creates logged period immediately',
      () {
        final today = DateTime.now();
        final startDate = today.subtract(const Duration(days: 10));
        final endDate = startDate.add(const Duration(days: 4));

        final cycle = Cycle(
          id: 'initial_cycle',
          startDate: formatter.format(startDate),
          endDate: formatter.format(endDate),
          periodLength: 5,
          cycleLength: 28,
          createdAt: DateTime.now().toIso8601String(),
        );

        bloomState.addOrUpdateCycle(cycle);

        final repo = CycleRepository(bloomState);
        expect(repo.getDayState(startDate).isLoggedPeriod, isTrue);
        expect(
          repo
              .getDayState(startDate.add(const Duration(days: 2)))
              .isLoggedPeriod,
          isTrue,
        );
        expect(repo.getDayState(endDate).isLoggedPeriod, isTrue);
        expect(
          repo.getDayState(endDate.add(const Duration(days: 1))).isLoggedPeriod,
          isFalse,
        );
        repo.dispose();
      },
    );

    test(
      'Reactive logging: logging a period automatically updates CycleRepository without manual refresh',
      () {
        final repo = CycleRepository(bloomState);
        int notificationCount = 0;
        repo.addListener(() {
          notificationCount++;
        });

        final today = DateTime.now();
        final targetDate = today.subtract(const Duration(days: 10));

        // Before logging
        expect(repo.getDayState(targetDate).isLoggedPeriod, isFalse);

        // Log period
        bloomState.addOrUpdateCycle(
          Cycle(
            id: 'nov_period',
            startDate: formatter.format(targetDate),
            endDate: formatter.format(targetDate.add(const Duration(days: 4))),
            periodLength: 5,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );

        // Verify CycleRepository reacted automatically
        expect(notificationCount, greaterThan(0));
        expect(repo.getDayState(targetDate).isLoggedPeriod, isTrue);
        expect(
          repo
              .getDayState(targetDate.add(const Duration(days: 1)))
              .isLoggedPeriod,
          isTrue,
        );
        expect(
          repo
              .getDayState(targetDate.add(const Duration(days: 4)))
              .isLoggedPeriod,
          isTrue,
        );
        expect(
          repo
              .getDayState(targetDate.add(const Duration(days: 5)))
              .isLoggedPeriod,
          isFalse,
        );

        repo.dispose();
      },
    );

    test('Cycle predictions recalculate when a new period is logged', () {
      final repo = CycleRepository(bloomState);
      final today = DateTime.now();
      final periodStart = today.subtract(const Duration(days: 14));

      bloomState.addOrUpdateCycle(
        Cycle(
          id: 'cycle_1',
          startDate: formatter.format(periodStart),
          endDate: formatter.format(periodStart.add(const Duration(days: 4))),
          periodLength: 5,
          cycleLength: 28,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );

      // Next predicted period: periodStart + 28 days
      final predictedPeriodStart = periodStart.add(const Duration(days: 28));
      expect(repo.getDayState(predictedPeriodStart).isPredictedPeriod, isTrue);

      // Ovulation day (around day 14 of cycle)
      final ovulationDay = periodStart.add(const Duration(days: 13));
      final dayState = repo.getDayState(ovulationDay);
      expect(dayState.isOvulation || dayState.isFertile, isTrue);

      repo.dispose();
    });

    test(
      'Reactive deletion: deleting a period immediately removes it from calendar',
      () {
        final today = DateTime.now();
        final start1 = today.subtract(const Duration(days: 45));
        final start2 = today.subtract(const Duration(days: 15));

        bloomState.addOrUpdateCycle(
          Cycle(
            id: 'cycle_1',
            startDate: formatter.format(start1),
            endDate: formatter.format(start1.add(const Duration(days: 4))),
            periodLength: 5,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
        bloomState.addOrUpdateCycle(
          Cycle(
            id: 'cycle_2',
            startDate: formatter.format(start2),
            endDate: formatter.format(start2.add(const Duration(days: 4))),
            periodLength: 5,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );

        final repo = CycleRepository(bloomState);
        expect(repo.getDayState(start2).isLoggedPeriod, isTrue);

        // Delete cycle 2
        final savedCycle = bloomState.cycles.singleWhere(
          (c) => c.startDate == formatter.format(start2),
        );
        final deleted = bloomState.deleteCycle(savedCycle.id);

        expect(deleted, isTrue);

        // Immediately removed from calendar
        expect(repo.getDayState(start2).isLoggedPeriod, isFalse);
        // Cycle 1 is preserved
        expect(repo.getDayState(start1).isLoggedPeriod, isTrue);

        repo.dispose();
      },
    );

    test('Deleting a nonexistent cycle does not mutate reproductive state', () {
      final today = DateTime.now();

      for (final daysAgo in [45, 15]) {
        final start = today.subtract(Duration(days: daysAgo));

        bloomState.addOrUpdateCycle(
          Cycle(
            id: 'fixture_$daysAgo',
            startDate: formatter.format(start),
            endDate: formatter.format(start.add(const Duration(days: 4))),
            periodLength: 5,
            createdAt: today.toIso8601String(),
          ),
        );
      }

      expect(bloomState.cycles.length, 2);

      final revisionBefore = bloomState.reproductiveDataRevision;
      final cycleIdsBefore = bloomState.cycles.map((c) => c.id).toList();

      final repo = CycleRepository(bloomState);
      addTearDown(repo.dispose);

      final targetDate = today.subtract(const Duration(days: 15));

      expect(repo.getDayState(targetDate).isLoggedPeriod, isTrue);

      final deleted = bloomState.deleteCycle('nonexistent_cycle');

      expect(deleted, isFalse);
      expect(bloomState.reproductiveDataRevision, revisionBefore);
      expect(
        bloomState.cycles.map((c) => c.id).toList(),
        orderedEquals(cycleIdsBefore),
      );
      expect(repo.getDayState(targetDate).isLoggedPeriod, isTrue);
    });

    test('Pregnancy mode: calendar reflects pregnancy state', () {
      bloomState.updatePregnancyState(
        true,
        DateTime.now().subtract(const Duration(days: 30)),
      );
      final repo = CycleRepository(bloomState);

      final dayState = repo.getDayState(DateTime.now());
      expect(dayState.isPregnancy, isTrue);

      repo.dispose();
    });
  });
}

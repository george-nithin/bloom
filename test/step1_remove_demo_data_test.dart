import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/postpartum/act_postpartum_daily_log.dart';
import 'package:bloom/features/postpartum/act_postpartum_mood.dart';
import 'package:bloom/features/shop/frag_shop.dart';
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

  group('Step 1: Clean new-user initialization & genuine data preservation', () {
    test('1-6. New user starts with 0 XP, no achievements, no fake friends/events/reminders, and no pre-completed habits', () {
      final state = BloomState();

      expect(state.totalXp, 0);
      expect(state.unlockedAchievements, isEmpty);
      expect(state.achievementProgress, isEmpty);
      expect(state.friends, isEmpty);
      expect(state.events, isEmpty);
      expect(state.reminders, isEmpty);

      for (final habit in CARE_HABITS) {
        expect(
          state.sc[habit.id] ?? const [],
          isEmpty,
          reason: 'Habit ${habit.id} must not be pre-completed for a new user',
        );
      }
    });

    test('3 & 12. Existing persisted XP, achievements, reminders, and habits are preserved across reload', () async {
      final today = DateTime.now().toIso8601String().split('T').first;
      SharedPreferences.setMockInitialValues({
        'bloom_v2': jsonEncode({
          'totalXp': 350,
          'unlockedAchievements': ['daily_first'],
          'achievementProgress': {'daily_60': 5},
          'reminders': [
            {
              'id': 'user-rem-1',
              'title': 'Take Iron Supplement',
              'category': 'health',
              'repeat_interval': 'daily',
              'scheduled_time': '09:00:00',
              'notifications_enabled': true,
              'is_active': true,
              'completed_dates': [],
              'skipped_dates': [],
              'missed_dates': [],
              'created_at': '2026-12-01T09:00:00Z',
            },
          ],
          'sc': {
            'skin': [today],
          },
        }),
      });

      final state = BloomState();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(state.totalXp, 350);
      expect(state.unlockedAchievements, contains('daily_first'));
      expect(state.achievementProgress['daily_60'], 5);
      expect(state.reminders.length, 1);
      expect(state.reminders.first.title, 'Take Iron Supplement');
      expect(state.sc['skin'], contains(today));
      expect(state.sc['walk'] ?? const [], isEmpty);
    });

    test('7. Account switching clears previous user self-care, XP, achievements, friends, events, and reminders', () {
      final state = BloomState();
      state.isolateCacheForUser('user-a');
      state.grantAchievementXp(200);
      state.toggleHabit('skin');
      expect(state.totalXp, 200);
      expect(state.sc['skin'], isNotEmpty);

      state.isolateCacheForUser('user-b');
      expect(state.totalXp, 0);
      expect(state.unlockedAchievements, isEmpty);
      expect(state.achievementProgress, isEmpty);
      expect(state.friends, isEmpty);
      expect(state.events, isEmpty);
      expect(state.reminders, isEmpty);
      for (final habit in CARE_HABITS) {
        expect(state.sc[habit.id] ?? const [], isEmpty);
      }
    });

    test('8 & 9. productsDb returns exact Supabase results without CURATED_PRODUCTS injection', () {
      final state = BloomState();
      expect(state.productsDb, isEmpty);

      final dbProduct = CuratedProduct(
        name: 'Real Cloud Cleanser',
        brand: 'Bloom Lab',
        description: 'Gentle cleanser',
        suitability: 'Best for: follicular',
        price: '\$18.00',
        url: 'https://example.com/cleanser',
        imagePath: '',
        category: 'skin',
        phase: 'follicular',
        whoItIsFor: 'All',
        skinType: 'Sensitive',
      );
      state.setProductsForTesting([dbProduct]);

      expect(state.productsDb.length, 1);
      expect(state.productsDb.first.name, 'Real Cloud Cleanser');
      expect(
        state.productsDb.any((p) => p.name == CURATED_PRODUCTS.first.name),
        isFalse,
      );
    });

    testWidgets('9. ShopTab displays honest empty state and error state when productsDb is empty', (tester) async {
      final state = BloomState();
      await tester.pumpWidget(
        ChangeNotifierProvider<BloomState>.value(
          value: state,
          child: const MaterialApp(home: Scaffold(body: ShopTab())),
        ),
      );
      // Clear any startup fetch error from uninitialized Supabase in test env
      state.setProductsForTesting([], error: null);
      await tester.pump();
      expect(find.text('No products found'), findsOneWidget);

      state.setProductsForTesting([], error: 'Unable to load products right now. Please try again.');
      await tester.pump();
      expect(find.text('Unable to load products right now. Please try again.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('10. PostpartumDailyLogScreen persists via BloomState.savePostpartumDailyLog before reporting success', (tester) async {
      final bloomState = BloomState();
      final cycleState = CycleState();
      final pregnancyState = PregnancyState();
      bloomState.attachControllers(
        cycle: cycleState,
        pregnancy: pregnancyState,
        journal: JournalState(),
        partner: PartnerState(),
        yoga: YogaState(),
        assessment: AssessmentState(),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<BloomState>.value(value: bloomState),
            ChangeNotifierProvider<PregnancyState>.value(value: pregnancyState),
          ],
          child: const MaterialApp(home: PostpartumDailyLogScreen()),
        ),
      );

      await tester.tap(find.text('Save Log'));
      await tester.pumpAndSettle();

      final todayStr = DateTime.now().toIso8601String().split('T').first;
      expect(cycleState.dailyLogs.containsKey(todayStr), isTrue);
      expect(cycleState.dailyLogs[todayStr]!.mood, 'Okay');
      expect(cycleState.dailyLogs[todayStr]!.flow, 'light');
      expect(cycleState.dailyLogs[todayStr]!.painLevel, 0);
      expect(cycleState.dailyLogs[todayStr]!.isPeriodDay, isFalse);
      expect(cycleState.dailyLogs[todayStr]!.notes.length, 1);
    });

    test('10c. Repeated same-day savePostpartumDailyLog deduplicates postpartum notes, preserves existing DailyLog fields, and survives restart', () async {
      final bloomState = BloomState();
      final cycleState = CycleState();
      bloomState.attachControllers(
        cycle: cycleState,
        pregnancy: PregnancyState(),
        journal: JournalState(),
        partner: PartnerState(),
        yoga: YogaState(),
        assessment: AssessmentState(),
      );

      final saved1 = await bloomState.savePostpartumDailyLog(
        painLevel: 4,
        bleeding: 'Medium',
        mood: 'Tired',
      );
      final saved2 = await bloomState.savePostpartumDailyLog(
        painLevel: 2,
        bleeding: 'Light',
        mood: 'Calm',
      );
      expect(saved1, isTrue);
      expect(saved2, isTrue);

      final todayStr = DateTime.now().toIso8601String().split('T').first;
      final log = cycleState.dailyLogs[todayStr]!;
      expect(log.painLevel, 2);
      expect(log.flow, 'light');
      expect(log.mood, 'Calm');
      expect(log.isPeriodDay, isFalse);
      expect(
        log.notes.where((n) => n.text.startsWith('Postpartum recovery log —')).length,
        1,
      );
      expect(
        log.symptoms.where((s) => s.startsWith('Postpartum Pain')).length,
        1,
      );

      // Verify NoteEntry & pain/bleeding/mood survive app restart via SharedPreferences
      final reloaded = BloomState();
      final reloadedCycle = CycleState();
      reloaded.attachControllers(
        cycle: reloadedCycle,
        pregnancy: PregnancyState(),
        journal: JournalState(),
        partner: PartnerState(),
        yoga: YogaState(),
        assessment: AssessmentState(),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final restoredLog = reloadedCycle.dailyLogs[todayStr]!;
      expect(restoredLog.painLevel, 2);
      expect(restoredLog.flow, 'light');
      expect(restoredLog.mood, 'Calm');
      expect(restoredLog.notes.length, 1);
      expect(restoredLog.notes.first.text, contains('Pain: 2/10'));
    });

    test('11c. Repeated same-day logMood updates idempotently without duplicating local records', () async {
      final bloomState = BloomState();
      final cycleState = CycleState();
      bloomState.attachControllers(
        cycle: cycleState,
        pregnancy: PregnancyState(),
        journal: JournalState(),
        partner: PartnerState(),
        yoga: YogaState(),
        assessment: AssessmentState(),
      );

      expect(
        await bloomState.logMood(mood: 'Anxious', energy: 2, stress: 4, sleep: 2, notes: 'Morning'),
        isTrue,
      );
      expect(
        await bloomState.logMood(mood: 'Calm', energy: 4, stress: 2, sleep: 4, notes: 'Evening'),
        isTrue,
      );
      expect(cycleState.moodLogs.length, 1);
      expect(cycleState.moodLogs.first.mood, 'Calm');
      expect(cycleState.moodLogs.first.notes, 'Evening');
    });

    testWidgets('11. PostpartumMoodScreen persists via BloomState.logMood before reporting success', (tester) async {
      final bloomState = BloomState();
      final cycleState = CycleState();
      final pregnancyState = PregnancyState();
      bloomState.attachControllers(
        cycle: cycleState,
        pregnancy: pregnancyState,
        journal: JournalState(),
        partner: PartnerState(),
        yoga: YogaState(),
        assessment: AssessmentState(),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<BloomState>.value(value: bloomState),
            ChangeNotifierProvider<PregnancyState>.value(value: pregnancyState),
          ],
          child: const MaterialApp(home: PostpartumMoodScreen()),
        ),
      );

      await tester.tap(find.text('Joyful'));
      await tester.pumpAndSettle();
      final saveBtn = find.text('Save Check-in');
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(cycleState.moodLogs.length, 1);
      expect(cycleState.moodLogs.first.mood, 'Joyful');
    });

    testWidgets('10b. PostpartumDailyLogScreen shows error and does not pop when persistence fails', (tester) async {
      final failingState = _FailingPostpartumBloomState();
      final pregnancyState = PregnancyState();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<BloomState>.value(value: failingState),
            ChangeNotifierProvider<PregnancyState>.value(value: pregnancyState),
          ],
          child: const MaterialApp(home: PostpartumDailyLogScreen()),
        ),
      );

      final saveBtn = find.text('Save Log');
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.text('Could not save recovery log. Please try again.'), findsOneWidget);
      expect(find.text('Recovery log saved!'), findsNothing);
      expect(find.byType(PostpartumDailyLogScreen), findsOneWidget);
    });

    testWidgets('11b. PostpartumMoodScreen shows error and does not pop when persistence fails', (tester) async {
      final failingState = _FailingPostpartumBloomState();
      final pregnancyState = PregnancyState();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<BloomState>.value(value: failingState),
            ChangeNotifierProvider<PregnancyState>.value(value: pregnancyState),
          ],
          child: const MaterialApp(home: PostpartumMoodScreen()),
        ),
      );

      await tester.tap(find.text('Joyful'));
      await tester.pumpAndSettle();
      final saveBtn = find.text('Save Check-in');
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.text('Could not save your check-in. Please try again.'), findsOneWidget);
      expect(find.text('Mood logged successfully. Take care of yourself ❤️'), findsNothing);
      expect(find.byType(PostpartumMoodScreen), findsOneWidget);
    });
  });
}

class _FailingPostpartumBloomState extends BloomState {
  @override
  Future<bool> savePostpartumDailyLog({
    required int painLevel,
    required String bleeding,
    required String mood,
  }) async => false;

  @override
  Future<bool> logMood({
    required String mood,
    required int energy,
    required int stress,
    required int sleep,
    String? notes,
  }) async => false;
}

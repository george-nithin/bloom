import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bloom/features/home/components/hero_header.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildHero({
    required String phaseLabel,
    int cycleDayNumber = 14,
    int daysUntilPeriod = 14,
    int daysUntilOvulation = 0,
    String pregnancyChanceLabel = 'High chance of pregnancy',
    String phaseDescription = 'Peak fertility and energy.',
  }) {
    return MaterialApp(
      home: Scaffold(
        body: HeroHeader(
          userInitials: 'BU',
          userName: 'Bujang',
          phaseLabel: phaseLabel,
          daysUntilPeriod: daysUntilPeriod,
          cycleDayNumber: cycleDayNumber,
          pregnancyChanceLabel: pregnancyChanceLabel,
          daysUntilOvulation: daysUntilOvulation,
          phaseDescription: phaseDescription,
          onPhaseTap: () {},
        ),
      ),
    );
  }

  group('HeroHeader Design & Bloom Content Tests', () {
    testWidgets('Does not render inner appbar section (greeting, user name, date, bell icon)', (tester) async {
      await tester.pumpWidget(buildHero(phaseLabel: 'OVULATION PHASE'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Bujang'), findsNothing);
      expect(find.byIcon(Icons.notifications_none_rounded), findsNothing);
    });

    testWidgets('Displays Bloom phaseLabel and cycleDayNumber in the overline', (tester) async {
      await tester.pumpWidget(buildHero(
        phaseLabel: 'OVULATION PHASE',
        cycleDayNumber: 14,
      ));
      await tester.pumpAndSettle();

      expect(find.text('OVULATION PHASE • DAY 14'), findsOneWidget);
    });

    testWidgets('Displays Bloom phaseDescription as the headline', (tester) async {
      await tester.pumpWidget(buildHero(
        phaseLabel: 'MENSTRUAL PHASE',
        cycleDayNumber: 2,
        phaseDescription: 'Time to rest and reflect.',
      ));
      await tester.pumpAndSettle();

      expect(find.text('MENSTRUAL PHASE • DAY 2'), findsOneWidget);
      expect(find.text('Time to rest and reflect.'), findsOneWidget);
    });

    testWidgets('Renders Follicular Phase with Bloom description', (tester) async {
      await tester.pumpWidget(buildHero(
        phaseLabel: 'FOLLICULAR PHASE',
        cycleDayNumber: 8,
        phaseDescription: 'Energy levels are rising.',
      ));
      await tester.pumpAndSettle();

      expect(find.text('FOLLICULAR PHASE • DAY 8'), findsOneWidget);
      expect(find.text('Energy levels are rising.'), findsOneWidget);
    });

    testWidgets('Renders Luteal Phase with Bloom description', (tester) async {
      await tester.pumpWidget(buildHero(
        phaseLabel: 'LUTEAL PHASE',
        cycleDayNumber: 22,
        phaseDescription: 'Winding down, focus on self-care.',
      ));
      await tester.pumpAndSettle();

      expect(find.text('LUTEAL PHASE • DAY 22'), findsOneWidget);
      expect(find.text('Winding down, focus on self-care.'), findsOneWidget);
    });

    testWidgets('Renders 7 weekday labels and 3 bottom cards using Bloom cycle metrics', (tester) async {
      await tester.pumpWidget(buildHero(
        phaseLabel: 'OVULATION PHASE',
        daysUntilPeriod: 14,
        pregnancyChanceLabel: 'High chance of pregnancy',
        daysUntilOvulation: 0,
      ));
      await tester.pumpAndSettle();

      // Weekday labels
      expect(find.text('MON'), findsOneWidget);
      expect(find.text('WED'), findsOneWidget);
      expect(find.text('SUN'), findsOneWidget);

      // Bottom 3 cards with Bloom's metrics
      expect(find.text('Next period'), findsOneWidget);
      expect(find.text('in 14 days'), findsOneWidget);
      expect(find.text('Pregnancy'), findsOneWidget);
      expect(find.text('High chance'), findsOneWidget);
      expect(find.text('Ovulation'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
    });
  });
}

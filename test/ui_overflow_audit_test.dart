import 'package:bloom/features/assessments/models/answer_option.dart';
import 'package:bloom/features/assessments/repository/pcos_assessment.dart';
import 'package:bloom/features/assessments/screens/assessment_chat_page.dart';
import 'package:bloom/features/assessments/screens/assessment_disclaimer_page.dart';
import 'package:bloom/features/assessments/screens/assessment_intro_page.dart';
import 'package:bloom/features/assessments/widgets/answer_card.dart';
import 'package:bloom/features/assessments/widgets/body_part_selector.dart';
import 'package:bloom/features/assessments/widgets/severity_selector.dart';
import 'package:bloom/features/cycle/act_conception_prep.dart';
import 'package:bloom/features/cycle/act_conception_tips.dart';
import 'package:bloom/features/cycle/act_fertility_chances.dart';
import 'package:bloom/features/cycle/act_irregularity_analysis.dart';
import 'package:bloom/features/cycle/act_period_analytics.dart';
import 'package:bloom/features/home/components/home_quick_actions_row.dart';
import 'package:bloom/features/insights/act_self_assessment.dart';
import 'package:bloom/features/pregnancy/act_week_detail.dart';
import 'package:bloom/features/profile/act_profile.dart';
import 'package:bloom/features/reports/act_lab_report_analyzer.dart';
import 'package:bloom/features/self_care/frag_self_care.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/lab_report.dart';
import 'package:bloom/models/pregnancy_week_detail.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _AuditBloomState extends BloomState {
  final PregnancyWeekDetail mockDetail;
  final bool premium;
  _AuditBloomState(this.mockDetail, {this.premium = false});

  @override
  bool get isPremium => premium || super.isPremium;

  @override
  bool get isAdult => true;

  @override
  Future<PregnancyWeekDetail?> fetchWeekDetail(int week) async => mockDetail;
}

PregnancyWeekDetail _sampleWeekDetail() => PregnancyWeekDetail(
  id: 'week_16',
  weekNumber: 16,
  overview:
      'Your baby can now make facial expressions, hear your voice, and kick gently as muscles grow stronger.',
  fruitSizeName: 'Avocado',
  babyLengthCm: 11.6,
  babyWeightG: 100,
  babyDevelopment:
      'Tiny muscles in the face are flexing and practicing expressions every day.\nBones are hardening steadily and nervous system pathways are expanding rapidly.\nEars have shifted into their final position so your baby starts sensing muffled sounds.',
  mothersBody:
      'Your bump may start showing more clearly as your uterus rises above your pelvis.',
  symptoms: [
    'Glowing skin',
    'Mild backache',
    'Round ligament pain',
    'Fatigue',
    'Cravings',
    'Heartburn',
  ],
  mentalHealth:
      'Practice slow breathing each morning.\nShare how you feel with your partner or support circle.',
  partnerTips:
      'Offer a gentle foot massage.\nPlan a relaxing evening walk together.',
  specialConditions:
      'Anemia: Ask your provider about iron levels during your next prenatal visit.',
  sexAndIntimacy:
      'Intimacy is generally safe during a healthy pregnancy unless advised otherwise.',
  nutrition:
      'Focus on iron-rich leafy greens, lean protein, calcium, and steady hydration throughout the day.',
  exercise: 'Gentle prenatal yoga and brisk daily walks.',
  sleep:
      'Try sleeping on your left side with a supportive pillow between your knees.',
  lifestyle: 'Take short breaks during work.\nWear breathable cotton layers.',
  checklist: ['Schedule mid-pregnancy anatomy scan', 'Hydrate 2.5L daily'],
);

LabReport _sampleLabReport() => LabReport(
  id: 'rep_1',
  fileName: 'Comprehensive_Hormone_and_Thyroid_Panel_2026.pdf',
  reportDate: DateTime(2026, 11, 20),
  title: 'Comprehensive Hormone & Thyroid Panel',
  overallScore: 82,
  overallStatus: 'Mostly Optimal',
  biomarkers: const [
    LabBiomarker(
      id: 'b1',
      name: 'Thyroid Stimulating Hormone (TSH)',
      value: 4.8,
      valueDisplay: '4.8',
      unit: 'mIU/L',
      referenceRange: '0.4 - 4.0 mIU/L',
      status: BiomarkerStatus.high,
      category: 'Thyroid',
      clinicalInsight:
          'Slightly elevated TSH can indicate subclinical hypothyroidism; discuss follow-up Free T4 testing with your doctor.',
    ),
    LabBiomarker(
      id: 'b2',
      name: 'Serum Ferritin (Iron Stores)',
      value: 18.0,
      valueDisplay: '18.0',
      unit: 'ng/mL',
      referenceRange: '20 - 150 ng/mL',
      status: BiomarkerStatus.low,
      category: 'Blood & Iron',
      clinicalInsight:
          'Low iron stores are a common cause of fatigue and heavy-period recovery sluggishness.',
    ),
    LabBiomarker(
      id: 'b3',
      name: 'Vitamin D, 25-Hydroxy',
      value: 42.0,
      valueDisplay: '42.0',
      unit: 'ng/mL',
      referenceRange: '30 - 100 ng/mL',
      status: BiomarkerStatus.normal,
      category: 'Vitamins',
      clinicalInsight: 'Healthy vitamin D concentration.',
    ),
  ],
  keyFindings: const [
    'TSH is mildly above standard reference range.',
    'Ferritin is slightly below optimal range for energy.',
  ],
  dietRecommendations: const [
    'Pair iron-rich lentils and spinach with vitamin C.',
    'Include selenium-rich foods like Brazil nuts.',
  ],
  supplementRecommendations: const [
    'Discuss gentle iron bisglycinate with your clinician.',
  ],
  lifestyleRecommendations: const ['Prioritize 7-8 hours of consistent sleep.'],
  questionsForDoctor: const [
    'Should we check Free T4 and thyroid antibodies next?',
  ],
  rawExtractedText: 'TSH 4.8 mIU/L\nFerritin 18.0 ng/mL',
  createdAt: DateTime(2026, 11, 20),
);

Future<List<String>> _pumpAndCollectOverflows(
  WidgetTester tester, {
  required Widget child,
  Size viewport = const Size(360, 640),
  double textScale = 1.0,
  Future<void> Function(WidgetTester)? afterPump,
}) async {
  tester.view.physicalSize = viewport;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final overflows = <String>[];
  final originalOnError = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    final msg = details.exceptionAsString();
    if (msg.contains('overflowed') || msg.contains('RenderFlex')) {
      final full = details.toString();
      final snippet = full
          .split('\n')
          .where(
            (l) =>
                l.contains('overflowed') ||
                l.contains('creating widget') ||
                l.contains('The relevant error-causing widget') ||
                l.contains('file:///'),
          )
          .take(5)
          .join(' || ');
      overflows.add('$msg :: $snippet');
    } else {
      // Ignore network/GoogleFonts asset loading errors in offline widget tests
      if (!msg.contains('google_fonts') && !msg.contains('SocketException')) {
        overflows.add('ERROR: $msg');
      }
    }
  };

  try {
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: viewport,
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp(home: child),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    if (afterPump != null) {
      await afterPump(tester);
      await tester.pump(const Duration(milliseconds: 300));
    }
  } finally {
    FlutterError.onError = originalOnError;
  }

  return overflows;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Compact viewport (360x640) overflow audit', () {
    testWidgets('ActSelfAssessment has zero overflows at 1.0x and 1.15x', (
      tester,
    ) async {
      final state = _AuditBloomState(_sampleWeekDetail());
      for (final scale in [1.0, 1.15]) {
        final errors = await _pumpAndCollectOverflows(
          tester,
          textScale: scale,
          child: ChangeNotifierProvider<BloomState>.value(
            value: state,
            child: const ActSelfAssessment(),
          ),
        );
        expect(
          errors,
          isEmpty,
          reason: 'ActSelfAssessment scale=$scale: $errors',
        );
      }
    });

    testWidgets(
      'AssessmentIntroPage has zero overflows at 360x640 and 360x600',
      (tester) async {
        final state = _AuditBloomState(_sampleWeekDetail());
        for (final vp in [const Size(360, 640), const Size(360, 600)]) {
          for (final scale in [1.0, 1.15]) {
            final errors = await _pumpAndCollectOverflows(
              tester,
              viewport: vp,
              textScale: scale,
              child: ChangeNotifierProvider<BloomState>.value(
                value: state,
                child: AssessmentIntroPage(config: pcosAssessmentConfig),
              ),
            );
            expect(
              errors,
              isEmpty,
              reason: 'AssessmentIntroPage vp=$vp scale=$scale: $errors',
            );
          }
        }
      },
    );

    testWidgets('AssessmentDisclaimerPage has zero overflows', (tester) async {
      for (final scale in [1.0, 1.15]) {
        final errors = await _pumpAndCollectOverflows(
          tester,
          textScale: scale,
          child: AssessmentDisclaimerPage(config: pcosAssessmentConfig),
        );
        expect(
          errors,
          isEmpty,
          reason: 'AssessmentDisclaimerPage scale=$scale: $errors',
        );
      }
    });

    testWidgets('AssessmentChatPage and option widgets have zero overflows', (
      tester,
    ) async {
      final state = _AuditBloomState(_sampleWeekDetail());
      for (final scale in [1.0, 1.15]) {
        final errors = await _pumpAndCollectOverflows(
          tester,
          textScale: scale,
          child: ChangeNotifierProvider<BloomState>.value(
            value: state,
            child: AssessmentChatPage(config: pcosAssessmentConfig),
          ),
        );
        expect(
          errors,
          isEmpty,
          reason: 'AssessmentChatPage scale=$scale: $errors',
        );

        final widgetErrors = await _pumpAndCollectOverflows(
          tester,
          textScale: scale,
          child: Scaffold(
            body: ListView(
              children: [
                AnswerCard(
                  option: const AnswerOption(
                    id: 'a1',
                    label:
                        'Irregular or missed periods lasting more than 35 days between cycles',
                    riskScore: 2,
                  ),
                  isSelected: true,
                  isMultipleChoice: true,
                  onTap: () {},
                ),
                BodyPartSelector(
                  options: const [
                    AnswerOption(
                      id: 'b1',
                      label: 'Lower pelvic discomfort during menstruation',
                      riskScore: 1,
                    ),
                    AnswerOption(id: 'b2', label: 'Lower back', riskScore: 1),
                    AnswerOption(
                      id: 'b3',
                      label: 'Fatigue & low mood',
                      riskScore: 1,
                    ),
                  ],
                  selectedIds: const ['b1'],
                  onToggle: (_) {},
                ),
                const SizedBox(height: 12),
                SeveritySelector(
                  options: const [
                    AnswerOption(id: 's1', label: 'None / Mild', riskScore: 0),
                    AnswerOption(id: 's2', label: 'Moderate', riskScore: 1),
                    AnswerOption(id: 's3', label: 'Strong', riskScore: 2),
                    AnswerOption(
                      id: 's4',
                      label: 'Severe / Debilitating',
                      riskScore: 3,
                    ),
                  ],
                  selected: 's2',
                  onSelect: (_) {},
                ),
              ],
            ),
          ),
        );
        expect(
          widgetErrors,
          isEmpty,
          reason: 'Assessment widgets scale=$scale: $widgetErrors',
        );
      }
    });

    testWidgets(
      'WeekDetailScreen (Baby, Mom, Wellness tabs) has zero overflows',
      (tester) async {
        final state = _AuditBloomState(_sampleWeekDetail());
        for (final scale in [1.0, 1.15]) {
          final errors = await _pumpAndCollectOverflows(
            tester,
            textScale: scale,
            child: ChangeNotifierProvider<BloomState>.value(
              value: state,
              child: const WeekDetailScreen(week: 16),
            ),
            afterPump: (t) async {
              // Scroll down Baby tab
              await t.drag(
                find.byType(Scrollable).first,
                const Offset(0, -500),
              );
              await t.pump(const Duration(milliseconds: 300));
              // Switch to Mom tab
              await t.tap(find.byKey(const ValueKey('week_detail_tab_mom')));
              await t.pump(const Duration(milliseconds: 400));
              await t.drag(
                find.byType(Scrollable).first,
                const Offset(0, -600),
              );
              await t.pump(const Duration(milliseconds: 300));
              await t.drag(
                find.byType(Scrollable).first,
                const Offset(0, -600),
              );
              await t.pump(const Duration(milliseconds: 300));
              // Switch to Wellness tab
              await t.tap(
                find.byKey(const ValueKey('week_detail_tab_wellness')),
              );
              await t.pump(const Duration(milliseconds: 400));
              await t.drag(
                find.byType(Scrollable).first,
                const Offset(0, -600),
              );
              await t.pump(const Duration(milliseconds: 300));
              await t.drag(
                find.byType(Scrollable).first,
                const Offset(0, -600),
              );
              await t.pump(const Duration(milliseconds: 300));
            },
          );
          expect(
            errors,
            isEmpty,
            reason: 'WeekDetailScreen scale=$scale: $errors',
          );
        }
      },
    );

    testWidgets('ProfileScreen has zero overflows', (tester) async {
      final state = _AuditBloomState(_sampleWeekDetail());
      final partnerState = PartnerState();
      for (final scale in [1.0, 1.15]) {
        final errors = await _pumpAndCollectOverflows(
          tester,
          textScale: scale,
          child: MultiProvider(
            providers: [
              ChangeNotifierProvider<BloomState>.value(value: state),
              ChangeNotifierProvider<PartnerState>.value(value: partnerState),
            ],
            child: const ProfileScreen(),
          ),
          afterPump: (t) async {
            await t.drag(find.byType(Scrollable).first, const Offset(0, -500));
            await t.pump(const Duration(milliseconds: 300));
            await t.drag(find.byType(Scrollable).first, const Offset(0, -500));
            await t.pump(const Duration(milliseconds: 300));
          },
        );
        expect(errors, isEmpty, reason: 'ProfileScreen scale=$scale: $errors');
      }
    });

    testWidgets('LabReportAnalyzerScreen (all 4 tabs) has zero overflows', (
      tester,
    ) async {
      final state = _AuditBloomState(_sampleWeekDetail(), premium: true);
      final report = _sampleLabReport();
      for (final scale in [1.0, 1.15]) {
        final errors = await _pumpAndCollectOverflows(
          tester,
          textScale: scale,
          child: ChangeNotifierProvider<BloomState>.value(
            value: state,
            child: LabReportAnalyzerScreen(initialReport: report),
          ),
          afterPump: (t) async {
            for (final tab in ['Upload', 'Report', 'Insights', 'History']) {
              final finder = find.text(tab);
              if (finder.evaluate().isNotEmpty) {
                await t.tap(finder.first);
                await t.pump(const Duration(milliseconds: 300));
              }
            }
          },
        );
        expect(
          errors,
          isEmpty,
          reason: 'LabReportAnalyzerScreen scale=$scale: $errors',
        );
      }
    });

    testWidgets('SelfCareTab (all 3 segments) has zero overflows', (
      tester,
    ) async {
      final state = _AuditBloomState(_sampleWeekDetail());
      for (final scale in [1.0, 1.15]) {
        final errors = await _pumpAndCollectOverflows(
          tester,
          textScale: scale,
          child: ChangeNotifierProvider<BloomState>.value(
            value: state,
            child: const Scaffold(body: SelfCareTab()),
          ),
          afterPump: (t) async {
            for (final seg in ['Daily habits', 'Reminders', 'Wellness hub']) {
              final finder = find.text(seg);
              if (finder.evaluate().isNotEmpty) {
                await t.tap(finder.first);
                await t.pump(const Duration(milliseconds: 300));
              }
            }
          },
        );
        expect(errors, isEmpty, reason: 'SelfCareTab scale=$scale: $errors');
      }
    });

    testWidgets('HomeQuickActionsRow has zero overflows', (tester) async {
      final state = _AuditBloomState(_sampleWeekDetail());
      for (final scale in [1.0, 1.15]) {
        final errors = await _pumpAndCollectOverflows(
          tester,
          textScale: scale,
          child: ChangeNotifierProvider<BloomState>.value(
            value: state,
            child: const Scaffold(body: Center(child: HomeQuickActionsRow())),
          ),
        );
        expect(
          errors,
          isEmpty,
          reason: 'HomeQuickActionsRow scale=$scale: $errors',
        );
      }
    });

    testWidgets('PeriodAnalyticsScreen has zero overflows at 1.0x and 1.15x', (
      tester,
    ) async {
      final state = _AuditBloomState(_sampleWeekDetail(), premium: true);
      final cycleState = CycleState();
      state.addOrUpdateCycle(
        Cycle(
          id: 'c1',
          startDate: '2026-09-01',
          endDate: '2026-09-06',
          periodLength: 5,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
      state.addOrUpdateCycle(
        Cycle(
          id: 'c2',
          startDate: '2026-09-29',
          endDate: '2026-10-04',
          periodLength: 5,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
      state.addOrUpdateCycle(
        Cycle(
          id: 'c3',
          startDate: '2026-10-27',
          endDate: '2026-11-01',
          periodLength: 5,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );

      for (final scale in [1.0, 1.15]) {
        final errors = await _pumpAndCollectOverflows(
          tester,
          textScale: scale,
          child: MultiProvider(
            providers: [
              ChangeNotifierProvider<BloomState>.value(value: state),
              ChangeNotifierProvider<CycleState>.value(value: cycleState),
            ],
            child: const PeriodAnalyticsScreen(),
          ),
          afterPump: (t) async {
            for (final tab in ['Pain', 'Flow', 'Symptoms', 'Overview']) {
              await t.tap(find.widgetWithText(Tab, tab));
              await t.pump(const Duration(milliseconds: 300));
            }
          },
        );
        expect(
          errors,
          isEmpty,
          reason: 'PeriodAnalyticsScreen scale=$scale: $errors',
        );
      }
    });

    testWidgets('FertilityChancesScreen has zero overflows at 1.0x and 1.15x', (
      tester,
    ) async {
      final state = _AuditBloomState(_sampleWeekDetail(), premium: true);
      state.addOrUpdateCycle(
        Cycle(
          id: 'fc1',
          startDate: '2026-11-20',
          endDate: '2026-11-25',
          periodLength: 5,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
      for (final scale in [1.0, 1.15]) {
        final errors = await _pumpAndCollectOverflows(
          tester,
          textScale: scale,
          child: ChangeNotifierProvider<BloomState>.value(
            value: state,
            child: const FertilityChancesScreen(),
          ),
          afterPump: (t) async {
            await t.drag(find.byType(Scrollable).first, const Offset(0, -500));
            await t.pump(const Duration(milliseconds: 300));
            await t.drag(find.byType(Scrollable).first, const Offset(0, -500));
            await t.pump(const Duration(milliseconds: 300));
          },
        );
        expect(
          errors,
          isEmpty,
          reason: 'FertilityChancesScreen scale=$scale: $errors',
        );
      }
    });

    testWidgets(
      'IrregularityAnalysisScreen has zero overflows at 1.0x and 1.15x',
      (tester) async {
        final state = _AuditBloomState(_sampleWeekDetail(), premium: true);
        final cycleState = CycleState();
        state.addOrUpdateCycle(
          Cycle(
            id: 'ir1',
            startDate: '2026-09-01',
            endDate: '2026-09-05',
            periodLength: 5,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
        state.addOrUpdateCycle(
          Cycle(
            id: 'ir2',
            startDate: '2026-09-28',
            endDate: '2026-10-02',
            periodLength: 5,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
        state.addOrUpdateCycle(
          Cycle(
            id: 'ir3',
            startDate: '2026-10-30',
            endDate: '2026-11-04',
            periodLength: 5,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );

        for (final scale in [1.0, 1.15]) {
          final errors = await _pumpAndCollectOverflows(
            tester,
            textScale: scale,
            child: MultiProvider(
              providers: [
                ChangeNotifierProvider<BloomState>.value(value: state),
                ChangeNotifierProvider<CycleState>.value(value: cycleState),
              ],
              child: const IrregularityAnalysisScreen(),
            ),
          );
          expect(
            errors,
            isEmpty,
            reason: 'IrregularityAnalysisScreen scale=$scale: $errors',
          );
        }
      },
    );

    testWidgets(
      'ConceptionTipsScreen and ConceptionTipsCard have zero overflows at 1.0x and 1.15x',
      (tester) async {
        final state = _AuditBloomState(_sampleWeekDetail());
        final cycleState = CycleState();
        state.addOrUpdateCycle(
          Cycle(
            id: 'ct1',
            startDate: '2026-11-20',
            endDate: '2026-11-24',
            periodLength: 5,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
        cycleState.syncFromBloomState(
          cycles: state.cycles,
          cyLen: 28,
          pLen: 5,
          tryingToConceive: true,
        );

        for (final scale in [1.0, 1.15]) {
          final errors = await _pumpAndCollectOverflows(
            tester,
            textScale: scale,
            child: MultiProvider(
              providers: [
                ChangeNotifierProvider<BloomState>.value(value: state),
                ChangeNotifierProvider<CycleState>.value(value: cycleState),
              ],
              child: const ConceptionTipsScreen(),
            ),
            afterPump: (t) async {
              await t.drag(
                find.byType(Scrollable).first,
                const Offset(0, -600),
              );
              await t.pump(const Duration(milliseconds: 300));
              await t.drag(
                find.byType(Scrollable).first,
                const Offset(0, -600),
              );
              await t.pump(const Duration(milliseconds: 300));
            },
          );
          expect(
            errors,
            isEmpty,
            reason: 'ConceptionTipsScreen scale=$scale: $errors',
          );

          final cardErrors = await _pumpAndCollectOverflows(
            tester,
            textScale: scale,
            child: MultiProvider(
              providers: [
                ChangeNotifierProvider<BloomState>.value(value: state),
                ChangeNotifierProvider<CycleState>.value(value: cycleState),
              ],
              child: const Scaffold(
                body: Padding(
                  padding: EdgeInsets.all(16),
                  child: ConceptionTipsCard(),
                ),
              ),
            ),
          );
          expect(
            cardErrors,
            isEmpty,
            reason: 'ConceptionTipsCard scale=$scale: $cardErrors',
          );
        }
      },
    );

    testWidgets(
      'ConceptionPrepScreen, ConceptionReadyCard, and all 7 topic screens have zero overflows',
      (tester) async {
        final state = _AuditBloomState(_sampleWeekDetail());
        final cycleState = CycleState();
        state.addOrUpdateCycle(
          Cycle(
            id: 'cp1',
            startDate: '2026-11-20',
            endDate: '2026-11-24',
            periodLength: 5,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
        cycleState.syncFromBloomState(
          cycles: state.cycles,
          cyLen: 28,
          pLen: 5,
          tryingToConceive: true,
        );

        const topicLabels = [
          'Conditions for conception',
          'When am I fertile?',
          'Early signs of pregnancy',
          'Preparing for Pregnancy',
          'Stop-Words for Expectant Moms',
          'Orgasm and Conception',
          'Fertile Days',
        ];

        for (final scale in [1.0, 1.15]) {
          final errors = await _pumpAndCollectOverflows(
            tester,
            textScale: scale,
            child: MultiProvider(
              providers: [
                ChangeNotifierProvider<BloomState>.value(value: state),
                ChangeNotifierProvider<CycleState>.value(value: cycleState),
              ],
              child: const ConceptionPrepScreen(),
            ),
            afterPump: (t) async {
              // Scroll through main screen
              await t.drag(
                find.byType(Scrollable).first,
                const Offset(0, -600),
              );
              await t.pump(const Duration(milliseconds: 250));
              await t.drag(find.byType(Scrollable).first, const Offset(0, 600));
              await t.pump(const Duration(milliseconds: 250));

              // Visit every one of the 7 redesigned topic detail screens
              for (final label in topicLabels) {
                final finder = find.text(label);
                await t.ensureVisible(finder);
                await t.pumpAndSettle(const Duration(milliseconds: 200));
                await t.tap(finder);
                await t.pumpAndSettle(const Duration(milliseconds: 350));
                final scrollViews = find.byType(CustomScrollView);
                if (scrollViews.evaluate().isNotEmpty) {
                  await t.drag(scrollViews.last, const Offset(0, -400));
                  await t.pump(const Duration(milliseconds: 200));
                }
                final nav = t.state<NavigatorState>(find.byType(Navigator));
                if (nav.canPop()) {
                  nav.pop();
                  await t.pumpAndSettle(const Duration(milliseconds: 350));
                }
              }
            },
          );
          expect(
            errors,
            isEmpty,
            reason: 'ConceptionPrepScreen & topics scale=$scale: $errors',
          );

          final cardErrors = await _pumpAndCollectOverflows(
            tester,
            textScale: scale,
            child: MultiProvider(
              providers: [
                ChangeNotifierProvider<BloomState>.value(value: state),
                ChangeNotifierProvider<CycleState>.value(value: cycleState),
              ],
              child: const Scaffold(
                body: Padding(
                  padding: EdgeInsets.all(16),
                  child: ConceptionReadyCard(),
                ),
              ),
            ),
          );
          expect(
            cardErrors,
            isEmpty,
            reason: 'ConceptionReadyCard scale=$scale: $cardErrors',
          );
        }
      },
    );
  });
}

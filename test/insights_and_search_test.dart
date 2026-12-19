import 'dart:convert';

import 'package:bloom/features/insights/act_insight_search.dart';
import 'package:bloom/features/insights/act_insight_view.dart';
import 'package:bloom/features/insights/frag_insights.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'InsightsTab loads from disk cache and does not render Lab & Medical OCR',
    (tester) async {
      final cachedPayload = jsonEncode({
        'cachedAtMs': DateTime.now().millisecondsSinceEpoch,
        'phase': 'menstrual',
        'categories': [
          {
            'id': 'cat_1',
            'title': 'Cycle Essentials',
            'subtitle': 'Core guides',
            'phases': ['menstrual'],
          },
        ],
        'community': [
          {
            'name': 'Priya',
            'role': 'Member',
            'question': 'How do you manage cramps naturally?',
            'answers_count': '12 answers',
            'views_count': '240 views',
            'tags': ['Cramps'],
            'gradient': ['#FF7E98', '#B07FD4'],
          },
        ],
        'photos': [
          {
            'id': 'p1',
            'category_id': 'cat_1',
            'title': 'Understanding Your Luteal Phase',
            'gradient': ['#FC5C82', '#FF7E98'],
          },
        ],
        'articles': [
          {
            'id': 'a1',
            'category_id': 'cat_1',
            'title': 'Iron-Rich Foods for Your Period',
            'subtitle': 'Simple nutrition tips',
            'color': '#FF7E98',
          },
        ],
        'doctors': [
          {
            'doctor_name': 'Dr. Meera',
            'specialty': 'OB-GYN',
            'question': 'Is spotting mid-cycle normal?',
            'snippet': 'Light spotting around ovulation can be common.',
          },
        ],
      });

      SharedPreferences.setMockInitialValues({
        'bloom_insights_cache_v1_menstrual': cachedPayload,
      });

      final state = BloomState();
      await tester.pumpWidget(
        ChangeNotifierProvider<BloomState>.value(
          value: state,
          child: const MaterialApp(home: Scaffold(body: InsightsTab())),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      // Cached content renders without needing Supabase
      expect(find.text('Cycle Essentials'), findsWidgets);
      // Lab & Medical OCR banner is removed
      expect(find.text('Lab & Medical OCR'), findsNothing);
      expect(
        find.text('Scan blood reports for instant insights'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'InsightSearchScreen paginates 16 articles per page without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final mockItems = List.generate(
        35,
        (i) => {
          'id': 'art_$i',
          'type': 'article',
          'title': 'Wellness Article ${i + 1}',
          'subtitle': 'Helpful guide number ${i + 1}',
        },
      );

      await tester.pumpWidget(
        MaterialApp(home: InsightSearchScreen(initialItems: mockItems)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Showing 1–16 of 35 articles'), findsOneWidget);
      expect(find.text('Page 1 of 3'), findsOneWidget);
      expect(find.text('Wellness Article 1'), findsOneWidget);
      expect(find.text('Wellness Article 17'), findsNothing);

      // Go to Page 2
      await tester.tap(find.byKey(const ValueKey('search_next_page_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Showing 17–32 of 35 articles'), findsOneWidget);
      expect(find.text('Page 2 of 3'), findsOneWidget);
      expect(find.text('Wellness Article 17'), findsOneWidget);

      // Go to Page 3 (remaining 3 articles)
      await tester.tap(find.byKey(const ValueKey('search_next_page_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Showing 33–35 of 35 articles'), findsOneWidget);
      expect(find.text('Page 3 of 3'), findsOneWidget);
      expect(find.text('Wellness Article 35'), findsOneWidget);
    },
  );

  testWidgets(
    'InsightViewScreen renders modern editorial reader with zero overflows',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final sampleArticles = [
        {
          'title': 'Understanding Your Luteal Phase Energy Shifts',
          'subtitle':
              'Why progesterone changes your mood, sleep, and cravings.',
          'category': 'Cycle Science',
          'content_blocks': [
            {
              'heading': 'What happens after ovulation',
              'description':
                  'During the luteal phase, progesterone rises steadily to prepare your body, which can raise resting temperature and increase your need for restful sleep.',
            },
            {
              'heading': 'Gentle daily habits that help',
              'description':
                  'Prioritize complex carbs, magnesium-rich foods, and lighter restorative movement.',
            },
          ],
        },
        {
          'title': 'Iron-Rich Nutrition During Your Period',
          'subtitle': 'Simple meals to support energy.',
          'category': 'Nutrition',
          'content_blocks': [
            {
              'heading': 'Pair iron with Vitamin C',
              'description':
                  'Combining leafy greens with citrus boosts absorption.',
            },
          ],
        },
      ];

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.15),
          ),
          child: MaterialApp(
            home: InsightViewScreen(
              allInsights: sampleArticles,
              initialIndex: 0,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.text('Understanding Your Luteal Phase Energy Shifts'),
        findsOneWidget,
      );
      expect(find.text('CYCLE SCIENCE'), findsOneWidget);
      expect(find.text('Medically Reviewed'), findsNothing);
      expect(find.text('Listen'), findsOneWidget);
    },
  );
}

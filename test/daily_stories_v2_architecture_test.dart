import 'package:bloom/features/cycle/act_story_viewer.dart';
import 'package:bloom/features/home/components/daily_stories_section.dart';
import 'package:bloom/features/stories/engines/story_background_engine.dart';
import 'package:bloom/features/stories/engines/story_palette_engine.dart';
import 'package:bloom/features/stories/engines/story_playback_engine.dart';
import 'package:bloom/features/stories/models/daily_story_slide.dart';
import 'package:bloom/features/stories/models/story_background_config.dart';
import 'package:bloom/features/stories/models/story_palette.dart';
import 'package:bloom/features/stories/repositories/story_repository.dart';
import 'package:bloom/features/stories/widgets/legacy_story_renderer.dart';
import 'package:bloom/features/stories/widgets/story_slide_renderer.dart';
import 'package:bloom/features/stories/widgets/story_thumbnail.dart';
import 'package:bloom/models/daily_story.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

DailyStory _buildSampleV2Story({
  String id = 'story-v2-1',
  StoryBackgroundMode backgroundMode = StoryBackgroundMode.random,
  StoryBackgroundStyle backgroundStyle = StoryBackgroundStyle.organicShapes,
  List<String> phases = const ['Follicular', 'Ovulation'],
  List<DailyStorySlide>? slides,
  List<String> images = const [],
}) {
  return DailyStory(
    id: id,
    title: 'Understanding Your Fertile Window',
    description: 'Clear educational guide to ovulation and cycle signals.',
    coverImageUrl: null,
    images: images,
    category: 'Fertility',
    place: 'home',
    phases: phases,
    backgroundMode: backgroundMode,
    backgroundStyle: backgroundStyle,
    isPublished: true,
    sortOrder: 1,
    contentVersion: 2,
    slides: slides ??
        const [
          DailyStorySlide(
            id: 'slide-0',
            storyId: 'story-v2-1',
            slideOrder: 0,
            heading: 'Understanding Fertility',
            content: 'Fallback plain text that should not duplicate blocks.',
            contentBlocks: [
              StoryContentBlock(
                type: StoryContentBlockType.paragraph,
                text: 'Conception is possible during a short window near ovulation.',
              ),
              StoryContentBlock(
                type: StoryContentBlockType.bulletList,
                items: [
                  'An egg is viable for roughly 12 to 24 hours.',
                  'Sperm can survive up to 5 days in favourable mucus.',
                ],
              ),
            ],
            illustrationUrl: null,
            illustrationAlt: 'Botanical cycle diagram',
            layoutType: StoryLayoutType.illustrationTop,
            slideType: StorySlideType.introduction,
            durationSeconds: 6,
          ),
          DailyStorySlide(
            id: 'slide-1',
            storyId: 'story-v2-1',
            slideOrder: 1,
            heading: 'Prediction Limitations',
            content: 'Calendar predictions are informational estimates only.',
            backgroundColor: '#1E293B',
            backgroundStyle: StoryBackgroundStyle.editorialColorBlock,
            layoutType: StoryLayoutType.textOnly,
            slideType: StorySlideType.disclaimer,
            durationSeconds: 6,
          ),
        ],
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('1. Models & Backward-Compatible Parsing', () {
    test('Legacy v1 story JSON parses cleanly with contentVersion = 1', () {
      final story = DailyStory.fromJson({
        'id': 'legacy-1',
        'title': 'Legacy Cycle Tips',
        'images': ['https://example.com/1.jpg', 'https://example.com/2.jpg'],
        'phases': ['Menstruation'],
        'cover_image_url': 'https://example.com/cover.jpg',
        'category': 'Period Care',
        'place': 'home',
        'created_at': '2026-08-01T10:00:00.000Z',
      });

      expect(story.id, 'legacy-1');
      expect(story.isLegacy, isTrue);
      expect(story.isVersion2, isFalse);
      expect(story.contentVersion, 1);
      expect(story.isPublished, isTrue);
      expect(story.images, hasLength(2));
      expect(story.phases, ['Menstruation']);
    });

    test('Version 2 story JSON parses slides sorted by slide_order and rich blocks', () {
      final story = DailyStory.fromJson({
        'id': 'v2-1',
        'title': 'Nourishing Your Body',
        'description': 'Everyday habits.',
        'images': [],
        'phases': ['Luteal'],
        'category': 'Wellness',
        'background_mode': 'sequential',
        'background_style': 'layered_waves',
        'is_published': true,
        'sort_order': 5,
        'content_version': 2,
        'color_palette': {
          'id': 'emerald',
          'primary': '#047857',
          'secondary': '#10B981',
          'accent': '#FBBF24',
          'dark': '#064E3B',
          'light': '#D1FAE5',
          'text': '#FFFFFF',
        },
        'daily_story_slides': [
          {
            'id': 's2',
            'story_id': 'v2-1',
            'slide_order': 2,
            'heading': 'Third',
            'content': 'Summary text',
            'slide_type': 'summary',
            'layout_type': 'text_only',
          },
          {
            'id': 's0',
            'story_id': 'v2-1',
            'slide_order': 0,
            'heading': 'First',
            'content_blocks': [
              {'type': 'paragraph', 'text': 'Intro paragraph'},
              {
                'type': 'warning',
                'title': 'Note',
                'text': 'Informational only.',
              },
            ],
            'slide_type': 'cover',
            'layout_type': 'title_cover',
          },
          {
            'id': 's1',
            'story_id': 'v2-1',
            'slide_order': 1,
            'heading': 'Second',
            'content': 'Middle text',
            'slide_type': 'tips',
            'layout_type': 'illustration_top',
          },
        ],
      });

      expect(story.isVersion2, isTrue);
      expect(story.backgroundMode, StoryBackgroundMode.sequential);
      expect(story.backgroundStyle, StoryBackgroundStyle.layeredWaves);
      expect(story.colorPalettes, hasLength(1));
      expect(story.slides.map((s) => s.slideOrder).toList(), [0, 1, 2]);
      expect(story.slides.first.contentBlocks, hasLength(2));
      expect(story.slides.first.slideType, StorySlideType.cover);
    });
  });

  group('2. StoryRepository Ordered Slides & Phase Filtering', () {
    test('fetches ordered slides and caches them in memory + offline prefs', () async {
      var slideFetchCalls = 0;
      final repo = StoryRepository.forTesting(
        slidesFetcher: (storyId) async {
          slideFetchCalls++;
          return [
            {
              'id': 'b',
              'story_id': storyId,
              'slide_order': 1,
              'heading': 'Slide B',
              'content': 'Second',
            },
            {
              'id': 'a',
              'story_id': storyId,
              'slide_order': 0,
              'heading': 'Slide A',
              'content': 'First',
            },
          ];
        },
      );

      final first = await repo.fetchSlidesForStory('story-100');
      expect(first.map((s) => s.heading).toList(), ['Slide A', 'Slide B']);
      expect(slideFetchCalls, 1);

      // Second call hits memory cache (no duplicate network query)
      final second = await repo.fetchSlidesForStory('story-100');
      expect(second.map((s) => s.heading).toList(), ['Slide A', 'Slide B']);
      expect(slideFetchCalls, 1);

      // Offline fallback reads from SharedPreferences cache
      final offlineRepo = StoryRepository.forTesting(
        slidesFetcher: (_) async => throw Exception('offline'),
      );
      final offlineSlides = await offlineRepo.fetchSlidesForStory('story-100');
      expect(offlineSlides.map((s) => s.heading).toList(), ['Slide A', 'Slide B']);
    });

    test('filters stories by Bloom reproductive phase and pregnancy state', () {
      final stories = [
        _buildSampleV2Story(id: 's-foll', phases: ['Follicular']),
        _buildSampleV2Story(id: 's-mens', phases: ['Menstruation']),
        _buildSampleV2Story(id: 's-preg', phases: ['Pregnancy']),
        _buildSampleV2Story(id: 's-all', phases: []),
        _buildSampleV2Story(id: 's-draft', phases: ['Follicular'])
            .copyWith(isPublished: false),
      ];

      final follicular = StoryRepository.filterStoriesForReproductiveState(
        stories: stories,
        isPregnant: false,
        currentPhaseRaw: 'Follicular Phase',
      );
      expect(follicular.map((s) => s.id).toList(), ['s-foll', 's-all']);

      final period = StoryRepository.filterStoriesForReproductiveState(
        stories: stories,
        isPregnant: false,
        currentPhaseRaw: 'Period Day 2',
      );
      expect(period.map((s) => s.id).toList(), ['s-mens', 's-all']);

      final pregnant = StoryRepository.filterStoriesForReproductiveState(
        stories: stories,
        isPregnant: true,
        currentPhaseRaw: 'Pregnancy',
      );
      expect(pregnant.map((s) => s.id).toList(), ['s-preg', 's-all']);
    });
  });

  group('3. StoryPaletteEngine & WCAG AA Contrast', () {
    test('provides at least 40 curated palettes all meeting WCAG AA text contrast', () {
      expect(StoryPaletteEngine.curatedPalettes.length, greaterThanOrEqualTo(40));

      for (final palette in StoryPaletteEngine.curatedPalettes) {
        final visuals = StoryPaletteEngine.buildResolvedVisuals(palette);
        final ratio = StoryPaletteEngine.contrastRatio(
          palette.primary,
          visuals.textColor,
        );
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: 'Palette ${palette.id} failed WCAG AA contrast ($ratio)',
        );
      }
    });

    test('supports per-slide background overrides and accessible text auto-selection', () {
      final story = _buildSampleV2Story(
        backgroundMode: StoryBackgroundMode.fixed,
      );
      final session = StoryPaletteEngine.createSessionPalettes(
        story: story,
        slides: story.slides,
        seed: 42,
      );

      final slide1 = session.visualsForSlide(1);
      expect(slide1.palette.primary, const Color(0xFF1E293B));
      expect(
        StoryPaletteEngine.contrastRatio(
          slide1.palette.primary,
          slide1.textColor,
        ),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('random mode stays consistent across all slides in one session', () {
      final story = _buildSampleV2Story(
        backgroundMode: StoryBackgroundMode.random,
        slides: const [
          DailyStorySlide(id: 'a', storyId: 's', slideOrder: 0, heading: 'A'),
          DailyStorySlide(id: 'b', storyId: 's', slideOrder: 1, heading: 'B'),
        ],
      );
      final session = StoryPaletteEngine.createSessionPalettes(
        story: story,
        slides: story.slides,
        seed: 99,
      );

      expect(
        session.visualsForSlide(0).palette.id,
        session.visualsForSlide(1).palette.id,
      );
    });

    test('sequential mode generates coordinated tonal variations', () {
      final story = _buildSampleV2Story(
        backgroundMode: StoryBackgroundMode.sequential,
        slides: const [
          DailyStorySlide(id: 'a', storyId: 's', slideOrder: 0, heading: 'A'),
          DailyStorySlide(id: 'b', storyId: 's', slideOrder: 1, heading: 'B'),
        ],
      );
      final session = StoryPaletteEngine.createSessionPalettes(
        story: story,
        slides: story.slides,
        seed: 12,
      );

      expect(
        session.visualsForSlide(0).palette.primary,
        isNot(equals(session.visualsForSlide(1).palette.primary)),
      );
    });
  });

  group('4. StoryPlaybackEngine', () {
    test('computes content-aware reading durations and respects explicit overrides', () {
      const explicitSlide = DailyStorySlide(
        id: 's1',
        storyId: 'st',
        slideOrder: 0,
        heading: 'Short',
        durationSeconds: 11,
      );
      expect(
        StoryPlaybackEngine.computeReadingDuration(explicitSlide),
        const Duration(seconds: 11),
      );

      final longSlide = DailyStorySlide(
        id: 's2',
        storyId: 'st',
        slideOrder: 1,
        heading: 'Long Educational Slide',
        content: List.filled(45, 'educational').join(' '),
      );
      final computed = StoryPlaybackEngine.computeReadingDuration(longSlide);
      expect(computed.inSeconds, greaterThanOrEqualTo(15));
    });

    test('supports manual navigation, multi-reason pause/resume, and completion', () {
      var completed = false;
      final engine = StoryPlaybackEngine(
        slideCount: 2,
        slideDurations: const [Duration(seconds: 5), Duration(seconds: 5)],
        onStoryComplete: () => completed = true,
      );

      expect(engine.currentSlideIndex, 0);
      engine.pause(StoryPauseReason.userHold);
      engine.pause(StoryPauseReason.appLifecycle);
      expect(engine.isPaused, isTrue);

      // Releasing only one lock keeps playback paused
      engine.resume(StoryPauseReason.userHold);
      expect(engine.isPaused, isTrue);

      // Releasing the remaining lock resumes playback
      engine.resume(StoryPauseReason.appLifecycle);
      expect(engine.isPaused, isFalse);

      engine.nextSlide();
      expect(engine.currentSlideIndex, 1);
      expect(completed, isFalse);

      engine.previousSlide();
      expect(engine.currentSlideIndex, 0);

      engine.nextSlide();
      engine.nextSlide();
      expect(completed, isTrue);
      expect(engine.isCompleted, isTrue);

      engine.dispose();
    });
  });

  group('5. Widget Rendering, Stability, Accessibility & Backward Compatibility', () {
    testWidgets('all 12 StoryBackgroundStyle painters render without error', (tester) async {
      final palette = StoryPaletteEngine.curatedPalettes.first;
      for (final style in StoryBackgroundStyle.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StoryBackgroundEngine.buildBackground(
                palette: palette,
                style: style,
              ),
            ),
          ),
        );
        expect(find.byType(StoryBackground), findsOneWidget);
      }
    });

    testWidgets('v2 story renders content without illustrations and does not duplicate plain content', (tester) async {
      final story = _buildSampleV2Story();
      await tester.pumpWidget(
        MaterialApp(
          home: StoryViewerScreen(
            story: story,
            paletteSeed: 7,
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(StorySlideRenderer), findsOneWidget);
      expect(find.text('Understanding Fertility'), findsOneWidget);
      expect(
        find.text('Conception is possible during a short window near ovulation.'),
        findsOneWidget,
      );
      // Plain fallback content must NOT be duplicated when structured blocks exist
      expect(
        find.text('Fallback plain text that should not duplicate blocks.'),
        findsNothing,
      );
    });

    testWidgets('random palette stays stable across parent rebuilds', (tester) async {
      final story = _buildSampleV2Story(
        backgroundMode: StoryBackgroundMode.random,
        slides: const [
          DailyStorySlide(
            id: 's0',
            storyId: 'story-v2-1',
            slideOrder: 0,
            heading: 'Stable Colour Test',
            content: 'Content stays crisp.',
          ),
        ],
      );

      final rebuildNotifier = ValueNotifier<int>(0);
      await tester.pumpWidget(
        MaterialApp(
          home: ValueListenableBuilder<int>(
            valueListenable: rebuildNotifier,
            builder: (_, __, ___) => StoryViewerScreen(
              story: story,
              paletteSeed: 123,
            ),
          ),
        ),
      );
      await tester.pump();

      final bgBefore = tester.widget<StoryBackground>(find.byType(StoryBackground));
      rebuildNotifier.value = 1;
      await tester.pump();
      final bgAfter = tester.widget<StoryBackground>(find.byType(StoryBackground));

      expect(bgAfter.palette, equals(bgBefore.palette));
    });

    testWidgets('long content and 2.0x accessibility text scaling render without overflow', (tester) async {
      final longStory = _buildSampleV2Story(
        slides: [
          DailyStorySlide(
            id: 'long-slide',
            storyId: 'story-v2-1',
            slideOrder: 0,
            heading: 'Comprehensive Guide to Cycle Literacy and Everyday Wellbeing',
            contentBlocks: [
              StoryContentBlock(
                type: StoryContentBlockType.paragraph,
                text: List.filled(25, 'Understanding your body helps you notice subtle patterns.').join(' '),
              ),
              const StoryContentBlock(
                type: StoryContentBlockType.bulletList,
                items: [
                  'Track start dates consistently to refine predictions.',
                  'Log symptoms, mood, and hydration when helpful.',
                  'Discuss sudden or severe changes with a clinician.',
                ],
              ),
            ],
            layoutType: StoryLayoutType.illustrationTop,
            slideType: StorySlideType.explanation,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(2.0),
            ),
            child: StoryViewerScreen(story: longStory, paletteSeed: 5),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(
        find.text('Comprehensive Guide to Cycle Literacy and Everyday Wellbeing'),
        findsOneWidget,
      );
    });

    testWidgets('legacy v1 story uses LegacyStoryRenderer; empty story degrades gracefully', (tester) async {
      final legacy = DailyStory(
        id: 'legacy-99',
        title: 'Legacy Visual Story',
        images: ['https://example.com/slide1.jpg'],
        phases: const [],
        contentVersion: 1,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: StoryViewerScreen(story: legacy),
        ),
      );
      await tester.pump();
      expect(find.byType(LegacyStoryRenderer), findsOneWidget);

      final emptyV2 = DailyStory(
        id: 'empty-v2',
        title: 'Incomplete Story',
        description: 'Coming soon.',
        images: const [],
        phases: const [],
        contentVersion: 2,
      );
      final emptyRepo = StoryRepository.forTesting(
        slidesFetcher: (_) async => const [],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: StoryViewerScreen(
            key: const ValueKey('empty-v2-viewer'),
            story: emptyV2,
            repository: emptyRepo,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Coming soon.'), findsOneWidget);
    });

    testWidgets('DailyStoriesSection renders both v1 and v2 thumbnails with phase filtering', (tester) async {
      final repo = StoryRepository.forTesting(
        storiesFetcher: ({required limit, required offset, category}) async => [
          _buildSampleV2Story(id: 'v2-home', phases: const []).toJson(),
          {
            'id': 'v1-home',
            'title': 'Legacy Home Story',
            'images': ['https://example.com/a.jpg'],
            'phases': [],
            'content_version': 1,
            'is_published': true,
          },
        ],
      );

      final bloomState = BloomState();

      await tester.pumpWidget(
        ChangeNotifierProvider<BloomState>.value(
          value: bloomState,
          child: MaterialApp(
            home: Scaffold(
              body: DailyStoriesSection(repository: repo),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Daily Stories'), findsOneWidget);
      expect(find.text('Add how you\nfeel today'), findsOneWidget);
      expect(find.byType(StoryThumbnail), findsNWidgets(2));
      expect(find.text('Understanding Your Fertile Window'), findsOneWidget);
      expect(find.text('Legacy Home Story'), findsOneWidget);
    });

    test('fixed v2 story honours curated color_palette and cover overrides from live Supabase shape', () {
      final story = DailyStory.fromJson({
        'id': 'faa582ce-5aaf-5893-9ad7-cf68aba1d31b',
        'title': 'Is my period flow normal?',
        'description': 'Understand normal flow variation.',
        'cover_image_url':
            'https://mzlrqjlcoyczztpkqikb.supabase.co/storage/v1/object/public/stories/bloom-daily-draft-20261222-0017.webp',
        'images': [],
        'category': 'Menstrual health',
        'place': 'home',
        'phases': ['Menstruation'],
        'cover_background_color': '#F7C45F',
        'cover_text_color': '#321E3B',
        'color_palette': {
          'id': 'bloom_flow_vivid',
          'dark': '#321E3B',
          'text': '#321E3B',
          'light': '#FFF2B5',
          'accent': '#34C5B0',
          'primary': '#EFA0CA',
          'secondary': '#F46C65',
        },
        'background_mode': 'fixed',
        'background_style': 'organic_shapes',
        'is_published': true,
        'sort_order': 1004,
        'content_version': 2,
      });

      final slides = [
        DailyStorySlide.fromJson({
          'id': 'slide-live-0',
          'story_id': story.id,
          'slide_order': 0,
          'heading': 'Flow can vary',
          'content': 'A period can be light or heavy.',
          'content_blocks': [
            {'type': 'paragraph', 'text': 'A period can be light or heavy.'},
          ],
          'layout_type': 'illustration_top',
          'slide_type': 'introduction',
          'duration_seconds': 15,
          'source_references': [
            {
              'title': 'Menstruation',
              'publisher': 'MedlinePlus',
              'url': 'https://medlineplus.gov/menstruation.html',
            },
          ],
        }),
      ];

      final session = StoryPaletteEngine.createSessionPalettes(
        story: story,
        slides: slides,
        seed: 1,
      );
      final slideVisuals = session.visualsForSlide(0);

      // Must keep the curated color_palette rather than deriving from cover_background_color
      expect(slideVisuals.palette.id, 'bloom_flow_vivid');
      expect(slideVisuals.palette.primary, const Color(0xFFEFA0CA));
      expect(slideVisuals.palette.secondary, const Color(0xFFF46C65));
      expect(slideVisuals.palette.accent, const Color(0xFF34C5B0));
      expect(slideVisuals.textColor, const Color(0xFF321E3B));
      expect(StoryPaletteEngine.prefersDarkInk(slideVisuals.palette.primary), isTrue);

      // Thumbnail merges cover_background_color while preserving curated tokens
      final thumb = StoryPaletteEngine.resolveThumbnailPalette(story);
      expect(thumb.primary, const Color(0xFFF7C45F));
      expect(thumb.secondary, const Color(0xFFF46C65));
      expect(thumb.accent, const Color(0xFF34C5B0));
      expect(thumb.recommendedTextColor, const Color(0xFF321E3B));

      // Low-contrast white cover_text_color on pastel cover falls back to palette dark ink
      final lowContrastCover = story.copyWith(
        coverBackgroundColor: '#ADE3CF',
        coverTextColor: '#FFFFFF',
      );
      final correctedThumb =
          StoryPaletteEngine.resolveThumbnailPalette(lowContrastCover);
      expect(correctedThumb.recommendedTextColor, const Color(0xFF321E3B));
      expect(
        StoryPaletteEngine.contrastRatio(
          correctedThumb.primary,
          correctedThumb.recommendedTextColor,
        ),
        greaterThanOrEqualTo(4.5),
      );
    });

    testWidgets('light v2 Supabase palette uses light scaffold background and dark ink', (tester) async {
      final story = DailyStory.fromJson({
        'id': 'light-v2-live',
        'title': 'Is my period flow normal?',
        'images': [],
        'phases': ['Menstruation'],
        'cover_background_color': '#F7C45F',
        'cover_text_color': '#321E3B',
        'color_palette': {
          'id': 'bloom_flow_vivid',
          'dark': '#321E3B',
          'text': '#321E3B',
          'light': '#FFF2B5',
          'accent': '#34C5B0',
          'primary': '#EFA0CA',
          'secondary': '#F46C65',
        },
        'background_mode': 'fixed',
        'background_style': 'organic_shapes',
        'is_published': true,
        'sort_order': 1004,
        'content_version': 2,
        'daily_story_slides': [
          {
            'id': 's0',
            'story_id': 'light-v2-live',
            'slide_order': 0,
            'heading': 'Flow can vary',
            'content': 'A period can be light or heavy.',
            'content_blocks': [
              {'type': 'paragraph', 'text': 'A period can be light or heavy.'},
            ],
            'layout_type': 'illustration_top',
            'slide_type': 'introduction',
            'duration_seconds': 15,
          },
        ],
      });

      await tester.pumpWidget(
        MaterialApp(
          home: StoryViewerScreen(story: story),
        ),
      );
      await tester.pump();

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, const Color(0xFFEFA0CA));
      final bg = tester.widget<StoryBackground>(find.byType(StoryBackground));
      expect(bg.palette.primary, const Color(0xFFEFA0CA));
      expect(find.text('Flow can vary'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

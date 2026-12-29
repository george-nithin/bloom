import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/daily_story.dart';
import '../models/daily_story_slide.dart';

typedef StoriesFetcher = Future<List<Map<String, dynamic>>> Function({
  required int limit,
  required int offset,
  String? category,
});

typedef SlidesFetcher = Future<List<Map<String, dynamic>>> Function(
  String storyId,
);

/// Repository for Daily Stories metadata and ordered v2 slides.
///
/// - Fetches paginated story metadata (avoiding loading thousands of stories +
///   slides up front and preventing N+1 queries).
/// - Lazily fetches ordered `daily_story_slides` when a v2 story opens.
/// - Caches story metadata and slides in memory and SharedPreferences for
///   fast startup and offline resilience.
/// - Gracefully falls back when the live database has not yet run the v2
///   migration (backward compatibility).
class StoryRepository {
  StoryRepository._internal({
    StoriesFetcher? storiesFetcher,
    SlidesFetcher? slidesFetcher,
  })  : _storiesFetcher = storiesFetcher,
        _slidesFetcher = slidesFetcher;

  factory StoryRepository.forTesting({
    StoriesFetcher? storiesFetcher,
    SlidesFetcher? slidesFetcher,
  }) {
    return StoryRepository._internal(
      storiesFetcher: storiesFetcher,
      slidesFetcher: slidesFetcher,
    );
  }

  static final StoryRepository instance = StoryRepository._internal();

  static const String _storiesCacheKey = 'bloom_daily_stories_v3_cache';
  static const String _slidesCachePrefix = 'bloom_daily_story_slides_v2_';
  static const String _slidesLruOrderKey = 'bloom_daily_story_slides_lru_v2';
  static const String _viewedStoriesKey = 'bloom_daily_stories_viewed_ids';
  static const int _maxCachedSlideStories = 20;
  static const Duration _storiesCacheTtl = Duration(minutes: 15);

  final StoriesFetcher? _storiesFetcher;
  final SlidesFetcher? _slidesFetcher;

  List<DailyStory>? _memoryStories;
  DateTime? _memoryStoriesFetchedAt;
  final Map<String, List<DailyStorySlide>> _memorySlides = {};
  final Set<String> _viewedIds = {};
  bool _viewedLoaded = false;
  String? _viewedOwnerId;

  String _currentViewedOwner() {
    try {
      return Supabase.instance.client.auth.currentUser?.id ?? 'local';
    } catch (_) {
      return 'local';
    }
  }

  String _viewedKeyFor(String owner) => '${_viewedStoriesKey}_$owner';

  /// Filters stories using Bloom's already-computed reproductive state
  /// (SSOT consumer — does NOT compute phases independently).
  static List<DailyStory> filterStoriesForReproductiveState({
    required List<DailyStory> stories,
    required bool isPregnant,
    required String currentPhaseRaw,
    bool isPostpartum = false,
    bool tryingToConceive = false,
  }) {
    final published = stories.where((s) => s.isPublished).toList();
    if (isPostpartum) {
      return published
          .where(
            (s) =>
                s.phases.isEmpty ||
                s.phases.map((p) => p.toLowerCase()).contains('postpartum'),
          )
          .toList();
    }
    if (isPregnant) {
      return published
          .where(
            (s) =>
                s.phases.map((p) => p.toLowerCase()).contains('pregnancy') ||
                s.phases.isEmpty,
          )
          .toList();
    }
    if (tryingToConceive) {
      return published
          .where(
            (s) =>
                s.phases.isEmpty ||
                s.phases.map((p) => p.toLowerCase()).any(
                      (p) => p == 'ttc' || p == 'ovulation' || p == 'fertility',
                    ),
          )
          .toList();
    }

    final lower = currentPhaseRaw.toLowerCase();
    String? normalizedPhase;
    if (lower.contains('period') || lower.contains('menstru')) {
      normalizedPhase = 'menstruation';
    } else if (lower.contains('follicular') || lower.contains('building up')) {
      normalizedPhase = 'follicular';
    } else if (lower.contains('ovulation')) {
      normalizedPhase = 'ovulation';
    } else if (lower.contains('luteal')) {
      normalizedPhase = 'luteal';
    }

    return published.where((s) {
      if (s.phases.isEmpty) return true;
      if (normalizedPhase == null) return false;
      return s.phases.map((p) => p.toLowerCase()).contains(normalizedPhase);
    }).toList();
  }

  /// Fetches paginated published stories (metadata only; slides are loaded lazily).
  Future<List<DailyStory>> fetchPublishedStories({
    int limit = 30,
    int offset = 0,
    String? category,
    bool forceRefresh = false,
  }) async {
    final isFreshMemory =
        _memoryStories != null &&
        _memoryStories!.isNotEmpty &&
        _memoryStoriesFetchedAt != null &&
        DateTime.now().difference(_memoryStoriesFetchedAt!) < _storiesCacheTtl;

    if (!forceRefresh && offset == 0 && category == null && isFreshMemory) {
      return List.unmodifiable(_memoryStories!);
    }

    try {
      final rows = _storiesFetcher != null
          ? await _storiesFetcher(
              limit: limit,
              offset: offset,
              category: category,
            )
          : await _fetchStoriesFromSupabase(
              limit: limit,
              offset: offset,
              category: category,
            );

      final parsed = rows
          .map((row) => DailyStory.fromJson(row))
          .where((story) => story.isPublished)
          .toList();

      if (offset == 0 && category == null) {
        _memoryStories = parsed;
        _memoryStoriesFetchedAt = DateTime.now();
        await _persistStoriesCache(parsed);
      }
      return parsed;
    } catch (e) {
      debugPrint('StoryRepository.fetchPublishedStories fallback to cache: $e');
      if (offset == 0 && category == null) {
        final cached = await _loadStoriesCache();
        if (cached.isNotEmpty) {
          _memoryStories = cached;
          return cached;
        }
      }
      return const [];
    }
  }

  Future<List<Map<String, dynamic>>> _fetchStoriesFromSupabase({
    required int limit,
    required int offset,
    String? category,
  }) async {
    final client = Supabase.instance.client;
    try {
      var query = client.from('daily_stories').select().eq('is_published', true);
      if (category != null && category.trim().isNotEmpty) {
        query = query.eq('category', category.trim());
      }
      final response = await query
          .order('sort_order', ascending: true)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);
      return (response as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } on PostgrestException catch (e) {
      // Pre-migration fallback if `is_published` or `sort_order` does not yet exist.
      if (e.code == '42703') {
        var legacyQuery = client.from('daily_stories').select();
        if (category != null && category.trim().isNotEmpty) {
          legacyQuery = legacyQuery.eq('category', category.trim());
        }
        final response = await legacyQuery
            .order('created_at', ascending: false)
            .range(offset, offset + limit - 1);
        return (response as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
      rethrow;
    }
  }

  /// Lazily fetches ordered slides for a v2 story, using memory + disk cache first.
  Future<List<DailyStorySlide>> fetchSlidesForStory(
    String storyId, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _memorySlides.containsKey(storyId)) {
      return List.unmodifiable(_memorySlides[storyId]!);
    }

    if (!forceRefresh) {
      final cached = await _loadSlidesCache(storyId);
      if (cached.isNotEmpty) {
        _putMemorySlides(storyId, cached);
        unawaited(_refreshSlidesInBackground(storyId));
        return cached;
      }
    }

    try {
      final rows = _slidesFetcher != null
          ? await _slidesFetcher(storyId)
          : await _fetchSlidesFromSupabase(storyId);

      final slides = rows.map(DailyStorySlide.fromJson).toList()
        ..sort((a, b) => a.slideOrder.compareTo(b.slideOrder));

      _putMemorySlides(storyId, slides);
      await _persistSlidesCache(storyId, slides);
      return slides;
    } catch (e) {
      debugPrint('StoryRepository.fetchSlidesForStory fallback to cache: $e');
      final cached = await _loadSlidesCache(storyId);
      if (cached.isNotEmpty) {
        _putMemorySlides(storyId, cached);
        return cached;
      }
      return const [];
    }
  }

  Future<void> _refreshSlidesInBackground(String storyId) async {
    try {
      final rows = _slidesFetcher != null
          ? await _slidesFetcher(storyId)
          : await _fetchSlidesFromSupabase(storyId);
      final slides = rows.map(DailyStorySlide.fromJson).toList()
        ..sort((a, b) => a.slideOrder.compareTo(b.slideOrder));
      _putMemorySlides(storyId, slides);
      await _persistSlidesCache(storyId, slides);
    } catch (_) {}
  }

  Future<List<Map<String, dynamic>>> _fetchSlidesFromSupabase(
    String storyId,
  ) async {
    final response = await Supabase.instance.client
        .from('daily_story_slides')
        .select()
        .eq('story_id', storyId)
        .order('slide_order', ascending: true);
    return (response as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  /// Non-blocking prefetch of the next v2 story's slides.
  void prefetchNextStorySlides(DailyStory? story) {
    if (story == null || !story.isVersion2) return;
    if (story.slides.isNotEmpty || _memorySlides.containsKey(story.id)) return;
    unawaited(fetchSlidesForStory(story.id));
  }

  Future<Set<String>> getViewedStoryIds() async {
    final owner = _currentViewedOwner();
    if (_viewedLoaded && _viewedOwnerId == owner) {
      return Set.unmodifiable(_viewedIds);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_viewedKeyFor(owner)) ?? const [];
      _viewedIds
        ..clear()
        ..addAll(list);
      _viewedOwnerId = owner;
      _viewedLoaded = true;
    } catch (_) {}
    return Set.unmodifiable(_viewedIds);
  }

  Future<void> markStoryViewed(String storyId) async {
    if (storyId.isEmpty) return;
    final owner = _currentViewedOwner();
    if (_viewedOwnerId != owner) {
      _viewedIds.clear();
      _viewedOwnerId = owner;
    }
    _viewedIds.add(storyId);
    _viewedLoaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_viewedKeyFor(owner), _viewedIds.toList());
    } catch (_) {}
  }

  void clearMemoryCache() {
    _memoryStories = null;
    _memorySlides.clear();
  }

  void _putMemorySlides(String storyId, List<DailyStorySlide> slides) {
    if (_memorySlides.length >= _maxCachedSlideStories &&
        !_memorySlides.containsKey(storyId)) {
      _memorySlides.remove(_memorySlides.keys.first);
    }
    _memorySlides[storyId] = slides;
  }

  Future<void> _persistStoriesCache(List<DailyStory> stories) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(stories.map((s) => s.toJson()).toList());
      await prefs.setString(_storiesCacheKey, encoded);
    } catch (_) {}
  }

  Future<List<DailyStory>> _loadStoriesCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storiesCacheKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((m) => DailyStory.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _persistSlidesCache(
    String storyId,
    List<DailyStorySlide> slides,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(slides.map((s) => s.toJson()).toList());
      await prefs.setString('$_slidesCachePrefix$storyId', encoded);

      final order = (prefs.getStringList(_slidesLruOrderKey) ?? const [])
          .where((id) => id != storyId)
          .toList()
        ..add(storyId);
      while (order.length > _maxCachedSlideStories) {
        final evicted = order.removeAt(0);
        await prefs.remove('$_slidesCachePrefix$evicted');
      }
      await prefs.setStringList(_slidesLruOrderKey, order);
    } catch (_) {}
  }

  Future<List<DailyStorySlide>> _loadSlidesCache(String storyId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_slidesCachePrefix$storyId');
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final slides = decoded
          .whereType<Map>()
          .map((m) => DailyStorySlide.fromJson(Map<String, dynamic>.from(m)))
          .toList()
        ..sort((a, b) => a.slideOrder.compareTo(b.slideOrder));
      return slides;
    } catch (_) {
      return const [];
    }
  }
}

void unawaited(Future<void> future) {
  future.catchError((_) {});
}

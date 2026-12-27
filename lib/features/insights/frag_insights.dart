import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:animate_do/animate_do.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../state/bloom_state.dart';
import 'act_insight_view.dart';
import 'insight_access_gate.dart';
import 'act_insight_search.dart';
import 'package:shimmer/shimmer.dart';
import 'act_category_grid.dart';
import 'package:provider/provider.dart';

class InsightsTab extends StatefulWidget {
  const InsightsTab({super.key});

  /// Resolves a topic-matched photo URL whenever an article or card lacks an
  /// explicit `featured_image` URL, ensuring every thumbnail has a crisp image.
  static String resolvePhotoImageUrl(String title, String? featuredImage) =>
      _InsightsTabState._resolvePhotoImageUrl(title, featuredImage);

  @override
  State<InsightsTab> createState() => _InsightsTabState();
}

class _InsightsTabState extends State<InsightsTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  // ── Two-Tier Cache (In-Memory + Persistent SharedPreferences) ──────
  static const String _diskCachePrefix = 'bloom_insights_cache_v1_';
  static const Duration _cacheTtl = Duration(minutes: 30);

  static List<_CommunityInsight>? _cachedCommunityInsights;
  static List<Map<String, dynamic>>? _cachedPhotoCardSections;
  static List<Map<String, dynamic>>? _cachedArticleSections;
  static List<_DoctorQna>? _cachedDoctorQnas;
  static String? _cachedUserPhase;
  static DateTime? _cachedAt;

  // ── Supabase data ────────────────────────────────────────────────
  List<_CommunityInsight> _communityInsights = [];
  List<Map<String, dynamic>> _photoCardSections = []; // [{category, items}]
  List<Map<String, dynamic>> _articleSections = []; // [{category, items}]
  List<_DoctorQna> _doctorQnas = [];
  bool _loading = true;
  String _userPhase = 'menstrual'; // 'menstrual' | 'pregnancy' | 'postpartum'

  /// Determine which content phase this user is in.
  String _getUserPhase() {
    final s = context.read<BloomState>();
    if (s.isPregnant) return 'pregnancy';
    if (s.isPostpartum) return 'postpartum';
    return 'menstrual';
  }

  @override
  void initState() {
    super.initState();
    _userPhase = _getUserPhase();

    final hasFreshMemoryCache =
        _cachedUserPhase == _userPhase &&
        _cachedCommunityInsights != null &&
        _cachedPhotoCardSections != null &&
        _cachedArticleSections != null &&
        _cachedDoctorQnas != null;

    if (hasFreshMemoryCache) {
      _communityInsights = _cachedCommunityInsights!;
      _photoCardSections = _cachedPhotoCardSections!;
      _articleSections = _cachedArticleSections!;
      _doctorQnas = _cachedDoctorQnas!;
      _loading = false;

      // Background refresh if memory cache is stale
      if (_cachedAt == null || DateTime.now().difference(_cachedAt!) > _cacheTtl) {
        _fetchInsightData(silent: true);
      }
    } else {
      _loadFromDiskCacheThenRefresh();
    }
  }

  String get _diskCacheKey => '$_diskCachePrefix$_userPhase';

  Future<void> _loadFromDiskCacheThenRefresh() async {
    bool hydratedFromDisk = false;
    bool isStale = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString(_diskCacheKey);
      if (rawJson != null && rawJson.isNotEmpty) {
        final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
        final tsMs = decoded['cachedAtMs'] as int? ?? 0;
        final cachedTime = DateTime.fromMillisecondsSinceEpoch(tsMs);
        isStale = DateTime.now().difference(cachedTime) > _cacheTtl;

        final categories = ((decoded['categories'] as List?) ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        final community = ((decoded['community'] as List?) ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        final photos = ((decoded['photos'] as List?) ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        final articles = ((decoded['articles'] as List?) ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        final doctors = ((decoded['doctors'] as List?) ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();

        if (categories.isNotEmpty || photos.isNotEmpty || articles.isNotEmpty) {
          _applyRawInsightPayload(
            categories: categories,
            communityList: community,
            photoItems: photos,
            articleItems: articles,
            doctorList: doctors,
            cachedTimestamp: cachedTime,
          );
          hydratedFromDisk = true;
        }
      }
    } catch (e) {
      debugPrint('[Insights] disk cache read error: $e');
    }

    if (!hydratedFromDisk || isStale) {
      await _fetchInsightData(silent: hydratedFromDisk);
    }
  }

  Future<void> _saveToDiskCache({
    required List<Map<String, dynamic>> categories,
    required List<Map<String, dynamic>> community,
    required List<Map<String, dynamic>> photos,
    required List<Map<String, dynamic>> articles,
    required List<Map<String, dynamic>> doctors,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode({
        'cachedAtMs': DateTime.now().millisecondsSinceEpoch,
        'phase': _userPhase,
        'categories': categories,
        'community': community,
        'photos': photos,
        'articles': articles,
        'doctors': doctors,
      });
      await prefs.setString(_diskCacheKey, payload);
    } catch (e) {
      debugPrint('[Insights] disk cache write error: $e');
    }
  }

  Future<void> _fetchInsightData({bool silent = false}) async {
    try {
      final client = Supabase.instance.client;

      // Fetch data concurrently with high limit for photo cards to cover all categories
      final responses = await Future.wait([
        client.from('insight_category').select('*').order('order_index', ascending: true),
        client.from('community_insight').select('*').order('created_at', ascending: false).limit(20),
        client.from('insight_photo_card').select('*').order('created_at', ascending: false).limit(500),
        client.from('insight_article').select('*').order('created_at', ascending: false).limit(500),
        client.from('doctor_qna').select('*').order('created_at', ascending: false).limit(10),
      ]);

      final categories = (responses[0] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final communityList = (responses[1] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final photoItems = (responses[2] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final articleItems = (responses[3] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final doctorList = (responses[4] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      debugPrint('[Insights] categories fetched: ${categories.length}');
      debugPrint('[Insights] community_insight fetched: ${communityList.length}');
      debugPrint('[Insights] insight_photo_card fetched: ${photoItems.length}');
      debugPrint('[Insights] insight_article fetched: ${articleItems.length}');
      debugPrint('[Insights] doctor_qna fetched: ${doctorList.length}');

      _applyRawInsightPayload(
        categories: categories,
        communityList: communityList,
        photoItems: photoItems,
        articleItems: articleItems,
        doctorList: doctorList,
        cachedTimestamp: DateTime.now(),
      );

      // Persist fresh payload to disk cache
      await _saveToDiskCache(
        categories: categories,
        community: communityList,
        photos: photoItems,
        articles: articleItems,
        doctors: doctorList,
      );
    } catch (e) {
      debugPrint('InsightsTab: error fetching data: $e');
      if (mounted && !silent) {
        setState(() {
          if (_photoCardSections.isEmpty) {
            _photoCardSections = _seedPhotoCardSections();
          }
          if (_communityInsights.isEmpty) {
            _communityInsights = _seedInsights();
          }
          if (_doctorQnas.isEmpty) {
            _doctorQnas = _seedDoctorQna();
          }
          _loading = false;
        });
      }
    }
  }

  void _applyRawInsightPayload({
    required List<Map<String, dynamic>> categories,
    required List<Map<String, dynamic>> communityList,
    required List<Map<String, dynamic>> photoItems,
    required List<Map<String, dynamic>> articleItems,
    required List<Map<String, dynamic>> doctorList,
    required DateTime cachedTimestamp,
  }) {
      // Parse community insights
      final parsedCommunity = communityList.map((d) {
        final rawGrad = d['gradient'] as List?;
        List<Color> grad;
        try {
          grad = rawGrad != null && rawGrad.length >= 2
              ? [
                  _hexToColor(rawGrad[0].toString()),
                  _hexToColor(rawGrad[1].toString()),
                ]
              : [const Color(0xFFFF7E98), const Color(0xFFB07FD4)];
        } catch (_) {
          grad = [const Color(0xFFFF7E98), const Color(0xFFB07FD4)];
        }
        final rawTags = d['tags'] as List?;
        return _CommunityInsight(
          name: d['name'] ?? 'Community',
          role: d['role'] ?? '',
          question: d['question'] ?? '',
          answers: d['answers_count'] ?? '0 answers',
          views: d['views_count'] ?? '0 views',
          tags: rawTags?.map((t) => t.toString()).toList() ?? [],
          gradient: grad,
        );
      }).toList();

      // Group photo cards by category
      final Map<String, List<_PhotoCardData>> photoByCategory = {};
      for (final item in photoItems) {
        final rawCatId = item['category_id']?.toString().trim() ?? '';
        final catId = rawCatId.isEmpty ? 'uncategorised' : rawCatId;
        final rawGrad = item['gradient'] as List?;
        List<Color> grad;
        try {
          grad = rawGrad != null && rawGrad.length >= 2
              ? [
                  _hexToColor(rawGrad[0].toString()),
                  _hexToColor(rawGrad[1].toString()),
                ]
              : [const Color(0xFFFC5C82), const Color(0xFFFF7E98)];
        } catch (_) {
          grad = [const Color(0xFFFC5C82), const Color(0xFFFF7E98)];
        }
        final titleStr = item['title']?.toString() ?? 'Untitled';
        photoByCategory
            .putIfAbsent(catId, () => [])
            .add(
              _PhotoCardData(
                titleStr,
                Icons.image_rounded,
                grad,
                item,
                featuredImage: item['featured_image']?.toString(),
              ),
            );
      }

      // Group articles by category
      final Map<String, List<_ArticleData>> articleByCategory = {};
      for (final item in articleItems) {
        final rawCatId = item['category_id']?.toString().trim() ?? '';
        final catId = rawCatId.isEmpty ? 'uncategorised' : rawCatId;
        Color accent;
        try {
          accent = _hexToColor(item['color']?.toString() ?? '#FF7E98');
        } catch (_) {
          accent = const Color(0xFFFF7E98);
        }
        articleByCategory
            .putIfAbsent(catId, () => [])
            .add(
              _ArticleData(
                item['title'] ?? 'Untitled',
                item['subtitle'] ?? '',
                Icons.article_rounded,
                accent,
                item,
              ),
            );
      }

      // Build sections using category ordering + phase filtering
      List<Map<String, dynamic>> photoSections = [];
      List<Map<String, dynamic>> articleSections = [];
      final Set<String> addedPhotoCatIds = {};
      final Set<String> addedArticleCatIds = {};

      for (final cat in categories) {
        final catId = cat['id'].toString();
        final catTitle = cat['title']?.toString() ?? '';

        final rawPhases = cat['phases'];
        List<String> catPhases = [];
        if (rawPhases is List) {
          catPhases = rawPhases.map((e) => e.toString()).toList();
        } else if (rawPhases is String) {
          final clean = rawPhases.replaceAll(RegExp(r'[\{\}\[\]"]'), '');
          catPhases = clean.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        }

        final bool phaseMatches = rawPhases == null ? true : catPhases.contains(_userPhase);
        if (!phaseMatches) continue;

        if (photoByCategory.containsKey(catId) && photoByCategory[catId]!.isNotEmpty) {
          photoSections.add({
            'title': catTitle,
            'items': photoByCategory[catId]!,
          });
          addedPhotoCatIds.add(catId);
        }
        if (articleByCategory.containsKey(catId) && articleByCategory[catId]!.isNotEmpty) {
          articleSections.add({
            'title': catTitle,
            'subtitle': cat['subtitle']?.toString() ?? '',
            'items': articleByCategory[catId]!,
          });
          addedArticleCatIds.add(catId);
        }
      }

      // Leftover photo cards not added by matched categories
      final List<_PhotoCardData> leftoverPhotos = [];
      for (final entry in photoByCategory.entries) {
        if (!addedPhotoCatIds.contains(entry.key)) {
          leftoverPhotos.addAll(entry.value);
        }
      }
      if (leftoverPhotos.isNotEmpty) {
        photoSections.add({
          'title': 'Explore Photo Insights',
          'items': leftoverPhotos,
        });
      }

      // Leftover articles not added by matched categories
      final List<_ArticleData> leftoverArticles = [];
      for (final entry in articleByCategory.entries) {
        if (!addedArticleCatIds.contains(entry.key)) {
          leftoverArticles.addAll(entry.value);
        }
      }
      if (leftoverArticles.isNotEmpty) {
        articleSections.add({
          'title': 'Explore Articles',
          'subtitle': '',
          'items': leftoverArticles,
        });
      }

      if (photoSections.isEmpty) {
        photoSections = _seedPhotoCardSections();
      }

      // Parse doctor Q&As
      final parsedDoctors = doctorList
          .map(
            (d) => _DoctorQna(
              d['doctor_name'] ?? 'Doctor',
              d['specialty'] ?? '',
              d['question'] ?? '',
              d['snippet'] ?? '',
            ),
          )
          .toList();

      if (mounted) {
        setState(() {
          _communityInsights = parsedCommunity.isNotEmpty
              ? parsedCommunity
              : _seedInsights();
          _photoCardSections = photoSections;
          _articleSections = articleSections;
          _doctorQnas = parsedDoctors.isNotEmpty
              ? parsedDoctors
              : _seedDoctorQna();
          _loading = false;

          // Update static memory cache
          _cachedCommunityInsights = _communityInsights;
          _cachedPhotoCardSections = _photoCardSections;
          _cachedArticleSections = _articleSections;
          _cachedDoctorQnas = _doctorQnas;
          _cachedUserPhase = _userPhase;
          _cachedAt = cachedTimestamp;
        });
      }
  }

  static String _resolvePhotoImageUrl(String title, String? featuredImage) {
    if (featuredImage != null && featuredImage.trim().isNotEmpty && featuredImage.startsWith('http')) {
      return featuredImage.trim();
    }
    final t = title.toLowerCase();
    if (t.contains('sex') || t.contains('intima') || t.contains('desire') || t.contains('libido') || t.contains('orgasm') || t.contains('pleasure') || t.contains('arousal') || t.contains('vulva') || t.contains('vagina')) {
      return 'https://images.unsplash.com/photo-1518199266791-5375a83190b7?q=80&w=1000&auto=format&fit=crop';
    }
    if (t.contains('period') || t.contains('cycle') || t.contains('menstrua') || t.contains('pms') || t.contains('ovulat') || t.contains('cramp') || t.contains('flow')) {
      return 'https://images.unsplash.com/photo-1531983412531-1f49a365ffed?q=80&w=1000&auto=format&fit=crop';
    }
    if (t.contains('exercis') || t.contains('workout') || t.contains('fitness') || t.contains('cardio') || t.contains('yoga') || t.contains('stretch') || t.contains('movement')) {
      return 'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=1000&auto=format&fit=crop';
    }
    if (t.contains('pregnan') || t.contains('baby') || t.contains('birth') || t.contains('trimester') || t.contains('postpartum') || t.contains('c-section') || t.contains('labor') || t.contains('mother')) {
      return 'https://images.unsplash.com/photo-1555252333-9f8e92e65df9?q=80&w=1000&auto=format&fit=crop';
    }
    if (t.contains('sleep') || t.contains('rest') || t.contains('dream') || t.contains('insomnia') || t.contains('bed')) {
      return 'https://images.unsplash.com/photo-1541781774459-bb2af2f05b55?q=80&w=1000&auto=format&fit=crop';
    }
    if (t.contains('nutrit') || t.contains('food') || t.contains('diet') || t.contains('eat') || t.contains('vitamin') || t.contains('meal') || t.contains('recipe')) {
      return 'https://images.unsplash.com/photo-1498837167922-ddd27525d352?q=80&w=1000&auto=format&fit=crop';
    }
    if (t.contains('mood') || t.contains('mind') || t.contains('stress') || t.contains('anxiety') || t.contains('mental') || t.contains('emotion')) {
      return 'https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=1000&auto=format&fit=crop';
    }
    return 'https://images.unsplash.com/photo-1519689680058-324335c77eba?q=80&w=1000&auto=format&fit=crop';
  }

  List<Map<String, dynamic>> _seedPhotoCardSections() {
    return [
      {
        'title': 'Featured Photo Insights',
        'items': [
          _PhotoCardData(
            'What happens post-C-section?',
            Icons.pregnant_woman_rounded,
            const [Color(0xFFFC5C82), Color(0xFFFF7E98)],
            {
              'title': 'What happens post-C-section?',
              'featured_image': 'https://images.unsplash.com/photo-1555252333-9f8e92e65df9?q=80&w=1400&auto=format&fit=crop',
              'content_blocks': [{'heading': 'Post-C-Section Care', 'description': 'Take time to rest, avoid heavy lifting, and keep your incision clean and dry.'}],
            },
            featuredImage: 'https://images.unsplash.com/photo-1555252333-9f8e92e65df9?q=80&w=1400&auto=format&fit=crop',
          ),
          _PhotoCardData(
            'Understanding Your Cycle & Hormones',
            Icons.water_drop_rounded,
            const [Color(0xFFFF7E98), Color(0xFFB07FD4)],
            {
              'title': 'Understanding Your Cycle & Hormones',
              'featured_image': 'https://images.unsplash.com/photo-1531983412531-1f49a365ffed?q=80&w=1400&auto=format&fit=crop',
              'content_blocks': [{'heading': 'Cycle Harmony', 'description': 'Track your energy and mood changes through follicular, ovulatory, luteal, and menstrual phases.'}],
            },
            featuredImage: 'https://images.unsplash.com/photo-1531983412531-1f49a365ffed?q=80&w=1400&auto=format&fit=crop',
          ),
          _PhotoCardData(
            'Pelvic Floor Wellness & Strength',
            Icons.fitness_center_rounded,
            const [Color(0xFFB07FD4), Color(0xFFFC5C82)],
            {
              'title': 'Pelvic Floor Wellness & Strength',
              'featured_image': 'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=1400&auto=format&fit=crop',
              'content_blocks': [{'heading': 'Pelvic Care', 'description': 'Simple daily exercises to strengthen core and pelvic floor stability.'}],
            },
            featuredImage: 'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=1400&auto=format&fit=crop',
          ),
        ],
      },
    ];
  }

  /// Parses a hex color string like "#FF7B8B" or "FF7B8B" into a Color.

  Color _hexToColor(String hex) {
    final clean = hex.replaceAll('#', '').trim();
    if (clean.length == 6) return Color(int.parse('FF$clean', radix: 16));
    if (clean.length == 8) return Color(int.parse(clean, radix: 16));
    return const Color(0xFFFC5C82);
  }

  Widget _buildShimmer() {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 150, top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Shimmer.fromColors(
              baseColor: Colors.grey.shade200,
              highlightColor: Colors.grey.shade100,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Shimmer.fromColors(
              baseColor: Colors.grey.shade200,
              highlightColor: Colors.grey.shade100,
              child: Container(
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Shimmer.fromColors(
              baseColor: Colors.grey.shade200,
              highlightColor: Colors.grey.shade100,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 220,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      height: 220,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Shimmer.fromColors(
              baseColor: Colors.grey.shade200,
              highlightColor: Colors.grey.shade100,
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    super.build(context);
    
    if (_loading) {
      return _buildShimmer();
    }

    return RefreshIndicator(
      color: const Color(0xFFFC5C82),
      onRefresh: () => _fetchInsightData(silent: true),
      child: SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.only(bottom: 40, top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
              // ── Modern Editorial Header ───────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildEditorialHeader(),
              ),
              const SizedBox(height: 14),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: FadeInDown(
                  duration: const Duration(milliseconds: 420),
                  child: const _AestheticSearchBar(),
                ),
              ),
              const SizedBox(height: 18),

              // ── Featured Editorial Story Card ─────────────────────
              if (_photoCardSections.isNotEmpty &&
                  (_photoCardSections.first['items'] as List<_PhotoCardData>)
                      .isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: _buildFeaturedHeroCard(
                    (_photoCardSections.first['items']
                            as List<_PhotoCardData>)
                        .first,
                    _photoCardSections.first['items'] as List<_PhotoCardData>,
                  ),
                ),
                const SizedBox(height: 28),
              ],

              // ── Photo Card Sections (real data) ──────────────────
              if (_photoCardSections.isNotEmpty)
                ..._photoCardSections.map(
                  (section) => Padding(
                    padding: const EdgeInsets.only(bottom: 30),
                    child: _buildPhotoSection(
                      section['title'] as String,
                      section['items'] as List<_PhotoCardData>,
                    ),
                  ),
                )
              else ...[
                // Fallback seed sections if no DB data yet
                _buildPhotoSection("Just added", [
                  _PhotoCardData(
                    "What happens post-C-section?",
                    Icons.pregnant_woman_rounded,
                    const [Color(0xFFFC5C82), Color(0xFFFF7E98)],
                    {
                      'featured_image':
                          'https://images.unsplash.com/photo-1555252333-9f8e92e65df9?q=80&w=1400&auto=format&fit=crop'},
                    featuredImage:
                        'https://images.unsplash.com/photo-1555252333-9f8e92e65df9?q=80&w=1400&auto=format&fit=crop',
                  ),
                  _PhotoCardData(
                    "How to birth your placenta",
                    Icons.medical_information_rounded,
                    const [Color(0xFFFF7E98), Color(0xFFB07FD4)],
                    {
                      'featured_image':
                          'https://images.unsplash.com/photo-1519689680058-324335c77eba?q=80&w=1400&auto=format&fit=crop'},
                    featuredImage:
                        'https://images.unsplash.com/photo-1519689680058-324335c77eba?q=80&w=1400&auto=format&fit=crop',
                  ),
                  _PhotoCardData(
                    "Pregnancy discharge decoded",
                    Icons.water_drop_rounded,
                    const [Color(0xFFB07FD4), Color(0xFFFC5C82)],
                    {
                      'featured_image':
                          'https://images.unsplash.com/photo-1531983412531-1f49a365ffed?q=80&w=1400&auto=format&fit=crop'},
                    featuredImage:
                        'https://images.unsplash.com/photo-1531983412531-1f49a365ffed?q=80&w=1400&auto=format&fit=crop',
                  ),
                ]),
                const SizedBox(height: 30),
              ],

              // ── Article Sections (real data) ─────────────────────
              if (_articleSections.isNotEmpty)
                ..._articleSections.map(
                  (section) => Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: _buildCategorySection(
                      section['title'] as String,
                      section['subtitle'] as String? ?? '',
                      section['items'] as List<_ArticleData>,
                    ),
                  ),
                )
              else ...[
                // Fallback seed sections if no DB data yet
                _buildCategorySection(
                  "Menstruation & Cycles",
                  "Understand your body's natural rhythm",
                  [
                    _ArticleData(
                      "Phases of the Menstrual Cycle",
                      "Learn about the follicular, ovulatory, and luteal phases.",
                      Icons.water_drop,
                      const Color(0xFFFC5C82),
                      {
                        'featured_image':
                            'https://images.unsplash.com/photo-1507103011901-e954d6ec09c5?q=80&w=1400&auto=format&fit=crop'},
                    ),
                    _ArticleData(
                      "Managing Cramps & Pain",
                      "Natural and medical ways to ease period discomfort.",
                      Icons.healing,
                      const Color(0xFFFC5C82),
                      {
                        'featured_image':
                            'https://images.unsplash.com/photo-1581056771107-24ca5f033842?q=80&w=1400&auto=format&fit=crop'},
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildCategorySection(
                  "Pregnancy Journey",
                  "Everything from conception to birth",
                  [
                    _ArticleData(
                      "First Trimester Symptoms",
                      "What to expect in the early weeks.",
                      Icons.pregnant_woman,
                      const Color(0xFFFFA751),
                      {
                        'featured_image':
                            'https://images.unsplash.com/photo-1520052309831-7db95f7c3dc9?q=80&w=1400&auto=format&fit=crop'},
                    ),
                    _ArticleData(
                      "Essential Nutrition",
                      "Vitamins and foods for a healthy baby.",
                      Icons.restaurant,
                      const Color(0xFFFFA751),
                      {
                        'featured_image':
                            'https://images.unsplash.com/photo-1490645935967-10de6ba17061?q=80&w=1400&auto=format&fit=crop'},
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 34),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildDoctorQnaHeader(),
              ),
              const SizedBox(height: 16),

              // ── Doctor Q&A (real or seed fallback) ───────────────
              ..._doctorQnas.map(
                (q) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: _DoctorQnaCard(data: q),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      );
  }


  Widget _buildEditorialHeader() {
    final (String label, IconData icon, Color accent, Color bg) =
        switch (_userPhase) {
      'pregnancy' => (
          'Pregnancy',
          Icons.pregnant_woman_rounded,
          const Color(0xFFE07A5F),
          const Color(0xFFFFF2EC),
        ),
      'postpartum' => (
          'Postpartum',
          Icons.child_friendly_rounded,
          const Color(0xFF3DA6A6),
          const Color(0xFFEAF7F6),
        ),
      _ => (
          'Cycle Care',
          Icons.spa_rounded,
          const Color(0xFFFC5C82),
          const Color(0xFFFFEEF4),
        ),
    };

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Discover',
                style: GoogleFonts.roboto(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2D1B14),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Evidence-based reads for your body',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  color: const Color(0xFF8C7E77),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.withValues(alpha: 0.22)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: accent),
              const SizedBox(width: 5),
              Text(
                label,
                style: GoogleFonts.roboto(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedHeroCard(
    _PhotoCardData item,
    List<_PhotoCardData> sectionItems,
  ) {
    final imageUrl = _resolvePhotoImageUrl(item.title, item.featuredImage);
    return GestureDetector(
      key: const ValueKey('insights_featured_hero'),
      onTap: () {
        InsightAccessGate.openInsight(
          context,
          onAllowed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => InsightViewScreen(
                  allInsights: sectionItems.map((e) => e.rawData).toList(),
                  initialIndex: 0,
                ),
              ),
            );
          },
        );
      },
      child: Container(
        height: 208,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2D1B14).withValues(alpha: 0.10),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: item.gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => const SizedBox.shrink(),
                  errorWidget: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.08),
                      Colors.black.withValues(alpha: 0.35),
                      Colors.black.withValues(alpha: 0.80),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 12,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'FEATURED READ',
                            style: GoogleFonts.roboto(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.roboto(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.22,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Read now',
                                style: GoogleFonts.roboto(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFFC5C82),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: Color(0xFFFC5C82),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDoctorQnaHeader() {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFC5C82), Color(0xFFFF8DA9)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ask the Experts',
                style: GoogleFonts.roboto(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2D1B14),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Real questions, answered by real doctors',
                style: GoogleFonts.roboto(
                  fontSize: 12.5,
                  color: const Color(0xFF8C7E77),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoSection(String title, List<_PhotoCardData> items) {
    final int displayCount = items.length > 10 ? 11 : items.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.roboto(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D1B14),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (items.length > 10)
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CategoryGridScreen<dynamic>(
                          title: title,
                          items: items,
                          isGrid: true,
                          searchMatcher: (item) {
                            if (item is _PhotoCardData) return item.title;
                            if (item is _ArticleData) return item.title;
                            return "";
                          },
                          itemBuilder: (ctx, item, idx, currentList) {
                            if (item is _PhotoCardData) return _buildPhotoCard(item, index: idx, allItems: currentList.cast<_PhotoCardData>());
                            if (item is _ArticleData) return _buildArticleCard(item, index: idx, allItems: currentList.cast<_ArticleData>());
                            return const SizedBox();
                          },
                        ),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Text(
                        "View all",
                        style: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFFFC5C82)),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_rounded, size: 16, color: Color(0xFFFC5C82)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 214,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            clipBehavior: Clip.none,
            itemCount: displayCount,
            itemBuilder: (ctx, i) {
              if (i == 10) {
                return _buildViewAllCard(title, items, isGrid: true);
              }
              return _buildPhotoCard(items[i], index: i, allItems: items);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoCard(_PhotoCardData item, {int index = 0, List<_PhotoCardData>? allItems}) {
    final imageUrl = _resolvePhotoImageUrl(item.title, item.featuredImage);
    return GestureDetector(
      onTap: () {
        InsightAccessGate.openInsight(
          context,
          onAllowed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => InsightViewScreen(
                  allInsights:
                      allItems?.map((e) => e.rawData).toList() ?? [item.rawData],
                  initialIndex: index,
                ),
              ),
            );
          },
        );
      },
      child: Container(
        width: 168,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2D1B14).withValues(alpha: 0.08),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: item.gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => const SizedBox.shrink(),
                  errorWidget: (_, __, ___) => Center(
                    child: Icon(
                      item.icon,
                      size: 40,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.20),
                      Colors.black.withValues(alpha: 0.78),
                    ],
                    stops: const [0.35, 0.62, 1.0],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      item.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.roboto(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySection(
    String title,
    String subtitle,
    List<_ArticleData> articles,
  ) {
    final int displayCount = articles.length > 10 ? 11 : articles.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D1B14),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFFA89B94),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (articles.length > 10)
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CategoryGridScreen<dynamic>(
                          title: title,
                          items: articles,
                          isGrid: false,
                          searchMatcher: (item) {
                            if (item is _PhotoCardData) return item.title;
                            if (item is _ArticleData) return item.title;
                            return "";
                          },
                          itemBuilder: (ctx, item, idx, currentList) {
                            if (item is _PhotoCardData) return _buildPhotoCard(item, index: idx, allItems: currentList.cast<_PhotoCardData>());
                            if (item is _ArticleData) return _buildArticleCard(item, index: idx, allItems: currentList.cast<_ArticleData>());
                            return const SizedBox();
                          },
                        ),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Text(
                        "View all",
                        style: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFFFC5C82)),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_rounded, size: 16, color: Color(0xFFFC5C82)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 228,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            clipBehavior: Clip.none,
            itemCount: displayCount,
            itemBuilder: (context, index) {
              if (index == 10) {
                return _buildViewAllCard(title, articles, isGrid: false);
              }
              return _buildArticleCard(
                articles[index],
                index: index,
                allItems: articles,
                isMainFeature: index == 0,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildViewAllCard(String title, List<dynamic> items, {required bool isGrid}) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CategoryGridScreen<dynamic>(
              title: title,
              items: items,
              isGrid: isGrid,
              searchMatcher: (item) {
                if (item is _PhotoCardData) return item.title;
                if (item is _ArticleData) return item.title;
                return "";
              },
              itemBuilder: (ctx, item, idx, currentList) {
                if (item is _PhotoCardData) return _buildPhotoCard(item, index: idx, allItems: currentList.cast<_PhotoCardData>());
                if (item is _ArticleData) return _buildArticleCard(item, index: idx, allItems: currentList.cast<_ArticleData>());
                return const SizedBox();
              },
            ),
          ),
        );
      },
      child: Container(
        width: 100,
        margin: EdgeInsets.only(right: 14, bottom: isGrid ? 0 : 8),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Color(0xFFFFEAF0),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_forward_rounded, color: Color(0xFFFC5C82)),
            ),
            const SizedBox(height: 12),
            Text(
              "View All",
              style: GoogleFonts.roboto(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFFC5C82),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArticleCard(
    _ArticleData article, {
    int index = 0,
    List<_ArticleData>? allItems,
    bool isMainFeature = false,
  }) {
    final rawFeatured = article.rawData['featured_image']?.toString();
    final imageUrl = _resolvePhotoImageUrl(article.title, rawFeatured);

    List<Map<String, dynamic>> resolvedInsights() {
      final list = allItems ?? [article];
      return list.map((e) {
        final copy = Map<String, dynamic>.from(e.rawData);
        final img = copy['featured_image']?.toString();
        if (img == null || img.trim().isEmpty) {
          copy['featured_image'] = _resolvePhotoImageUrl(e.title, null);
        }
        return copy;
      }).toList();
    }

    void openArticle() {
      InsightAccessGate.openInsight(
        context,
        onAllowed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => InsightViewScreen(
                allInsights: resolvedInsights(),
                initialIndex: index,
              ),
            ),
          );
        },
      );
    }

    // Main lead article of each section stands out as a full-bleed editorial photo card
    if (isMainFeature) {
      return GestureDetector(
        onTap: openArticle,
        child: Container(
          width: 248,
          margin: const EdgeInsets.only(right: 14, bottom: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2D1B14).withValues(alpha: 0.10),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  color: article.color.withValues(alpha: 0.18),
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const SizedBox.shrink(),
                    errorWidget: (_, __, ___) => Center(
                      child: Icon(
                        article.icon,
                        color: Colors.white.withValues(alpha: 0.8),
                        size: 40,
                      ),
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.08),
                        Colors.black.withValues(alpha: 0.30),
                        Colors.black.withValues(alpha: 0.84),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.24),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          'MAIN READ',
                          style: GoogleFonts.roboto(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        article.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.roboto(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.24,
                          letterSpacing: -0.2,
                        ),
                      ),
                      if (article.subtitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          article.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.roboto(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.82),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Standard photo-thumbnail article card (every article has a photo thumbnail)
    return GestureDetector(
      onTap: openArticle,
      child: Container(
        width: 196,
        margin: const EdgeInsets.only(right: 12, bottom: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFF2E7EB)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2D1B14).withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top photo thumbnail
              SizedBox(
                height: 112,
                width: double.infinity,
                child: Container(
                  color: article.color.withValues(alpha: 0.14),
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const SizedBox.shrink(),
                    errorWidget: (_, __, ___) => Center(
                      child: Icon(
                        article.icon,
                        color: article.color,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        article.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.roboto(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF2D1B14),
                          height: 1.24,
                          letterSpacing: -0.1,
                        ),
                      ),
                      if (article.subtitle.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          article.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.roboto(
                            fontSize: 11.5,
                            color: const Color(0xFF8C7E77),
                          ),
                        ),
                      ],
                      const Spacer(),
                      Row(
                        children: [
                          Text(
                            'Read',
                            style: GoogleFonts.roboto(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: article.color,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 12,
                            color: article.color,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------
// Aesthetic search bar
// ── Phase Pill Widget ──────────────────────────────────────────────
class _PhasePill extends StatelessWidget {
  final String phase;
  const _PhasePill({required this.phase});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final Map<String, Map<String, dynamic>> phaseConfig = {
      'pregnancy': {
        'label': 'Pregnancy Phase',
        'emoji': '🤰',
        'color': const Color(0xFFFFA751),
        'bg': const Color(0xFFFFF3E4)},
      'postpartum': {
        'label': 'Postpartum Phase',
        'emoji': '👶',
        'color': const Color(0xFF6BCB9B),
        'bg': const Color(0xFFE8F8F0)},
      'menstrual': {
        'label': 'Menstrual Phase',
        'emoji': '🩸',
        'color': const Color(0xFFFC5C82),
        'bg': const Color(0xFFFFEAF0)}};
    final config = phaseConfig[phase] ?? phaseConfig['menstrual']!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: (config['bg'] as Color),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (config['color'] as Color).withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(config['emoji'] as String, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 6),
          Text(
            'Showing content for: ${config['label']}',
            style: GoogleFonts.roboto(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: config['color'] as Color,
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------

class _AestheticSearchBar extends StatelessWidget {
  const _AestheticSearchBar();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        border: Border.all(color: const Color(0xFFF0E4E8), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D1B14).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const InsightSearchScreen(),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: Color(0xFFFC5C82),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Search symptoms, articles, topics...',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 13.5,
                      color: const Color(0xFF9A8C86),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0F5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Browse',
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFFC5C82),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------
// Swipeable "storytelling" community insight card stack
// ------------------------------------------------------------------

class _CommunityInsight {
  final String name;
  final String role;
  final String question;
  final String answers;
  final String views;
  final List<String> tags;
  final List<Color> gradient;
  bool liked;

  _CommunityInsight({
    required this.name,
    required this.role,
    required this.question,
    required this.answers,
    required this.views,
    required this.tags,
    required this.gradient,
    this.liked = false});
}

List<_CommunityInsight> _seedInsights() => [
  _CommunityInsight(
    name: "Lena",
    role: "Mental Health Student",
    question: "Why do I feel overwhelmed even on quiet days?",
    answers: "1k answers",
    views: "80k views",
    tags: const ["stress", "mindset", "balance"],
    gradient: const [Color(0xFFEAF6F1), Color(0xFFDDEFE8)],
  ),
  _CommunityInsight(
    name: "Maya",
    role: "Doula & Birth Coach",
    question: "Is it normal to cry for no reason in the third trimester?",
    answers: "842 answers",
    views: "62k views",
    tags: const ["emotions", "pregnancy"],
    gradient: const [Color(0xFFFDEFE7), Color(0xFFFBE1D3)],
  ),
  _CommunityInsight(
    name: "Priya",
    role: "Nutrition Coach",
    question: "Can what I eat actually shorten my cycle?",
    answers: "1.2k answers",
    views: "94k views",
    tags: const ["nutrition", "cycle"],
    gradient: const [Color(0xFFF2ECFB), Color(0xFFE6DAF7)],
  ),
  _CommunityInsight(
    name: "Sara",
    role: "Postpartum Nurse",
    question: "How long is too long to still feel exhausted after birth?",
    answers: "530 answers",
    views: "38k views",
    tags: const ["postpartum", "energy"],
    gradient: const [Color(0xFFE6F2FB), Color(0xFFD4E9F8)],
  ),
];

class _SwipeableInsightStack extends StatefulWidget {
  final List<_CommunityInsight> insights;
  const _SwipeableInsightStack({required this.insights});

  @override
  State<_SwipeableInsightStack> createState() => _SwipeableInsightStackState();
}

class _SwipeableInsightStackState extends State<_SwipeableInsightStack>
    with SingleTickerProviderStateMixin {
  late List<_CommunityInsight> _stack;
  late AnimationController _controller;

  // Drag position lives in a ValueNotifier, NOT setState. Dragging only
  // rebuilds the tiny widget that reads this notifier, instead of the
  // whole card stack, on every pointer-move.
  final ValueNotifier<double> _dragExtent = ValueNotifier<double>(0.0);

  // When a swipe is confirmed we reorder the stack IMMEDIATELY and let this
  // decay from the release point back to 0, layered on top of the card's
  // new resting transform. That's what makes it swoop back into the deck
  // instead of teleporting there.
  double _residualAtRelease = 0;
  _CommunityInsight? _settlingCard;

  static const double _threshold = 90;
  static const double _maxDrag = 200;
  static const double _softZone = 30.0;
  static const double _flingVelocity = 800;

  @override
  void initState() {
    super.initState();
    _stack = List.of(widget.insights);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _dragExtent.dispose();
    super.dispose();
  }

  // Soft resistance curve: raw delta gets damped near the center so a
  // light touch barely nudges the card, and it only "opens up" to full
  // tracking as you commit to a real swipe. Gives an anchored, weighted
  // feel instead of the card following the finger 1:1 from the first pixel.
  double _applyResistance(double raw) {
    final sign = raw.isNegative ? -1.0 : 1.0;
    final abs = raw.abs();
    if (abs <= _softZone) {
      return sign * abs * 0.55;
    }
    final over = abs - _softZone;
    return sign * (_softZone * 0.55 + over * 0.92);
  }

  void _onHorizontalDragUpdate(DragUpdateDetails d) {
    if (_settlingCard != null) return; // ignore new drags mid-settle
    final raw = _dragExtent.value + d.delta.dx;
    _dragExtent.value = _applyResistance(raw).clamp(-_maxDrag, _maxDrag);
  }

  void _onHorizontalDragEnd(DragEndDetails d) {
    final extent = _dragExtent.value;
    final velocity = d.primaryVelocity ?? 0;
    // Confirmed either by dragging far enough, OR by a fast flick even if
    // it didn't travel far — this is what makes quick flicks feel
    // responsive instead of requiring a big deliberate drag every time.
    final confirmed =
        extent.abs() > _threshold || velocity.abs() > _flingVelocity;

    if (confirmed) {
      // Reorder NOW instead of after the animation finishes, so the card
      // keeps moving smoothly from wherever it was released into its new
      // back-of-stack slot, rather than snapping.
      final front = _stack.removeAt(0);
      _stack.add(front);
      _settlingCard = front;
      // If it was a fast flick with little drag distance, use the
      // velocity's direction for the fly-out arc instead of the small extent.
      _residualAtRelease = extent.abs() > 20
          ? extent
          : (velocity.isNegative ? -_threshold : _threshold);
    }

    _dragExtent.value = 0;

    _controller
      ..reset()
      ..forward().whenComplete(() {
        if (!mounted) return;
        setState(() {
          _settlingCard = null;
          _residualAtRelease = 0;
        });
      });
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final visible = _stack.take(3).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;
        return SizedBox(
          height: 240,
          child: GestureDetector(
            // Horizontal-only recognizers: vertical touch movement is left
            // alone for the parent scroll view to claim, so scrolling past
            // the stack feels normal and only real horizontal swipes
            // trigger the card.
            onHorizontalDragUpdate: _onHorizontalDragUpdate,
            onHorizontalDragEnd: _onHorizontalDragEnd,
            behavior: HitTestBehavior.opaque,
            child: Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                for (int depth = visible.length - 1; depth >= 0; depth--)
                  _buildCard(visible[depth], depth, cardWidth),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCard(_CommunityInsight data, int depth, double width) {
    final baseScale = depth == 0 ? 1.0 : 1.0 - (depth * 0.05);
    final baseDy = depth == 0 ? 0.0 : 10.0 * depth;
    final baseOpacity = depth == 0 ? 1.0 : (1.0 - depth * 0.08).clamp(0.0, 1.0);
    final isSettlingCard = data == _settlingCard;

    // RepaintBoundary caches the card's own painting so dragging/animating
    // it around only recomposites a cached layer instead of repainting the
    // card's contents every frame.
    final card = RepaintBoundary(
      child: _InsightCard(
        key: ValueKey(data.name),
        data: data,
        width: width,
        interactive: depth == 0,
      ),
    );

    if (depth == 0 && _settlingCard == null) {
      // Live drag: only this tiny builder rebuilds per frame, `child` (the
      // actual card) is built once and reused.
      return ValueListenableBuilder<double>(
        valueListenable: _dragExtent,
        child: card,
        builder: (context, extent, child) {
          final progress = (extent.abs() / _threshold).clamp(0.0, 1.0);
          final direction = extent.isNegative ? -1.0 : 1.0;
          return _positioned(
            dx: extent,
            dy: -10.0 * progress,
            scale: 1.0 - (0.08 * progress),
            rotation: direction * 0.1 * progress,
            opacity: 1.0,
            child: child!,
          );
        },
      );
    }

    if (!isSettlingCard) {
      // Static resting card — no animation needed.
      return _positioned(
        dx: 0,
        dy: baseDy,
        scale: baseScale,
        rotation: 0,
        opacity: baseOpacity,
        child: card,
      );
    }

    // The card that just got swiped: animate the leftover offset from the
    // moment of release back down to 0, on top of its new resting position.
    return AnimatedBuilder(
      animation: _controller,
      child: card,
      builder: (context, child) {
        final t = (1.0 - _controller.value).clamp(0.0, 1.0);
        final curved = Curves.easeOutCubic.transform(t);
        final dx = _residualAtRelease * curved;
        final dy = baseDy - (10.0 * curved);
        final rotation =
            (_residualAtRelease.isNegative ? -1.0 : 1.0) * 0.1 * curved;
        return _positioned(
          dx: dx,
          dy: dy,
          scale: baseScale,
          rotation: rotation,
          opacity: baseOpacity,
          child: child!,
        );
      },
    );
  }

  Widget _positioned({
    required double dx,
    required double dy,
    required double scale,
    required double rotation,
    required double opacity,
    required Widget child}) {
    final matrix = Matrix4.identity()
      ..translate(dx, dy)
      ..rotateZ(rotation)
      ..scale(scale);
    return Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: Transform(
        transform: matrix,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _InsightCard extends StatefulWidget {
  final _CommunityInsight data;
  final double width;
  final bool interactive;

  const _InsightCard({
    Key? key,
    required this.data,
    required this.width,
    required this.interactive}) : super(key: key);

  @override
  State<_InsightCard> createState() => _InsightCardState();
}

class _InsightCardState extends State<_InsightCard> {
  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final d = widget.data;
    return Container(
      width: widget.width,
      height: 200,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: d.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white.withValues(alpha: 0.9),
                child: Icon(
                  Icons.person,
                  size: 18,
                  color: Colors.black.withValues(alpha: 0.4),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.name,
                      style: GoogleFonts.roboto(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                    Text(
                      d.role,
                      style: GoogleFonts.roboto(
                        fontSize: 11,
                        color: Colors.black.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: widget.interactive
                    ? () => setState(() {
                        d.liked = !d.liked;
                      })
                    : null,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Icon(
                    d.liked ? Icons.favorite : Icons.favorite_border,
                    size: 16,
                    color: d.liked
                        ? const Color(0xFFFC5C82)
                        : const Color(0xFF6B9BFA),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Text(
              d.question,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.roboto(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                height: 1.28,
                color: const Color(0xFF2D1B14),
              ),
            ),
          ),
          Text(
            "${d.answers}  •  ${d.views}",
            style: GoogleFonts.roboto(
              fontSize: 11,
              color: Colors.black.withValues(alpha: 0.45),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: d.tags
                .map(
                  (t) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      t,
                      style: GoogleFonts.roboto(
                        fontSize: 11,
                        color: Colors.black.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------


// ------------------------------------------------------------------
// Clinical self-assessment cards
// ------------------------------------------------------------------

class _AssessmentData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final void Function(BuildContext) onTap;
  final String? lastResult;
  final DateTime? lastTaken;

  _AssessmentData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.onTap,
    this.lastResult,
    this.lastTaken});
}

class _AssessmentCard extends StatelessWidget {
  final _AssessmentData data;
  const _AssessmentCard({required this.data});

  String _formatDate(DateTime d) {
    final diff = DateTime.now().difference(d).inDays;
    if (diff <= 0) return "today";
    if (diff == 1) return "1 day ago";
    if (diff < 30) return "$diff days ago";
    return "${(diff / 30).floor()} mo ago";
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final taken = data.lastTaken != null;
    return Container(
      width: 240,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 126,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(color: data.accent.withValues(alpha: 0.06)),
                CustomPaint(
                  painter: _GridPainter(
                    color: data.accent.withValues(alpha: 0.14),
                  ),
                ),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          data.accent,
                          data.accent.withValues(alpha: 0.7),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: data.accent.withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(data.icon, color: Colors.white, size: 30),
                  ),
                ),
                if (taken)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 12,
                            color: data.accent,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            "Taken",
                            style: GoogleFonts.roboto(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: data.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D1B14),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    fontSize: 11.5,
                    color: const Color(0xFFA89B94),
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 14,
                  child: taken
                      ? Text(
                          "${data.lastResult ?? ''} · ${_formatDate(data.lastTaken!)}",
                          style: GoogleFonts.roboto(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: data.accent,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => data.onTap(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: taken ? Colors.white : data.accent,
                      foregroundColor: taken ? data.accent : Colors.white,
                      side: taken
                          ? BorderSide(
                              color: data.accent.withValues(alpha: 0.4),
                            )
                          : null,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      taken ? "Retake Test" : "Take Test",
                      style: GoogleFonts.roboto(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final Color color;
  _GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const step = 20.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) =>
      oldDelegate.color != color;
}

// ------------------------------------------------------------------
// Photo-style category cards (image feed style)
// ------------------------------------------------------------------

class _PhotoCardData {
  final String title;
  final IconData icon;
  final List<Color> gradient;
  final String? featuredImage;
  final Map<String, dynamic> rawData;
  _PhotoCardData(
    this.title,
    this.icon,
    this.gradient,
    this.rawData, {
    this.featuredImage});
}

// ------------------------------------------------------------------
// Doctor Q&A ("Ask the Experts") cards
// ------------------------------------------------------------------

class _DoctorQna {
  final String doctorName;
  final String specialty;
  final String question;
  final String snippet;
  _DoctorQna(this.doctorName, this.specialty, this.question, this.snippet);
}

List<_DoctorQna> _seedDoctorQna() => [
  _DoctorQna(
    "Dr. Anika Rao",
    "OB-GYN",
    "Is spotting between periods always a concern?",
    "Not always — but if it happens repeatedly, it's worth tracking and mentioning at your next visit.",
  ),
  _DoctorQna(
    "Dr. Farah Iqbal",
    "Endocrinologist",
    "Can stress really delay ovulation?",
    "Yes — cortisol can suppress the hormones that trigger ovulation, especially under sustained stress.",
  ),
  _DoctorQna(
    "Dr. Meera Nair",
    "Reproductive Health",
    "What's a normal luteal phase length?",
    "Typically 11 to 17 days. Consistently shorter phases can sometimes affect fertility.",
  ),
];

class _DoctorQnaCard extends StatelessWidget {
  final _DoctorQna data;
  const _DoctorQnaCard({required this.data});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF2E7EB)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D1B14).withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEF4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Q',
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFFC5C82),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  data.question,
                  style: GoogleFonts.roboto(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2D1B14),
                    height: 1.32,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            data.snippet,
            style: GoogleFonts.roboto(
              fontSize: 13.2,
              color: const Color(0xFF6B5E59),
              height: 1.48,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF4EAEF)),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF7F6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.medical_services_rounded,
                  size: 15,
                  color: Color(0xFF3DA6A6),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.doctorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.roboto(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                    Text(
                      data.specialty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.roboto(
                        fontSize: 11,
                        color: const Color(0xFF9A8C86),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF6F1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      size: 12,
                      color: Color(0xFF34B7A7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Verified',
                      style: GoogleFonts.roboto(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF34B7A7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ArticleData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Map<String, dynamic> rawData;

  _ArticleData(this.title, this.subtitle, this.icon, this.color, this.rawData);
}

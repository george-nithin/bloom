import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:animate_do/animate_do.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../state/bloom_state.dart';
import '../assessments/screens/assessment_intro_page.dart';
import 'act_self_assessment.dart';
import '../assessments/repository/pcos_assessment.dart';
import '../assessments/repository/pcod_assessment.dart';
import '../assessments/repository/endometriosis_assessment.dart';
import '../assessments/repository/pmdd_assessment.dart';

import 'act_insight_view.dart';
import 'act_insight_search.dart';
import '../reports/act_lab_report_analyzer.dart';
import '../../widgets/ad_banner_widget.dart';
import '../../widgets/ad_video_button_widget.dart';
import 'package:shimmer/shimmer.dart';
import 'act_category_grid.dart';
import 'package:provider/provider.dart';

class InsightsTab extends StatefulWidget {

  const InsightsTab({Key? key}) : super(key: key);

  @override
  State<InsightsTab> createState() => _InsightsTabState();
}

class _InsightsTabState extends State<InsightsTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  // ── Static Cache ────────────────────────────────────────────────
  static List<_CommunityInsight>? _cachedCommunityInsights;
  static List<Map<String, dynamic>>? _cachedPhotoCardSections;
  static List<Map<String, dynamic>>? _cachedArticleSections;
  static List<_DoctorQna>? _cachedDoctorQnas;
  static String? _cachedUserPhase;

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
    
    // Use cache if available and phase hasn't changed
    if (_cachedUserPhase == _userPhase &&
        _cachedCommunityInsights != null &&
        _cachedPhotoCardSections != null &&
        _cachedArticleSections != null &&
        _cachedDoctorQnas != null) {
      _communityInsights = _cachedCommunityInsights!;
      _photoCardSections = _cachedPhotoCardSections!;
      _articleSections = _cachedArticleSections!;
      _doctorQnas = _cachedDoctorQnas!;
      _loading = false;
    } else {
      _fetchInsightData();
    }
  }

  Future<void> _fetchInsightData() async {
    try {
      final client = Supabase.instance.client;

      // 1. Fetch categories
      final categoriesRes = await client
          .from('insight_category')
          .select('*')
          .order('order_index', ascending: true);
      debugPrint(
        '[Insights] categories fetched: ${(categoriesRes as List).length}',
      );

      final categories = (categoriesRes).cast<Map<String, dynamic>>();

      // 2. Community insights
      final communityRes = await client
          .from('community_insight')
          .select('*')
          .order('created_at', ascending: false)
          .limit(20);
      debugPrint(
        '[Insights] community_insight fetched: ${(communityRes as List).length}',
      );

      // 3. Photo cards
      final photoRes = await client
          .from('insight_photo_card')
          .select('*')
          .order('created_at', ascending: false);
      debugPrint(
        '[Insights] insight_photo_card fetched: ${(photoRes as List).length}',
      );

      // 4. Articles
      final articleRes = await client
          .from('insight_article')
          .select('*')
          .order('created_at', ascending: false);
      debugPrint(
        '[Insights] insight_article fetched: ${(articleRes as List).length}',
      );

      // 5. Doctor Q&As
      final doctorRes = await client
          .from('doctor_qna')
          .select('*')
          .order('created_at', ascending: false)
          .limit(10);
      debugPrint(
        '[Insights] doctor_qna fetched: ${(doctorRes as List).length}',
      );

      // Parse community insights
      final communityList = (communityRes as List).cast<Map<String, dynamic>>();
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
      final photoItems = (photoRes as List).cast<Map<String, dynamic>>();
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
        photoByCategory
            .putIfAbsent(catId, () => [])
            .add(
              _PhotoCardData(
                item['title'] ?? 'Untitled',
                Icons.image_rounded, // fallback icon
                grad,
                item,
                featuredImage: item['featured_image']?.toString(),
              ),
            );
      }

      // Group articles by category
      final articleItems = (articleRes as List).cast<Map<String, dynamic>>();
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
      final List<Map<String, dynamic>> photoSections = [];
      final List<Map<String, dynamic>> articleSections = [];

      for (final cat in categories) {
        final catId = cat['id'].toString();
        final catTitle = cat['title']?.toString() ?? '';
        final sectionType = cat['section_type']?.toString() ?? '';

        // Phase filtering: the category's phases array must contain the user's current phase.
        // If the array is null / empty we treat it as "show to all".
        final rawPhases = cat['phases'];
        List<String> catPhases = [];
        if (rawPhases is List) {
          catPhases = rawPhases.map((e) => e.toString()).toList();
        } else if (rawPhases is String) {
          final clean = rawPhases.replaceAll(RegExp(r'[\{\}\[\]"]'), '');
          catPhases = clean.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        }
        
        // If phases is completely null, default to showing to everyone (fallback).
        // If phases is an empty list, it means the admin unchecked all phases, so show to no one.
        final bool phaseMatches = rawPhases == null ? true : catPhases.contains(_userPhase);
        if (!phaseMatches) continue;

        if (photoByCategory.containsKey(catId)) {
          photoSections.add({
            'title': catTitle,
            'items': photoByCategory[catId]!});
        }
        if (articleByCategory.containsKey(catId)) {
          articleSections.add({
            'title': catTitle,
            'subtitle': cat['subtitle']?.toString() ?? '',
            'items': articleByCategory[catId]!});
        }
      }

      // Fallback: add uncategorised items
      if (photoByCategory.containsKey('uncategorised') &&
          photoByCategory['uncategorised']!.isNotEmpty) {
        photoSections.add({
          'title': 'Explore',
          'items': photoByCategory['uncategorised']!});
      }
      if (articleByCategory.containsKey('uncategorised') &&
          articleByCategory['uncategorised']!.isNotEmpty) {
        articleSections.add({
          'title': 'Articles',
          'subtitle': '',
          'items': articleByCategory['uncategorised']!});
      }

      // Parse doctor Q&As
      final doctorList = (doctorRes as List).cast<Map<String, dynamic>>();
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
          
          // Update static cache
          _cachedCommunityInsights = _communityInsights;
          _cachedPhotoCardSections = _photoCardSections;
          _cachedArticleSections = _articleSections;
          _cachedDoctorQnas = _doctorQnas;
          _cachedUserPhase = _userPhase;
        });
      }
    } catch (e) {
      debugPrint('InsightsTab: error fetching data: $e');
      // Fall back to seed data gracefully
      if (mounted) {
        setState(() {
          _communityInsights = _seedInsights();
          _doctorQnas = _seedDoctorQna();
          _loading = false;
        });
      }
    }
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

    return Stack(
      children: [
        SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 150, top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: FadeInDown(
                  duration: const Duration(milliseconds: 500),
                  child: const _AestheticSearchBar(),
                ),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "DAILY INSIGHTS",
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: const Color(0xFFA89B94),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFC5C82).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.trending_up_rounded,
                            size: 12,
                            color: const Color(0xFFFC5C82),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "Trending",
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFFC5C82),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // ── Phase context pill ───────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _PhasePill(phase: _userPhase),
              ),
              const SizedBox(height: 14),

              // ── Community Insight Stack (real or seed fallback) ──
              if (_communityInsights.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: FadeInDown(
                    duration: const Duration(milliseconds: 600),
                    child: _SwipeableInsightStack(insights: _communityInsights),
                  ),
                ),

              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: ZoomIn(
                  duration: const Duration(milliseconds: 600),
                  child: _buildLabReportWidget(context),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: AdVideoButtonWidget(
                  title: "Watch Video Ad to Unlock All Health Reports 🎬",
                  onRewardUnlocked: () {},
                ),
              ),
              const SizedBox(height: 30),
              FadeInUp(
                duration: const Duration(milliseconds: 650),
                child: _buildAssessmentSection(context),
              ),
              const SizedBox(height: 32),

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
        const Positioned(left: 0, right: 0, bottom: 0, child: _StickyAdBar()),
      ],
    );
  }

  Widget _buildLabReportWidget(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LabReportAnalyzerScreen(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF8F6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFCDEBE3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF34B7A7), Color(0xFF6FD3C4)],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.biotech_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        "Lab & Medical OCR",
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1F3D38),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "AI",
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF34B7A7),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Scan blood reports for instant insights",
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: const Color(0xFF5C7C76),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: Color(0xFF34B7A7),
            ),
          ],
        ),
      ),
    );
  }

    Widget _buildAssessmentSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Featured banner (matches "Irregular cycle?" design) ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ActSelfAssessment(),
              ),
            ),
            child: Container(
              height: 148,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  colors: [Color(0xFF4DBDB5), Color(0xFF6FD3C4)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4DBDB5).withOpacity(0.32),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  // Decorative circles
                  Positioned(
                    left: -18,
                    top: -18,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    bottom: -28,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  // Clipboard icon on the right
                  Positioned(
                    right: 18,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.assignment_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    ),
                  ),
                  // Text content
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 100, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Irregular cycle?",
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Up to 70% of women with PCOS may not realize they have it",
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.88),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Text(
                            "Start test",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF2D9E96),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDoctorQnaHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Ask the Experts",
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D1B14),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Real questions, answered by real doctors",
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: const Color(0xFFA89B94),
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
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D1B14),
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
                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFFFC5C82)),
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
          height: 195,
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
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => InsightViewScreen(
              allInsights: allItems?.map((e) => e.rawData).toList() ?? [item.rawData],
              initialIndex: index,
            ),
          ),
        );
      },
      child: Container(
        width: 168,
        margin: const EdgeInsets.only(right: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                height: 132,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: item.gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: item.featuredImage != null && item.featuredImage!.isNotEmpty
                    ? (item.featuredImage!.toLowerCase().endsWith('.svg')
                        ? SvgPicture.network(
                            item.featuredImage!,
                            fit: BoxFit.cover,
                            placeholderBuilder: (_) => Center(
                              child: Icon(
                                item.icon,
                                size: 44,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          )
                        : CachedNetworkImage(
                            imageUrl: item.featuredImage!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Center(
                              child: CircularProgressIndicator(
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                            errorWidget: (_, __, ___) => Center(
                              child: Icon(
                                item.icon,
                                size: 44,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ))
                    : Center(
                        child: Icon(
                          item.icon,
                          size: 44,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF2D1B14),
                height: 1.25,
              ),
            ),
          ],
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D1B14),
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFFA89B94),
                      ),
                    ),
                  ],
                ],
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
                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFFFC5C82)),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_rounded, size: 16, color: Color(0xFFFC5C82)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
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
              return _buildArticleCard(articles[index], index: index, allItems: articles);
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
              style: GoogleFonts.inter(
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

  Widget _buildArticleCard(_ArticleData article, {int index = 0, List<_ArticleData>? allItems}) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => InsightViewScreen(
              allInsights: allItems?.map((e) => e.rawData).toList() ?? [article.rawData],
              initialIndex: index,
            ),
          ),
        );
      },
      child: Container(
        width: 240,
        margin: const EdgeInsets.only(right: 16, bottom: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: article.color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(article.icon, color: article.color, size: 28),
            ),
            const Spacer(),
            Text(
              article.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D1B14),
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              article.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Color(0xFFA89B94)),
            ),
          ],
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
            style: GoogleFonts.inter(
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
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xFFFFF6F8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFFFFE1E9), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFC5C82).withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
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
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFC5C82), Color(0xFFFF8DA9)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.search_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Search symptoms, articles, topics...",
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 13.5,
                      color: const Color(0xFFA89B94),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  Icons.tune_rounded,
                  size: 20,
                  color: const Color(0xFFFC5C82).withValues(alpha: 0.6),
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
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                    Text(
                      d.role,
                      style: GoogleFonts.inter(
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
              style: GoogleFonts.inter(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                height: 1.28,
                color: const Color(0xFF2D1B14),
              ),
            ),
          ),
          Text(
            "${d.answers}  •  ${d.views}",
            style: GoogleFonts.inter(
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
                      style: GoogleFonts.inter(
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
// Sticky bottom ad bar
// ------------------------------------------------------------------

class _StickyAdBar extends StatelessWidget {
  const _StickyAdBar();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: const AdBannerWidget(),
    );
  }
}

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
                            style: GoogleFonts.inter(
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
                  style: GoogleFonts.inter(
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
                  style: GoogleFonts.inter(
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
                          style: GoogleFonts.inter(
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
                      style: GoogleFonts.inter(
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
        border: Border.all(color: const Color(0xFFF2E9E6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.question,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D1B14),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            data.snippet,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: const Color(0xFF7A6F6A),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: const Color(
                  0xFF6B9BFA,
                ).withValues(alpha: 0.15),
                child: const Icon(
                  Icons.medical_services_rounded,
                  size: 14,
                  color: Color(0xFF6B9BFA),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.doctorName,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                    Text(
                      data.specialty,
                      style: GoogleFonts.inter(
                        fontSize: 10.5,
                        color: const Color(0xFFA89B94),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                    const SizedBox(width: 3),
                    Text(
                      "Answered",
                      style: GoogleFonts.inter(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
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

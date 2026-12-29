import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../theme/bloom_theme.dart';
import 'act_insight_view.dart';
import 'insight_access_gate.dart';
import 'frag_insights.dart';

class InsightSearchScreen extends StatefulWidget {
  /// Optional preloaded items (primarily for testing or pre-filtered entry).
  final List<Map<String, dynamic>>? initialItems;

  const InsightSearchScreen({super.key, this.initialItems});

  static const int pageSize = 16;

  @override
  State<InsightSearchScreen> createState() => _InsightSearchScreenState();
}

class _InsightSearchScreenState extends State<InsightSearchScreen> {
  static List<Map<String, dynamic>>? _cachedBrowseItems;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  bool _isLoading = false;
  List<Map<String, dynamic>> _allResults = [];
  int _currentPage = 1;

  int get _totalPages => _allResults.isEmpty
      ? 1
      : (_allResults.length / InsightSearchScreen.pageSize).ceil();

  List<Map<String, dynamic>> get _pageItems {
    if (_allResults.isEmpty) return const [];
    final start = (_currentPage - 1) * InsightSearchScreen.pageSize;
    final end = (start + InsightSearchScreen.pageSize)
        .clamp(0, _allResults.length);
    if (start >= _allResults.length) return const [];
    return _allResults.sublist(start, end);
  }

  int _searchRequestId = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialItems != null) {
      _allResults = List<Map<String, dynamic>>.from(widget.initialItems!);
    } else if (_cachedBrowseItems != null && _cachedBrowseItems!.isNotEmpty) {
      _allResults = List<Map<String, dynamic>>.from(_cachedBrowseItems!);
    } else {
      _loadDefaultArticles();
    }
  }

  Future<void> _loadDefaultArticles() async {
    final reqId = ++_searchRequestId;
    setState(() => _isLoading = true);
    try {
      final supabase = Supabase.instance.client;
      final responses = await Future.wait([
        supabase
            .from('insight_article')
            .select('*')
            .order('created_at', ascending: false)
            .limit(300),
        supabase
            .from('insight_photo_card')
            .select('*')
            .order('created_at', ascending: false)
            .limit(300),
      ]);
      if (!mounted || reqId != _searchRequestId) return;

      final combined = _combineResults(
        articles: responses[0] as List,
        photoCards: responses[1] as List,
      );
      _cachedBrowseItems = combined;

      setState(() {
        _allResults = combined;
        _currentPage = 1;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Default article load error: $e');
      if (mounted && reqId == _searchRequestId) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<Map<String, dynamic>> _combineResults({
    required List<dynamic> articles,
    required List<dynamic> photoCards,
  }) {
    final List<Map<String, dynamic>> combined = [];
    for (final item in articles) {
      final map = Map<String, dynamic>.from(item as Map);
      map['type'] = 'article';
      combined.add(map);
    }
    for (final item in photoCards) {
      final map = Map<String, dynamic>.from(item as Map);
      map['type'] = 'photo_card';
      combined.add(map);
    }
    return combined;
  }

  void _onQueryChanged(String val) {
    _debounce?.cancel();
    setState(() {}); // refresh clear icon
    _debounce = Timer(const Duration(milliseconds: 250), () {
      _performSearch(val);
    });
  }

  Future<void> _performSearch(String query) async {
    final reqId = ++_searchRequestId;
    final trimmed = query.trim();

    // If initialItems were injected, filter locally
    if (widget.initialItems != null) {
      final lower = trimmed.toLowerCase();
      final filtered = lower.isEmpty
          ? List<Map<String, dynamic>>.from(widget.initialItems!)
          : widget.initialItems!.where((item) {
              final t = (item['title'] ?? '').toString().toLowerCase();
              final d = (item['desc'] ?? item['subtitle'] ?? '')
                  .toString()
                  .toLowerCase();
              return t.contains(lower) || d.contains(lower);
            }).toList();
      if (mounted && reqId == _searchRequestId) {
        setState(() {
          _allResults = filtered;
          _currentPage = 1;
          _isLoading = false;
        });
      }
      return;
    }

    if (trimmed.isEmpty) {
      if (_cachedBrowseItems != null) {
        setState(() {
          _allResults = List<Map<String, dynamic>>.from(_cachedBrowseItems!);
          _currentPage = 1;
          _isLoading = false;
        });
      } else {
        await _loadDefaultArticles();
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;
      final safe = trimmed.replaceAll(',', ' ').replaceAll('%', '');
      final responses = await Future.wait([
        supabase
            .from('insight_article')
            .select('*')
            .or('title.ilike.%$safe%,subtitle.ilike.%$safe%')
            .limit(300),
        supabase
            .from('insight_photo_card')
            .select('*')
            .or('title.ilike.%$safe%,subtitle.ilike.%$safe%')
            .limit(300),
      ]);
      if (!mounted || reqId != _searchRequestId) return;

      final combined = _combineResults(
        articles: responses[0] as List,
        photoCards: responses[1] as List,
      );

      setState(() {
        _allResults = combined;
        _currentPage = 1;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Search error: $e');
      if (mounted && reqId == _searchRequestId) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _goToPage(int page) {
    final clamped = page.clamp(1, _totalPages);
    if (clamped == _currentPage) return;
    setState(() => _currentPage = clamped);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pageItems = _pageItems;
    final startIdx = _allResults.isEmpty
        ? 0
        : ((_currentPage - 1) * InsightSearchScreen.pageSize) + 1;
    final endIdx = startIdx == 0 ? 0 : startIdx + pageItems.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: BloomColors.primary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _searchController,
          autofocus: widget.initialItems == null,
          style: GoogleFonts.roboto(
            fontSize: 15,
            color: BloomColors.textDark,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: 'Search symptoms, articles, topics...',
            hintStyle: GoogleFonts.roboto(
              fontSize: 14,
              color: const Color(0xFFA89B94),
            ),
            border: InputBorder.none,
          ),
          onChanged: _onQueryChanged,
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(
                Icons.close_rounded,
                color: Color(0xFFA89B94),
                size: 20,
              ),
              onPressed: () {
                _searchController.clear();
                _performSearch('');
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: BloomColors.primary,
                strokeWidth: 2,
              ),
            )
          : _allResults.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _searchController.text.trim().isNotEmpty
                          ? "No results found for '${_searchController.text.trim()}'"
                          : 'No articles available right now.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        color: const Color(0xFFA89B94),
                      ),
                    ),
                  ),
                )
              : Column(
                  children: [
                    // Subtle result count + page status strip
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Showing $startIdx–$endIdx of ${_allResults.length} articles',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.roboto(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: BloomColors.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEFF4),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Page $_currentPage of $_totalPages',
                              style: GoogleFonts.roboto(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: BloomColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 16 articles per page list
                    Expanded(
                      child: AnimationLimiter(
                        key: ValueKey<int>(_currentPage),
                        child: ListView.builder(
                          controller: _scrollController,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          itemCount: pageItems.length,
                          itemBuilder: (context, index) {
                            final item = pageItems[index];
                            final isPhotoCard = item['type'] == 'photo_card';
                            final title =
                                (item['title'] ?? 'Untitled').toString();
                            final desc =
                                (item['desc'] ?? item['subtitle'] ?? '')
                                    .toString();
                            final featuredImage =
                                item['featured_image']?.toString();
                            final resolvedThumb =
                                InsightsTab.resolvePhotoImageUrl(
                              title,
                              featuredImage,
                            );

                            return AnimationConfiguration.staggeredList(
                              position: index,
                              duration: const Duration(milliseconds: 280),
                              child: SlideAnimation(
                                verticalOffset: 14.0,
                                child: FadeInAnimation(
                                  child: GestureDetector(
                                    onTap: () {
                                      final enriched =
                                          Map<String, dynamic>.from(item);
                                      if (featuredImage == null ||
                                          featuredImage.trim().isEmpty) {
                                        enriched['featured_image'] =
                                            resolvedThumb;
                                      }
                                      InsightAccessGate.openInsight(
                                        context,
                                        onAllowed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => InsightViewScreen(
                                                insightData: enriched,
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: const Color(0xFFF2E8EC),
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.03),
                                            blurRadius: 8,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            child: Container(
                                              width: 54,
                                              height: 54,
                                              color: isPhotoCard
                                                  ? const Color(0xFFFFF0F3)
                                                  : const Color(0xFFF3F0FF),
                                              child: CachedNetworkImage(
                                                imageUrl: resolvedThumb,
                                                fit: BoxFit.cover,
                                                placeholder: (_, __) => Center(
                                                  child: Icon(
                                                    isPhotoCard
                                                        ? Icons.image_rounded
                                                        : Icons.article_rounded,
                                                    color: isPhotoCard
                                                        ? BloomColors.primary
                                                        : const Color(
                                                            0xFF8A5CFC,
                                                          ),
                                                    size: 22,
                                                  ),
                                                ),
                                                errorWidget: (_, __, ___) =>
                                                    Center(
                                                  child: Icon(
                                                    isPhotoCard
                                                        ? Icons.image_rounded
                                                        : Icons.article_rounded,
                                                    color: isPhotoCard
                                                        ? BloomColors.primary
                                                        : const Color(
                                                            0xFF8A5CFC,
                                                          ),
                                                    size: 22,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  title,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts.roboto(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: BloomColors.textDark,
                                                  ),
                                                ),
                                                if (desc.isNotEmpty) ...[
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    desc,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: GoogleFonts.roboto(
                                                      fontSize: 12,
                                                      color: const Color(
                                                        0xFFA89B94,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.arrow_forward_ios_rounded,
                                            size: 14,
                                            color: Color(0xFFD4CBC6),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    // Pagination Bar (shown whenever there are multiple pages)
                    if (_totalPages > 1)
                      SafeArea(
                        top: false,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            border: Border(
                              top: BorderSide(color: Color(0xFFF2E6EA)),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _PageNavButton(
                                key: const ValueKey('search_prev_page_btn'),
                                icon: Icons.chevron_left_rounded,
                                label: 'Previous',
                                enabled: _currentPage > 1,
                                onTap: () => _goToPage(_currentPage - 1),
                              ),
                              Flexible(
                                child: Text(
                                  '$_currentPage / $_totalPages',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.roboto(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: BloomColors.textDark,
                                  ),
                                ),
                              ),
                              _PageNavButton(
                                key: const ValueKey('search_next_page_btn'),
                                icon: Icons.chevron_right_rounded,
                                label: 'Next',
                                iconAfter: true,
                                enabled: _currentPage < _totalPages,
                                onTap: () => _goToPage(_currentPage + 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}

class _PageNavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final bool iconAfter;
  final VoidCallback onTap;

  const _PageNavButton({
    super.key,
    required this.icon,
    required this.label,
    required this.enabled,
    this.iconAfter = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = enabled ? BloomColors.primary : const Color(0xFFC4B6BC);
    final bg = enabled ? const Color(0xFFFFEFF4) : const Color(0xFFF5F1F3);

    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!iconAfter) ...[
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: GoogleFonts.roboto(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
            if (iconAfter) ...[
              const SizedBox(width: 4),
              Icon(icon, size: 18, color: fg),
            ],
          ],
        ),
      ),
    );
  }
}

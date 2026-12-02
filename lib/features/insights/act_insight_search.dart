import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'act_insight_view.dart';
import '../../theme/bloom_theme.dart';

class InsightSearchScreen extends StatefulWidget {
  const InsightSearchScreen({Key? key}) : super(key: key);

  @override
  State<InsightSearchScreen> createState() => _InsightSearchScreenState();
}

class _InsightSearchScreenState extends State<InsightSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = false;
  List<Map<String, dynamic>> _results = [];

  void _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final supabase = Supabase.instance.client;
      
      // Search photo cards
      final photoRes = await supabase
          .from('insight_photo_card')
          .select('*')
          .ilike('title', '%$query%')
          .limit(10);
          
      // Search articles
      final articleRes = await supabase
          .from('insight_article')
          .select('*')
          .ilike('title', '%$query%')
          .limit(10);
          
      final List<Map<String, dynamic>> combined = [];
      
      for (var item in (photoRes as List)) {
        final map = Map<String, dynamic>.from(item);
        map['type'] = 'photo_card';
        combined.add(map);
      }
      
      for (var item in (articleRes as List)) {
        final map = Map<String, dynamic>.from(item);
        map['type'] = 'article';
        combined.add(map);
      }
      
      final res = combined;
          
      if (mounted) {
        setState(() {
          _results = List<Map<String, dynamic>>.from(res);
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Search error: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFFFC5C82)),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: GoogleFonts.roboto(
            fontSize: 15,
            color: const Color(0xFF2D1B14),
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: "Search symptoms, articles, topics...",
            hintStyle: GoogleFonts.roboto(
              fontSize: 14,
              color: const Color(0xFFA89B94),
            ),
            border: InputBorder.none,
          ),
          onChanged: (val) {
            _performSearch(val);
          },
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFC5C82),
                strokeWidth: 2,
              ),
            )
          : _results.isEmpty && _searchController.text.isNotEmpty
              ? Center(
                  child: Text(
                    "No results found for '${_searchController.text}'",
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      color: const Color(0xFFA89B94),
                    ),
                  ),
                )
              : AnimationLimiter(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final item = _results[index];
                      final isPhotoCard = item['type'] == 'photo_card';
                      final title = item['title'] ?? 'Untitled';
                      final desc = item['desc'] ?? item['subtitle'] ?? '';
                      final featuredImage = item['featured_image'];

                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 375),
                        child: SlideAnimation(
                          verticalOffset: 20.0,
                          child: FadeInAnimation(
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => InsightViewScreen(insightData: item),
                                  ),
                                );
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.04),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: isPhotoCard ? const Color(0xFFFFF0F3) : const Color(0xFFF3F0FF),
                                        borderRadius: BorderRadius.circular(12),
                                        image: featuredImage != null
                                            ? DecorationImage(
                                                image: CachedNetworkImageProvider(featuredImage),
                                                fit: BoxFit.cover,
                                              )
                                            : null,
                                      ),
                                      child: featuredImage == null
                                          ? Icon(
                                              isPhotoCard ? Icons.image_rounded : Icons.article_rounded,
                                              color: isPhotoCard ? const Color(0xFFFC5C82) : const Color(0xFF8A5CFC),
                                              size: 24,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            title,
                                            style: GoogleFonts.roboto(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF2D1B14),
                                            ),
                                          ),
                                          if (desc.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              desc,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.roboto(
                                                fontSize: 12,
                                                color: const Color(0xFFA89B94),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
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
    );
  }
}

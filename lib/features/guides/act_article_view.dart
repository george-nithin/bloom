import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/article.dart';
import '../../models/guide.dart';
import '../../theme/bloom_theme.dart';
import '../../services/analytics_service.dart';
import '../../main.dart';
import 'package:audio_service/audio_service.dart';

// Supports both old EducationalGuide and new Article
class ArticleViewScreen extends StatefulWidget {
  final Article? article;
  final EducationalGuide? guide;

  const ArticleViewScreen({Key? key, this.article, this.guide})
      : assert(article != null || guide != null, 'Must provide article or guide'),
        super(key: key);

  @override
  State<ArticleViewScreen> createState() => _ArticleViewScreenState();
}

class _ArticleViewScreenState extends State<ArticleViewScreen> {
  bool _isPlaying = false;
  bool _isPaused = false;
  String get _title => widget.article?.title ?? widget.guide?.title ?? '';
  String? get _content => widget.article?.content ?? widget.guide?.content;
  String get _category => widget.article?.category ?? widget.guide?.category ?? '';
  String? get _heroImageUrl => widget.article?.heroImageUrl;
  List<String> get _extraImages => widget.article?.extraImages ?? [];
  List<ArticleProduct> get _products => widget.article?.products ?? [];
  String? get _description => widget.article?.description;

  @override
  void initState() {
    super.initState();
    if (widget.article != null) {
      AnalyticsService.logArticleView(widget.article!.id, widget.article!.title);
    } else if (widget.guide != null) {
      AnalyticsService.logGuideView(widget.guide!.id, widget.guide!.title);
    }
    
    // Listen to audioHandler state to update UI
    audioHandler.playbackState.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
          _isPaused = !state.playing && state.processingState != AudioProcessingState.idle;
        });
      }
    });
  }

  Future<void> _speak() async {
    final text = _content ?? '';
    if (text.isNotEmpty) {
      final plainText = text.replaceAll(RegExp(r'[*#_`]'), '');
      
      // Update the media item so the notification shows the correct title
      await audioHandler.customAction('setMediaItem', {
        'id': widget.article?.id ?? widget.guide?.id ?? '1',
        'title': _title,
      });
      
      await audioHandler.customAction('speak', {'text': plainText});
    }
  }

  Future<void> _pause() async {
    await audioHandler.pause();
  }

  @override
  void dispose() {
    // Intentionally NOT stopping audioHandler here so users can
    // continue listening while navigating other parts of the app,
    // just like a premium audio player!
    super.dispose();
  }

  void _toggleAudio() {
    if (_isPlaying) {
      _pause();
    } else if (_isPaused) {
      audioHandler.play();
    } else {
      _speak();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFC3B4DB), // Soft purple matching the reference image
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top navigation
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // Hero Image Container
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      height: 320,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (_heroImageUrl != null)
                              Image.network(
                                _heroImageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _coloredHeroFallback(),
                              )
                            else
                              _coloredHeroFallback(),
                              
                            // Category Badge at top-left
                            Positioned(
                              top: 20,
                              left: 20,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  _category.isNotEmpty ? _category.toUpperCase() : "ARTICLE",
                                  style: GoogleFonts.roboto(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    color: const Color(0xFF6B4CA2),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    // Floating Quick Actions Row
                    Transform.translate(
                      offset: const Offset(0, -28),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 32),
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08), 
                              blurRadius: 15, 
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildActionButton(Icons.menu_book_rounded, 'Read', () {}),
                            _buildActionDivider(),
                            _buildActionButton(
                              _isPlaying ? Icons.pause_rounded : Icons.headset_rounded, 
                              'Listen', 
                              _toggleAudio,
                              isActive: _isPlaying,
                            ),
                            _buildActionDivider(),
                            _buildActionButton(Icons.ios_share_rounded, 'Share', () {}),
                            _buildActionDivider(),
                            _buildActionButton(Icons.bookmark_border_rounded, 'Save', () {}),
                          ],
                        ),
                      ),
                    ),
                    
                    // Main Content Card
                    Transform.translate(
                      offset: const Offset(0, -10),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(32),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06), 
                              blurRadius: 24, 
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title
                            Text(
                              _title,
                              style: GoogleFonts.roboto( // A nice serif font for article titles adds a premium feel
                                fontSize: 26, 
                                fontWeight: FontWeight.w700, 
                                color: const Color(0xFF1E1B2E), 
                                height: 1.3,
                              ),
                            ),
                            
                            const SizedBox(height: 18),
                            
                            // Doctor Verified Badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F7FF),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFFD6EFFF)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF007AFF), 
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.check, size: 14, color: Colors.white),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      "Medically reviewed by Bloom Medical Board",
                                      style: GoogleFonts.roboto(
                                        fontSize: 13, 
                                        fontWeight: FontWeight.w600, 
                                        color: const Color(0xFF0055B3),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            if (_description != null) ...[
                              const SizedBox(height: 24),
                              Text(
                                _description!,
                                style: GoogleFonts.roboto(
                                  fontSize: 16, 
                                  color: const Color(0xFF6B7280), 
                                  height: 1.6, 
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                            
                            const SizedBox(height: 28),
                            
                            // Article Body
                            if (_content != null)
                              MarkdownBody(
                                data: _content!,
                                styleSheet: MarkdownStyleSheet(
                                  p: GoogleFonts.roboto(fontSize: 15.5, color: const Color(0xFF374151), height: 1.7),
                                  h1: GoogleFonts.roboto(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF1E1B2E)),
                                  h2: GoogleFonts.roboto(fontSize: 20, fontWeight: FontWeight.w700, color: const Color(0xFF1E1B2E)),
                                  h3: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF1E1B2E)),
                                  blockquoteDecoration: BoxDecoration(
                                    color: BloomColors.primary.withValues(alpha: 0.05),
                                    border: const Border(left: BorderSide(color: BloomColors.primary, width: 4)),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  blockquote: GoogleFonts.roboto(fontSize: 15, color: const Color(0xFF6B7280), fontStyle: FontStyle.italic),
                                  listBullet: GoogleFonts.roboto(fontSize: 16, color: BloomColors.primary),
                                  strong: GoogleFonts.roboto(fontSize: 15.5, fontWeight: FontWeight.bold, color: const Color(0xFF1E1B2E)),
                                ),
                              ),

                            // Extra images gallery
                            if (_extraImages.isNotEmpty) ...[
                              const SizedBox(height: 40),
                              Text('Gallery', style: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1E1B2E))),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 180,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _extraImages.length,
                                  itemBuilder: (context, i) {
                                    return GestureDetector(
                                      onTap: () => _showImageFullscreen(context, _extraImages[i]),
                                      child: Container(
                                        width: 220,
                                        margin: const EdgeInsets.only(right: 12),
                                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
                                        clipBehavior: Clip.antiAlias,
                                        child: Image.network(
                                          _extraImages[i],
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Container(
                                            color: Colors.grey.shade100,
                                            child: const Icon(Icons.broken_image, color: Colors.grey),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],

                            // Products section
                            if (_products.isNotEmpty) ...[
                              const SizedBox(height: 40),
                              Row(
                                children: [
                                  const Icon(Icons.shopping_bag_outlined, color: BloomColors.primary, size: 22),
                                  const SizedBox(width: 10),
                                  Text('Recommended Products',
                                      style: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1E1B2E))),
                                ],
                              ),
                              const SizedBox(height: 20),
                              ..._products.map((product) => _buildProductCard(context, product)),
                            ],
                            
                            // Medical Disclaimer
                            const SizedBox(height: 40),
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFE5E7EB)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.info_outline, size: 18, color: Color(0xFF9CA3AF)),
                                      const SizedBox(width: 8),
                                      Text(
                                        "Medical Disclaimer", 
                                        style: GoogleFonts.roboto(
                                          fontWeight: FontWeight.w700, 
                                          fontSize: 13, 
                                          color: const Color(0xFF6B7280),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    "This content is for informational purposes only, compiled from available research and references on the internet. It is not a substitute for professional medical advice, diagnosis, or treatment. Always consult a healthcare provider before making medical decisions or taking any actions based on this information.",
                                    style: GoogleFonts.roboto(
                                      fontSize: 12, 
                                      color: const Color(0xFF9CA3AF), 
                                      height: 1.6,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 60), // Extra padding at the bottom
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap, {bool isActive = false}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon, 
              size: 16, 
              color: isActive ? BloomColors.primary : const Color(0xFF9CA3AF),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.roboto(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isActive ? BloomColors.primary : const Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionDivider() {
    return Container(
      height: 12,
      width: 1,
      color: const Color(0xFFE5E7EB),
    );
  }

  Widget _coloredHeroFallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFE8D5FF), Color(0xFFD4BEEB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.article_rounded, color: Colors.white, size: 64),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, ArticleProduct product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF8FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8D5FF).withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          // Product image
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: product.imageUrl != null
                ? Image.network(product.imageUrl!, width: 72, height: 72, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _productImageFallback())
                : _productImageFallback(),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: GoogleFonts.roboto(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFF1E1B2E))),
                if (product.link != null) ...[
                  const SizedBox(height: 4),
                  Text(product.link!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFF6B7280))),
                ],
              ],
            ),
          ),
          if (product.link != null)
            TextButton(
              onPressed: () async {
                final uri = Uri.tryParse(product.link!);
                if (uri != null && await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
              },
              style: TextButton.styleFrom(
                backgroundColor: BloomColors.primary.withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              child: Text('Shop', style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: BloomColors.primary, fontSize: 13)),
            ),
        ],
      ),
    );
  }

  Widget _productImageFallback() {
    return Container(
      width: 72, height: 72,
      decoration: BoxDecoration(
        color: BloomColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(Icons.shopping_bag_outlined, color: BloomColors.primary, size: 32),
    );
  }

  void _showImageFullscreen(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            Center(child: Image.network(url, fit: BoxFit.contain)),
            Positioned(
              top: 40, right: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

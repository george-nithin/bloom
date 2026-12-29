import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:bloom/widgets/ad_banner_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../main.dart';
import '../../models/article.dart';
import '../../models/guide.dart';
import '../../services/analytics_service.dart';
import '../../theme/bloom_theme.dart';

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
  final ScrollController _scrollController = ScrollController();
  StreamSubscription<PlaybackState>? _playbackSub;

  bool _isPlaying = false;
  bool _isPaused = false;
  bool _isSaved = false;
  double _readProgress = 0.0;

  String get _title => widget.article?.title ?? widget.guide?.title ?? '';
  String? get _content => widget.article?.content ?? widget.guide?.content;
  String get _category =>
      widget.article?.category ?? widget.guide?.category ?? '';
  String? get _heroImageUrl => widget.article?.heroImageUrl;
  List<String> get _extraImages => widget.article?.extraImages ?? [];
  List<ArticleProduct> get _products => widget.article?.products ?? [];
  String? get _description => widget.article?.description;

  @override
  void initState() {
    super.initState();
    if (widget.article != null) {
      AnalyticsService.logArticleView(
        widget.article!.id,
        widget.article!.title,
      );
    } else if (widget.guide != null) {
      AnalyticsService.logGuideView(widget.guide!.id, widget.guide!.title);
    }

    _scrollController.addListener(_onScroll);

    _playbackSub = audioHandler.playbackState.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
          _isPaused =
              !state.playing &&
              state.processingState != AudioProcessingState.idle;
        });
      }
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    if (max <= 0) return;
    final next = (_scrollController.offset / max).clamp(0.0, 1.0);
    if ((next - _readProgress).abs() > 0.01) {
      setState(() => _readProgress = next);
    }
  }

  int _estimateReadMinutes() {
    final text = '${_title} ${_description ?? ''} ${_content ?? ''}';
    final words = text
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    return (words / 180).ceil().clamp(1, 15);
  }

  Future<void> _speak() async {
    final text = _content ?? '';
    if (text.isNotEmpty) {
      final plainText = text.replaceAll(RegExp(r'[*#_`]'), '');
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
    _playbackSub?.cancel();
    _scrollController.dispose();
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

  void _toggleSaved() {
    setState(() => _isSaved = !_isSaved);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isSaved ? 'Saved to your reading list' : 'Removed from saved',
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        backgroundColor: BloomColors.textDark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final readMins = _estimateReadMinutes();
    final categoryLabel = _category.isNotEmpty ? _category : 'Article';

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FA),
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Collapsible Full-Bleed Editorial Hero ───────────────────
              SliverAppBar(
                expandedHeight: 296,
                pinned: true,
                stretch: true,
                elevation: 0,
                scrolledUnderElevation: 0,
                backgroundColor: Colors.white,
                leadingWidth: 58,
                leading: Padding(
                  padding: const EdgeInsets.only(left: 14, top: 6, bottom: 6),
                  child: _FrostedCircleAction(
                    icon: Icons.arrow_back_ios_new_rounded,
                    size: 16,
                    onTap: () => Navigator.pop(context),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8, top: 6, bottom: 6),
                    child: _FrostedCircleAction(
                      icon: _isPlaying
                          ? Icons.pause_rounded
                          : Icons.headphones_rounded,
                      active: _isPlaying,
                      onTap: _toggleAudio,
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(right: 14, top: 6, bottom: 6),
                    child: _FrostedCircleAction(
                      icon: _isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      active: _isSaved,
                      onTap: _toggleSaved,
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_heroImageUrl != null && _heroImageUrl!.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: _heroImageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => _coloredHeroFallback(),
                          errorWidget: (_, __, ___) => _coloredHeroFallback(),
                        )
                      else
                        _coloredHeroFallback(),

                      // Top & bottom scrim for crisp frosted buttons
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.36),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.45),
                            ],
                            stops: const [0.0, 0.45, 1.0],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),

                      // Curved cream sheet top lip seamlessly anchored to bottom
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: -1,
                        height: 26,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Color(0xFFFDF8FA),
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(28),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Editorial Article Body ──────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Meta Pills Row (Category + Read Time + Audio Listen)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEEF4),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              categoryLabel.toUpperCase(),
                              style: GoogleFonts.roboto(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: BloomColors.primary,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 14,
                                color: BloomColors.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '$readMins min read',
                                style: GoogleFonts.roboto(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: BloomColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: _toggleAudio,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: _isPlaying
                                    ? BloomColors.primary
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _isPlaying
                                      ? BloomColors.primary
                                      : const Color(0xFFEDE2E6),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 14,
                                    color: _isPlaying
                                        ? Colors.white
                                        : BloomColors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _isPlaying ? 'Playing' : 'Listen',
                                    style: GoogleFonts.roboto(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: _isPlaying
                                          ? Colors.white
                                          : BloomColors.textDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Editorial Headline
                      Text(
                        _title,
                        style: GoogleFonts.roboto(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: BloomColors.textDark,
                          height: 1.24,
                          letterSpacing: -0.5,
                        ),
                      ),

                      if (_description != null && _description!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          _description!,
                          style: GoogleFonts.roboto(
                            fontSize: 15.5,
                            color: BloomColors.textMuted,
                            height: 1.5,
                          ),
                        ),
                      ],

                      const SizedBox(height: 22),

                      // Article Markdown Content
                      if (_content != null)
                        MarkdownBody(
                          data: _content!,
                          styleSheet: MarkdownStyleSheet(
                            p: GoogleFonts.roboto(
                              fontSize: 15.5,
                              color: const Color(0xFF423632),
                              height: 1.72,
                            ),
                            h1: GoogleFonts.roboto(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: BloomColors.textDark,
                            ),
                            h2: GoogleFonts.roboto(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: BloomColors.textDark,
                            ),
                            h3: GoogleFonts.roboto(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: BloomColors.textDark,
                            ),
                            blockquoteDecoration: BoxDecoration(
                              color: BloomColors.primary.withValues(alpha: 0.05),
                              border: const Border(
                                left: BorderSide(
                                  color: BloomColors.primary,
                                  width: 4,
                                ),
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            blockquote: GoogleFonts.roboto(
                              fontSize: 15,
                              color: BloomColors.textMuted,
                              fontStyle: FontStyle.italic,
                            ),
                            listBullet: GoogleFonts.roboto(
                              fontSize: 16,
                              color: BloomColors.primary,
                            ),
                            strong: GoogleFonts.roboto(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: BloomColors.textDark,
                            ),
                          ),
                        ),

                      // Extra images gallery
                      if (_extraImages.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        Text(
                          'Gallery',
                          style: GoogleFonts.roboto(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: BloomColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 180,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _extraImages.length,
                            itemBuilder: (context, i) {
                              return GestureDetector(
                                onTap: () => _showImageFullscreen(
                                  context,
                                  _extraImages[i],
                                ),
                                child: Container(
                                  width: 220,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(0xFFF0E4E8),
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: CachedNetworkImage(
                                    imageUrl: _extraImages[i],
                                    fit: BoxFit.cover,
                                    errorWidget: (_, __, ___) => Container(
                                      color: const Color(0xFFFFEEF4),
                                      child: const Icon(
                                        Icons.broken_image_rounded,
                                        color: BloomColors.textMuted,
                                      ),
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
                        const SizedBox(height: 28),
                        Row(
                          children: [
                            const Icon(
                              Icons.shopping_bag_rounded,
                              color: BloomColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Recommended Products',
                              style: GoogleFonts.roboto(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: BloomColors.textDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ..._products.map(
                          (product) => _buildProductCard(context, product),
                        ),
                      ],

                      const SizedBox(height: 12),
                      const AdBannerWidget(),
                      const SizedBox(height: 22),

                      // Minimal Medical Disclaimer Card (matches InsightViewScreen)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFF0E4E8)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.info_outline_rounded,
                                  size: 16,
                                  color: BloomColors.textMuted,
                                ),
                                const SizedBox(width: 7),
                                Flexible(
                                  child: Text(
                                    'Medical Disclaimer',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.roboto(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                      color: BloomColors.textDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'This content is for educational purposes only and is not a substitute for professional medical advice, diagnosis, or treatment. Always consult a qualified healthcare provider with questions about your health.',
                              style: GoogleFonts.roboto(
                                fontSize: 12,
                                color: BloomColors.textMuted,
                                height: 1.55,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ── Pinned Top Reading Progress Bar ─────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: LinearProgressIndicator(
                value: _readProgress,
                minHeight: 2.5,
                backgroundColor: Colors.transparent,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  BloomColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _coloredHeroFallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFD6E2), Color(0xFFFFE9DD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.auto_stories_rounded,
          color: BloomColors.primary.withValues(alpha: 0.45),
          size: 64,
        ),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, ArticleProduct product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0E4E8)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: product.imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: product.imageUrl!,
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _productImageFallback(),
                  )
                : _productImageFallback(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: GoogleFonts.roboto(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.textDark,
                  ),
                ),
                if (product.link != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    product.link!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      color: BloomColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (product.link != null)
            TextButton(
              onPressed: () async {
                final uri = Uri.tryParse(product.link!);
                if (uri != null && await canLaunchUrl(uri)) {
                  launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFFFEEF4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
              child: Text(
                'Shop',
                style: GoogleFonts.roboto(
                  fontWeight: FontWeight.w700,
                  color: BloomColors.primary,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _productImageFallback() {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEF4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(
        Icons.shopping_bag_outlined,
        color: BloomColors.primary,
        size: 30,
      ),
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
              top: 40,
              right: 16,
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

class _FrostedCircleAction extends StatelessWidget {
  final IconData icon;
  final double size;
  final bool active;
  final VoidCallback onTap;

  const _FrostedCircleAction({
    required this.icon,
    this.size = 19,
    this.active = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: active
              ? BloomColors.primary
              : Colors.white.withValues(alpha: 0.90),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: size,
          color: active ? Colors.white : BloomColors.textDark,
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:bloom/theme/bloom_theme.dart';
import 'package:bloom/widgets/ad_banner_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../main.dart';

class InsightViewScreen extends StatefulWidget {
  final List<Map<String, dynamic>> allInsights;
  final int initialIndex;

  // Keep the old parameter for backward compatibility if called without lists
  final Map<String, dynamic>? insightData;

  const InsightViewScreen({
    super.key,
    this.allInsights = const [],
    this.initialIndex = 0,
    this.insightData,
  });

  @override
  State<InsightViewScreen> createState() => _InsightViewScreenState();
}

class _InsightViewScreenState extends State<InsightViewScreen> {
  late int _currentIndex;
  late List<Map<String, dynamic>> _insights;
  final ScrollController _scrollController = ScrollController();
  StreamSubscription<PlaybackState>? _playbackSub;

  bool _isPlaying = false;
  bool _isPaused = false;
  bool _isSaved = false;
  double _readProgress = 0.0;

  @override
  void initState() {
    super.initState();
    if (widget.insightData != null && widget.allInsights.isEmpty) {
      _insights = [widget.insightData!];
      _currentIndex = 0;
    } else {
      _insights = widget.allInsights;
      _currentIndex = widget.initialIndex;
    }

    _scrollController.addListener(_onScroll);

    _playbackSub = audioHandler.playbackState.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
          _isPaused =
              !state.playing && state.processingState != AudioProcessingState.idle;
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

  int _estimateReadMinutes(Map<String, dynamic> data) {
    final buffer = StringBuffer();
    buffer.write('${data['title'] ?? ''} ');
    buffer.write('${data['subtitle'] ?? ''} ');
    final blocks = data['content_blocks'] as List<dynamic>? ?? [];
    for (final b in blocks) {
      if (b is Map) {
        buffer.write('${b['heading'] ?? ''} ');
        buffer.write('${b['description'] ?? ''} ');
      }
    }
    final words = buffer
        .toString()
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    return (words / 180).ceil().clamp(1, 15);
  }

  Future<void> _speak() async {
    final insightData = _insights[_currentIndex];
    final contentBlocks = insightData['content_blocks'] as List<dynamic>? ?? [];
    final title = insightData['title']?.toString() ?? 'Insight';

    final buffer = StringBuffer('$title. ');
    for (final block in contentBlocks) {
      if (block is Map<String, dynamic>) {
        if (block['heading'] != null) buffer.write('${block['heading']}. ');
        if (block['description'] != null) {
          buffer.write('${block['description']} ');
        }
      }
    }

    final plainText = buffer.toString().replaceAll(RegExp(r'[*#_`]'), '');
    if (plainText.trim().isNotEmpty) {
      await audioHandler.customAction('setMediaItem', {
        'id': 'insight_$_currentIndex',
        'title': title,
      });
      await audioHandler.customAction('speak', {'text': plainText});
    }
  }

  Future<void> _pause() async {
    await audioHandler.pause();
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
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isSaved ? 'Saved to your reading list' : 'Removed from saved reads',
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: BloomColors.textDark,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _goToNext() {
    if (_currentIndex < _insights.length - 1) {
      setState(() {
        _currentIndex++;
        _readProgress = 0.0;
        _isSaved = false;
      });
      audioHandler.stop();
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  void _goToPrevious() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _readProgress = 0.0;
        _isSaved = false;
      });
      audioHandler.stop();
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  @override
  void dispose() {
    _playbackSub?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_insights.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFFDF8FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: BloomColors.textDark,
              size: 18,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Text(
            'No article data available.',
            style: GoogleFonts.roboto(color: BloomColors.textMuted),
          ),
        ),
      );
    }

    final insightData = _insights[_currentIndex];
    final title = insightData['title']?.toString() ?? 'Insight';
    final subtitle = insightData['subtitle']?.toString();
    final featuredImage = insightData['featured_image']?.toString();
    final contentBlocks = insightData['content_blocks'] as List<dynamic>? ?? [];
    final String category =
        (insightData['category']?.toString().trim().isNotEmpty == true)
            ? insightData['category'].toString().trim()
            : 'Wellness Guide';
    final int readMins = _estimateReadMinutes(insightData);

    final bool hasNext = _currentIndex < _insights.length - 1;
    final bool hasPrev = _currentIndex > 0;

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
                      if (featuredImage != null && featuredImage.isNotEmpty)
                        Hero(
                          tag: 'insight_image_$featuredImage',
                          child: featuredImage.toLowerCase().endsWith('.svg')
                              ? SvgPicture.network(
                                  featuredImage,
                                  fit: BoxFit.cover,
                                  placeholderBuilder: (_) =>
                                      _coloredHeroFallback(),
                                )
                              : CachedNetworkImage(
                                  imageUrl: featuredImage,
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) =>
                                      _coloredHeroFallback(),
                                  errorWidget: (_, __, ___) =>
                                      _coloredHeroFallback(),
                                ),
                        )
                      else
                        _coloredHeroFallback(),

                      // Top subtle scrim for crisp frosted buttons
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

                      // Curved white sheet top lip seamlessly anchored to bottom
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
                              category.toUpperCase(),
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
                        title,
                        style: GoogleFonts.roboto(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: BloomColors.textDark,
                          height: 1.24,
                          letterSpacing: -0.5,
                        ),
                      ),

                      if (subtitle != null && subtitle.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          subtitle,
                          style: GoogleFonts.roboto(
                            fontSize: 15.5,
                            color: BloomColors.textMuted,
                            height: 1.5,
                          ),
                        ),
                      ],

                      const SizedBox(height: 18),

                      // Medically Reviewed Strip
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFF0E4E8)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFEEF4),
                                shape: BoxShape.circle,
                              ),
                              child: Image.asset(
                                'assets/images/logo.png',
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.verified_rounded,
                                  size: 18,
                                  color: BloomColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Medically Reviewed',
                                    style: GoogleFonts.roboto(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: BloomColors.textDark,
                                    ),
                                  ),
                                  Text(
                                    'Bloom Clinical Editorial Board',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.roboto(
                                      fontSize: 11.5,
                                      color: BloomColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.verified_rounded,
                              size: 18,
                              color: Color(0xFF34B7A7),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 26),

                      // Content Blocks
                      ...contentBlocks.map((block) {
                        if (block is! Map) return const SizedBox.shrink();
                        final heading = block['heading']?.toString();
                        final description = block['description']?.toString();
                        final image = block['image']?.toString();

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 26),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (image != null && image.isNotEmpty) ...[
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(0xFFF0E4E8),
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: image.toLowerCase().endsWith('.svg')
                                        ? SvgPicture.network(
                                            image,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            placeholderBuilder: (_) =>
                                                _coloredHeroFallback(),
                                          )
                                        : CachedNetworkImage(
                                            imageUrl: image,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            placeholder: (_, __) =>
                                                _coloredHeroFallback(),
                                            errorWidget: (_, __, ___) =>
                                                _coloredHeroFallback(),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                              if (heading != null && heading.isNotEmpty) ...[
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 4,
                                      height: 20,
                                      margin: const EdgeInsets.only(
                                        top: 3,
                                        right: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: BloomColors.primary,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        heading,
                                        style: GoogleFonts.roboto(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w800,
                                          color: BloomColors.textDark,
                                          height: 1.3,
                                          letterSpacing: -0.2,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                              ],
                              if (description != null && description.isNotEmpty)
                                Text(
                                  description,
                                  style: GoogleFonts.roboto(
                                    fontSize: 15.5,
                                    color: const Color(0xFF423632),
                                    height: 1.72,
                                  ),
                                ),
                            ],
                          ),
                        );
                      }),

                      const SizedBox(height: 8),
                      const AdBannerWidget(),
                      const SizedBox(height: 22),

                      // Next / Previous Article Navigation
                      if (_insights.length > 1) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: _ArticleNavPill(
                                  icon: Icons.arrow_back_rounded,
                                  label: 'Previous',
                                  enabled: hasPrev,
                                  onTap: _goToPrevious,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${_currentIndex + 1} / ${_insights.length}',
                              style: GoogleFonts.roboto(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: BloomColors.textMuted,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: _ArticleNavPill(
                                  icon: Icons.arrow_forward_rounded,
                                  label: 'Next',
                                  iconAfter: true,
                                  enabled: hasNext,
                                  onTap: _goToNext,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                      ],

                      // Minimal Medical Disclaimer Card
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
                              'This article is for educational awareness only and is not a substitute for professional medical advice, diagnosis, or treatment. Always consult a qualified healthcare provider with questions about your health.',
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

class _ArticleNavPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final bool iconAfter;
  final VoidCallback onTap;

  const _ArticleNavPill({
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!iconAfter) ...[
              Icon(icon, size: 17, color: fg),
              const SizedBox(width: 5),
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
              const SizedBox(width: 5),
              Icon(icon, size: 17, color: fg),
            ],
          ],
        ),
      ),
    );
  }
}

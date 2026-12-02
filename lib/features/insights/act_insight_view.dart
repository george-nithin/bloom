import 'package:flutter/material.dart';
import 'package:bloom/theme/bloom_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bloom/widgets/ad_banner_widget.dart';
import '../../main.dart';
import 'package:audio_service/audio_service.dart';

class InsightViewScreen extends StatefulWidget {
  final List<Map<String, dynamic>> allInsights;
  final int initialIndex;
  
  // Keep the old parameter for backward compatibility if called without lists
  final Map<String, dynamic>? insightData;

  const InsightViewScreen({
    Key? key,
    this.allInsights = const [],
    this.initialIndex = 0,
    this.insightData,
  }) : super(key: key);

  @override
  State<InsightViewScreen> createState() => _InsightViewScreenState();
}

class _InsightViewScreenState extends State<InsightViewScreen> {
  late int _currentIndex;
  late List<Map<String, dynamic>> _insights;
  bool _isPlaying = false;
  bool _isPaused = false;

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
    final insightData = _insights[_currentIndex];
    final contentBlocks = insightData['content_blocks'] as List<dynamic>? ?? [];
    final title = insightData['title']?.toString() ?? 'Insight';

    String fullText = "$title. ";
    for (final block in contentBlocks) {
      if (block is Map<String, dynamic>) {
        if (block['heading'] != null) fullText += "${block['heading']}. ";
        if (block['description'] != null) fullText += "${block['description']} ";
      }
    }
    
    if (fullText.isNotEmpty) {
      final plainText = fullText.replaceAll(RegExp(r'[*#_`]'), '');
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

  @override
  void dispose() {
    super.dispose();
  }

  void _goToNext() {
    if (_currentIndex < _insights.length - 1) {
      setState(() {
        _currentIndex++;
        // stop audio when switching page
        audioHandler.stop();
      });
    }
  }

  void _goToPrevious() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        // stop audio when switching page
        audioHandler.stop();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_insights.isEmpty) {
      return Scaffold(
        appBar: AppBar(backgroundColor: BloomColors.scaffoldBg, elevation: 0),
        body: const Center(child: Text("No insight data available.")),
      );
    }

    final insightData = _insights[_currentIndex];
    final title = insightData['title']?.toString() ?? 'Insight';
    final subtitle = insightData['subtitle']?.toString();
    final featuredImage = insightData['featured_image']?.toString();
    final contentBlocks = insightData['content_blocks'] as List<dynamic>? ?? [];
    final String category = insightData['category']?.toString().toUpperCase() ?? "INSIGHT";
    
    final bool hasNext = _currentIndex < _insights.length - 1;
    final bool hasPrev = _currentIndex > 0;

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
                            if (featuredImage != null && featuredImage.isNotEmpty)
                              Hero(
                                tag: 'insight_image_$featuredImage',
                                child: featuredImage.toLowerCase().endsWith('.svg')
                                    ? SvgPicture.network(
                                        featuredImage,
                                        fit: BoxFit.cover,
                                        placeholderBuilder: (_) => _coloredHeroFallback(),
                                      )
                                    : CachedNetworkImage(
                                        imageUrl: featuredImage,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => _coloredHeroFallback(),
                                        errorWidget: (context, url, error) => _coloredHeroFallback(),
                                      ),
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
                                  category,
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
                              title,
                              style: GoogleFonts.roboto( 
                                fontSize: 26, 
                                fontWeight: FontWeight.w700, 
                                color: const Color(0xFF1E1B2E), 
                                height: 1.3,
                              ),
                            ),
                            
                            if (subtitle != null && subtitle.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                subtitle,
                                style: GoogleFonts.roboto(
                                  fontSize: 16, 
                                  color: const Color(0xFF6B7280), 
                                  height: 1.5, 
                                ),
                              ),
                            ],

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
                            
                            const SizedBox(height: 28),
                            
                            // Content Blocks
                            ...contentBlocks.map((block) {
                              if (block is! Map<String, dynamic>) return const SizedBox.shrink();
                              final heading = block['heading']?.toString();
                              final description = block['description']?.toString();
                              final image = block['image']?.toString();

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 32.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (image != null && image.isNotEmpty) ...[
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(20),
                                        child: image.toLowerCase().endsWith('.svg')
                                            ? SvgPicture.network(
                                                image,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                                placeholderBuilder: (_) => _coloredHeroFallback(),
                                              )
                                            : CachedNetworkImage(
                                                imageUrl: image,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                                placeholder: (context, url) => _coloredHeroFallback(),
                                                errorWidget: (context, url, error) => _coloredHeroFallback(),
                                              ),
                                      ),
                                      const SizedBox(height: 16),
                                    ],
                                    if (heading != null && heading.isNotEmpty) ...[
                                      Text(
                                        heading,
                                        style: GoogleFonts.roboto(fontSize: 20, fontWeight: FontWeight.w700, color: const Color(0xFF1E1B2E)),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                    if (description != null && description.isNotEmpty)
                                      Text(
                                        description,
                                        style: GoogleFonts.roboto(fontSize: 15.5, color: const Color(0xFF374151), height: 1.7),
                                      ),
                                  ],
                                ),
                              );
                            }).toList(),

                            const SizedBox(height: 16),
                            const AdBannerWidget(),
                            const SizedBox(height: 24),
                            
                            // Navigation Buttons (Next / Prev)
                            if (_insights.length > 1)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  TextButton.icon(
                                    onPressed: hasPrev ? _goToPrevious : null,
                                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                                    label: Text("Previous", style: GoogleFonts.roboto(fontWeight: FontWeight.w600)),
                                    style: TextButton.styleFrom(
                                      foregroundColor: BloomColors.primary,
                                      disabledForegroundColor: Colors.grey,
                                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      backgroundColor: hasPrev ? BloomColors.primary.withValues(alpha: 0.1) : Colors.transparent,
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: hasNext ? _goToNext : null,
                                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                                    label: Text("Next", style: GoogleFonts.roboto(fontWeight: FontWeight.w600)),
                                    style: TextButton.styleFrom(
                                      foregroundColor: BloomColors.primary,
                                      disabledForegroundColor: Colors.grey,
                                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      backgroundColor: hasNext ? BloomColors.primary.withValues(alpha: 0.1) : Colors.transparent,
                                    ),
                                  ),
                                ],
                              ),
                            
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
        child: Icon(Icons.insights_rounded, color: Colors.white, size: 64),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:bloom/theme/bloom_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bloom/widgets/ad_banner_widget.dart';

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
  }

  void _goToNext() {
    if (_currentIndex < _insights.length - 1) {
      setState(() {
        _currentIndex++;
      });
    }
  }

  void _goToPrevious() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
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
    
    final bool hasNext = _currentIndex < _insights.length - 1;
    final bool hasPrev = _currentIndex > 0;

    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: BloomColors.scaffoldBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: BloomColors.textDark),
        title: Text(
          title,
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: BloomColors.textDark),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (featuredImage != null && featuredImage.isNotEmpty)
              Hero(
                tag: 'insight_image_$featuredImage',
                child: featuredImage.toLowerCase().endsWith('.svg')
                    ? SvgPicture.network(
                        featuredImage,
                        width: double.infinity,
                        height: 250,
                        fit: BoxFit.cover,
                        placeholderBuilder: (_) => SizedBox(
                          height: 250,
                          child: Center(child: CircularProgressIndicator(color: BloomColors.primary)),
                        ),
                      )
                    : CachedNetworkImage(
                        imageUrl: featuredImage,
                        width: double.infinity,
                        height: 250,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Center(
                          child: CircularProgressIndicator(color: BloomColors.primary),
                        ),
                        errorWidget: (context, url, error) => Container(
                          height: 250,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.broken_image, color: Colors.grey),
                        ),
                      ),
              ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w700, color: BloomColors.textDark),
                  ),
                  if (subtitle != null && subtitle.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(fontSize: 14, color: BloomColors.textMuted),
                    ),
                  ],
                  const SizedBox(height: 32),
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
                              borderRadius: BorderRadius.circular(16),
                              child: image.toLowerCase().endsWith('.svg')
                                  ? SvgPicture.network(
                                      image,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      placeholderBuilder: (_) => SizedBox(
                                        height: 150,
                                        child: Center(child: CircularProgressIndicator(color: BloomColors.primary)),
                                      ),
                                    )
                                  : CachedNetworkImage(
                                      imageUrl: image,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => SizedBox(
                                        height: 150,
                                        child: Center(child: CircularProgressIndicator(color: BloomColors.primary)),
                                      ),
                                      errorWidget: (context, url, error) => Container(
                                        height: 150,
                                        color: Colors.grey.shade200,
                                        child: const Icon(Icons.broken_image, color: Colors.grey),
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          if (heading != null && heading.isNotEmpty) ...[
                            Text(
                              heading,
                              style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: BloomColors.textDark),
                            ),
                            const SizedBox(height: 8),
                          ],
                          if (description != null && description.isNotEmpty)
                            Text(
                              description,
                              style: GoogleFonts.inter(fontSize: 14, color: BloomColors.textDark, height: 1.6),
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                  const SizedBox(height: 32),
                  const AdBannerWidget(),
                  const SizedBox(height: 32),
                  
                  // Next / Previous Navigation row
                  if (_insights.length > 1)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: hasPrev ? _goToPrevious : null,
                          icon: const Icon(Icons.arrow_back_rounded, size: 18),
                          label: Text("Previous", style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                          style: TextButton.styleFrom(
                            foregroundColor: BloomColors.primary,
                            disabledForegroundColor: Colors.grey,
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: hasNext ? _goToNext : null,
                          icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                          label: Text("Next", style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                          style: TextButton.styleFrom(
                            foregroundColor: BloomColors.primary,
                            disabledForegroundColor: Colors.grey,
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

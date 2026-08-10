import 'package:flutter/material.dart';
import 'package:bloom/theme/bloom_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

class InsightViewScreen extends StatelessWidget {
  final Map<String, dynamic> insightData;

  const InsightViewScreen({Key? key, required this.insightData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final title = insightData['title']?.toString() ?? 'Insight';
    final subtitle = insightData['subtitle']?.toString();
    final featuredImage = insightData['featured_image']?.toString();
    final contentBlocks = insightData['content_blocks'] as List<dynamic>? ?? [];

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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/daily_story.dart';
import '../../../theme/bloom_theme.dart';
import '../engines/story_background_engine.dart';
import '../engines/story_palette_engine.dart';
import 'story_illustration.dart';

/// Vertically oriented Daily Story thumbnail supporting both:
///   - Version 2: Native generated background + transparent cover illustration
///     + readable native Flutter title + viewed/unviewed Bloom ring.
///   - Version 1 (Legacy): Existing full-bleed cover image + scrim + title.
class StoryThumbnail extends StatelessWidget {
  final DailyStory story;
  final bool isViewed;
  final VoidCallback onTap;
  final double width;
  final double height;

  const StoryThumbnail({
    super.key,
    required this.story,
    required this.onTap,
    this.isViewed = false,
    this.width = 112,
    this.height = 142,
  });

  @override
  Widget build(BuildContext context) {
    final ringColor = isViewed
        ? BloomColors.textMuted.withValues(alpha: 0.35)
        : BloomColors.primary.withValues(alpha: 0.72);

    return Semantics(
      button: true,
      label: story.title,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: width,
          height: height,
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.all(2.2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: ringColor,
              width: isViewed ? 1.5 : 2.2,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: story.isVersion2
                ? _buildV2Thumbnail()
                : _buildLegacyThumbnail(),
          ),
        ),
      ),
    );
  }

  Widget _buildV2Thumbnail() {
    final palette = StoryPaletteEngine.resolveThumbnailPalette(story);
    final visuals = StoryPaletteEngine.buildResolvedVisuals(
      palette,
      textColorOverride: story.coverTextColor,
    );
    final hasCoverIllus =
        story.coverImageUrl != null && story.coverImageUrl!.trim().isNotEmpty;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Native generated background (zero network wait)
        StoryBackgroundEngine.buildBackground(
          palette: palette,
          style: story.backgroundStyle,
          isThumbnail: true,
        ),

        // Transparent cover illustration framed full-height so tall portrait
        // assets (e.g. 480x960 WebPs) aren't shrunk into a narrow band.
        if (hasCoverIllus)
          Positioned(
            top: 6,
            left: 2,
            right: 2,
            bottom: 6,
            child: StoryIllustration(
              imageUrl: story.coverImageUrl,
              altText: story.title,
              alignment: Alignment.topCenter,
              fit: BoxFit.contain,
              maxDecodeDimension: 420,
              accentColor: palette.accent,
            ),
          ),

        // Subtle bottom scrim so title always passes readability contrast
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.38, 0.75, 1.0],
                colors: [
                  Colors.transparent,
                  palette.dark.withValues(alpha: 0.42),
                  palette.dark.withValues(alpha: 0.82),
                ],
              ),
            ),
          ),
        ),

        // Category pill + native Flutter story title
        Padding(
          padding: const EdgeInsets.all(9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if ((story.category ?? '').trim().isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: visuals.textColor.computeLuminance() < 0.5
                        ? Colors.white.withValues(alpha: 0.78)
                        : Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    story.category!.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      color: visuals.textColor,
                      fontSize: 9.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
              Text(
                story.title,
                style: GoogleFonts.roboto(
                  color: Colors.white,
                  fontSize: 12.2,
                  fontWeight: FontWeight.w700,
                  height: 1.18,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLegacyThumbnail() {
    final hasCover =
        story.coverImageUrl != null && story.coverImageUrl!.trim().isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        image: hasCover
            ? DecorationImage(
                image: CachedNetworkImageProvider(story.coverImageUrl!),
                fit: BoxFit.cover,
              )
            : null,
        gradient: !hasCover
            ? const LinearGradient(
                colors: [
                  BloomColors.primary,
                  BloomColors.gradientBottom,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
      ),
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.18),
              Colors.black.withValues(alpha: 0.58),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if ((story.category ?? '').trim().isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.24),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  story.category!.trim(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            else
              const SizedBox.shrink(),
            Text(
              story.title,
              style: GoogleFonts.roboto(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

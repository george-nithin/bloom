import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../engines/story_palette_engine.dart';
import '../models/daily_story_slide.dart';

/// Layer 3 — Native educational content renderer for Daily Stories v2.
///
/// Renders headings, paragraphs, subheadings, bullet lists, numbered lists,
/// highlights, warnings, key takeaways, and source references independently of
/// illustration loading. Supports dynamic accessibility text scaling and
/// smooth scrolling for long content while notifying playback to pause.
class StoryContentRenderer extends StatelessWidget {
  final DailyStorySlide slide;
  final ResolvedSlideVisuals visuals;
  final String? storyCategory;
  final VoidCallback? onInteractionStart;
  final VoidCallback? onInteractionEnd;
  final bool scrollable;

  const StoryContentRenderer({
    super.key,
    required this.slide,
    required this.visuals,
    this.storyCategory,
    this.onInteractionStart,
    this.onInteractionEnd,
    this.scrollable = true,
  });

  String? _badgeLabel() {
    switch (slide.slideType) {
      case StorySlideType.tips:
        return 'PRACTICAL TIPS';
      case StorySlideType.mythFact:
        return 'MYTH VS FACT';
      case StorySlideType.warning:
        return 'IMPORTANT';
      case StorySlideType.disclaimer:
        return 'GOOD TO KNOW';
      case StorySlideType.summary:
        return 'KEY SUMMARY';
      case StorySlideType.cover:
        return (storyCategory ?? '').trim().isNotEmpty
            ? storyCategory!.trim().toUpperCase()
            : null;
      case StorySlideType.introduction:
      case StorySlideType.content:
      case StorySlideType.explanation:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColor = visuals.textColor;
    final secondaryColor = visuals.secondaryTextColor;
    final badge = _badgeLabel();
    final isCover = slide.layoutType == StoryLayoutType.titleCover ||
        slide.slideType == StorySlideType.cover;

    final children = <Widget>[];

    if (badge != null) {
      children.add(
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: visuals.surfaceTint,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: textColor.withValues(alpha: 0.22),
            ),
          ),
          child: Text(
            badge,
            style: GoogleFonts.roboto(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: textColor,
            ),
          ),
        ),
      );
    }

    if ((slide.heading ?? '').trim().isNotEmpty) {
      children.add(
        Semantics(
          header: true,
          child: Text(
            slide.heading!.trim(),
            style: GoogleFonts.roboto(
              fontSize: isCover ? 28 : 23,
              fontWeight: FontWeight.w800,
              color: textColor,
              height: 1.18,
              letterSpacing: -0.4,
            ),
          ),
        ),
      );
      children.add(const SizedBox(height: 10));
    }

    // Render structured content_blocks when valid blocks exist; otherwise fall
    // back to plain `content` without duplicating both representations.
    if (slide.hasStructuredBlocks) {
      for (final block in slide.contentBlocks) {
        children.add(_buildBlock(block, textColor, secondaryColor));
        children.add(const SizedBox(height: 10));
      }
    } else if ((slide.content ?? '').trim().isNotEmpty) {
      children.add(
        Text(
          slide.content!.trim(),
          style: GoogleFonts.roboto(
            fontSize: isCover ? 16.5 : 15.5,
            fontWeight: FontWeight.w400,
            color: secondaryColor,
            height: 1.48,
          ),
        ),
      );
      children.add(const SizedBox(height: 8));
    }

    if (slide.sourceReferences.isNotEmpty) {
      children.add(const SizedBox(height: 6));
      children.add(_buildReferences(textColor, secondaryColor));
    }

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );

    if (!scrollable) {
      return column;
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollStartNotification) {
          onInteractionStart?.call();
        } else if (notification is ScrollEndNotification) {
          onInteractionEnd?.call();
        }
        return false;
      },
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: column,
      ),
    );
  }

  Widget _buildBlock(
    StoryContentBlock block,
    Color textColor,
    Color secondaryColor,
  ) {
    switch (block.type) {
      case StoryContentBlockType.paragraph:
        return Text(
          block.text ?? '',
          style: GoogleFonts.roboto(
            fontSize: 15.5,
            color: secondaryColor,
            height: 1.48,
          ),
        );

      case StoryContentBlockType.subheading:
        return Text(
          block.text ?? block.title ?? '',
          style: GoogleFonts.roboto(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: textColor,
            height: 1.3,
          ),
        );

      case StoryContentBlockType.bulletList:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: block.items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 8, right: 10),
                    decoration: BoxDecoration(
                      color: visuals.palette.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: GoogleFonts.roboto(
                        fontSize: 15,
                        color: secondaryColor,
                        height: 1.44,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );

      case StoryContentBlockType.numberedList:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: block.items.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    margin: const EdgeInsets.only(top: 1, right: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: visuals.surfaceTint,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${entry.key + 1}',
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: GoogleFonts.roboto(
                        fontSize: 15,
                        color: secondaryColor,
                        height: 1.44,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );

      case StoryContentBlockType.highlight:
        return _buildCalloutCard(
          icon: Icons.auto_awesome_rounded,
          title: block.title,
          text: block.text,
          borderColor: visuals.palette.accent.withValues(alpha: 0.65),
          textColor: textColor,
          secondaryColor: secondaryColor,
        );

      case StoryContentBlockType.warning:
        return _buildCalloutCard(
          icon: Icons.info_outline_rounded,
          title: block.title ?? 'Important',
          text: block.text,
          borderColor: textColor.withValues(alpha: 0.45),
          textColor: textColor,
          secondaryColor: secondaryColor,
        );

      case StoryContentBlockType.takeaway:
        return _buildCalloutCard(
          icon: Icons.check_circle_outline_rounded,
          title: block.title ?? 'Key takeaway',
          text: block.text,
          borderColor: visuals.palette.accent.withValues(alpha: 0.75),
          textColor: textColor,
          secondaryColor: secondaryColor,
        );
    }
  }

  Widget _buildCalloutCard({
    required IconData icon,
    required String? title,
    required String? text,
    required Color borderColor,
    required Color textColor,
    required Color secondaryColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: visuals.surfaceTint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: textColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ((title ?? '').trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      title!.trim(),
                      style: GoogleFonts.roboto(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                  ),
                if ((text ?? '').trim().isNotEmpty)
                  Text(
                    text!.trim(),
                    style: GoogleFonts.roboto(
                      fontSize: 14.2,
                      color: secondaryColor,
                      height: 1.42,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReferences(Color textColor, Color secondaryColor) {
    return Container(
      padding: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: textColor.withValues(alpha: 0.16)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SOURCES',
            style: GoogleFonts.roboto(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
              color: secondaryColor.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 4),
          ...slide.sourceReferences.map((ref) {
            final label = (ref.publisher ?? '').isNotEmpty
                ? '${ref.title} — ${ref.publisher}'
                : ref.title;
            return Text(
              '• $label',
              style: GoogleFonts.roboto(
                fontSize: 11.5,
                color: secondaryColor.withValues(alpha: 0.8),
                height: 1.35,
              ),
            );
          }),
        ],
      ),
    );
  }
}

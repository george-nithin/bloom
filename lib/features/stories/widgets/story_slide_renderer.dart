import 'package:flutter/material.dart';
import '../engines/story_background_engine.dart';
import '../engines/story_palette_engine.dart';
import '../models/daily_story_slide.dart';
import '../models/story_background_config.dart';
import 'story_content_renderer.dart';
import 'story_illustration.dart';

/// Composes Layers 1, 2, and 3 for a single Daily Stories v2 slide:
///   - Layer 1: Native generated background ([StoryBackgroundEngine])
///   - Layer 2: Transparent illustration ([StoryIllustration])
///   - Layer 3: Native educational content ([StoryContentRenderer])
///
/// Supports all 7 [StoryLayoutType] compositions with adaptive proportions
/// so longer text and large accessibility font scales never clip or overflow.
class StorySlideRenderer extends StatelessWidget {
  final DailyStorySlide slide;
  final ResolvedSlideVisuals visuals;
  final StoryBackgroundStyle fallbackBackgroundStyle;
  final String? storyCategory;
  final VoidCallback? onContentInteractionStart;
  final VoidCallback? onContentInteractionEnd;

  const StorySlideRenderer({
    super.key,
    required this.slide,
    required this.visuals,
    required this.fallbackBackgroundStyle,
    this.storyCategory,
    this.onContentInteractionStart,
    this.onContentInteractionEnd,
  });

  @override
  Widget build(BuildContext context) {
    final bgStyle = slide.backgroundStyle ?? fallbackBackgroundStyle;
    final topSafe = MediaQuery.paddingOf(context).top;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;
    // Leave generous room at top for Layer 4 controls (progress bar + header).
    final topInset = topSafe + 82.0;
    final bottomInset = bottomSafe + 24.0;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Layer 1 — Native background
        StoryBackgroundEngine.buildBackground(
          palette: visuals.palette,
          style: bgStyle,
          config: slide.backgroundConfig,
        ),

        // Layers 2 & 3 — Adaptive composition
        Padding(
          padding: EdgeInsets.fromLTRB(22, topInset, 22, bottomInset),
          child: _buildLayout(context),
        ),
      ],
    );
  }

  Widget _buildIllustrationBox() {
    return StoryIllustration(
      imageUrl: slide.illustrationUrl,
      altText: slide.illustrationAlt,
      alignment: slide.resolvedIllustrationAlignment,
      scale: slide.illustrationScale,
      accentColor: visuals.palette.accent,
    );
  }

  Widget _buildContentBox({bool scrollable = true}) {
    return StoryContentRenderer(
      slide: slide,
      visuals: visuals,
      storyCategory: storyCategory,
      onInteractionStart: onContentInteractionStart,
      onInteractionEnd: onContentInteractionEnd,
      scrollable: scrollable,
    );
  }

  Widget _buildLayout(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final isLargeText = textScale >= 1.35 || slide.estimatedWordCount > 55;

    switch (slide.layoutType) {
      case StoryLayoutType.textOnly:
        return Align(
          alignment: Alignment.centerLeft,
          child: _buildContentBox(),
        );

      case StoryLayoutType.illustrationFull:
        return Stack(
          fit: StackFit.expand,
          children: [
            _buildIllustrationBox(),
            if (slide.hasTextContent)
              Align(
                alignment: Alignment.bottomLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.42,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: visuals.palette.dark.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: _buildContentBox(),
                  ),
                ),
              ),
          ],
        );

      case StoryLayoutType.illustrationBottom:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: isLargeText ? 6 : 5,
              child: Align(
                alignment: Alignment.topLeft,
                child: _buildContentBox(),
              ),
            ),
            if (slide.hasIllustration) ...[
              const SizedBox(height: 14),
              Expanded(
                flex: isLargeText ? 4 : 5,
                child: _buildIllustrationBox(),
              ),
            ],
          ],
        );

      case StoryLayoutType.illustrationCenter:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if ((slide.heading ?? '').trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: StoryContentRenderer(
                  slide: DailyStorySlide(
                    id: slide.id,
                    storyId: slide.storyId,
                    slideOrder: slide.slideOrder,
                    heading: slide.heading,
                    slideType: slide.slideType,
                    layoutType: slide.layoutType,
                  ),
                  visuals: visuals,
                  storyCategory: storyCategory,
                  scrollable: false,
                ),
              ),
            if (slide.hasIllustration)
              Expanded(
                flex: isLargeText ? 4 : 5,
                child: _buildIllustrationBox(),
              ),
            const SizedBox(height: 14),
            Expanded(
              flex: isLargeText ? 6 : 4,
              child: Align(
                alignment: Alignment.bottomLeft,
                child: StoryContentRenderer(
                  slide: DailyStorySlide(
                    id: slide.id,
                    storyId: slide.storyId,
                    slideOrder: slide.slideOrder,
                    content: slide.content,
                    contentBlocks: slide.contentBlocks,
                    sourceReferences: slide.sourceReferences,
                    slideType: StorySlideType.content,
                    layoutType: slide.layoutType,
                  ),
                  visuals: visuals,
                  onInteractionStart: onContentInteractionStart,
                  onInteractionEnd: onContentInteractionEnd,
                ),
              ),
            ),
          ],
        );

      case StoryLayoutType.splitContent:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 5,
              child: slide.hasIllustration
                  ? _buildIllustrationBox()
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 16),
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: visuals.surfaceTint,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: visuals.textColor.withValues(alpha: 0.14),
                  ),
                ),
                child: _buildContentBox(),
              ),
            ),
          ],
        );

      case StoryLayoutType.titleCover:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (slide.hasIllustration)
              Expanded(
                flex: isLargeText ? 4 : 5,
                child: _buildIllustrationBox(),
              )
            else
              const Spacer(flex: 2),
            const SizedBox(height: 16),
            Expanded(
              flex: isLargeText ? 6 : 5,
              child: Align(
                alignment: Alignment.bottomLeft,
                child: _buildContentBox(),
              ),
            ),
          ],
        );

      case StoryLayoutType.illustrationTop:
        // Default: ~50–60% illustration stage on top, ~40–50% educational content below.
        // When no illustration URL is provided yet, allocate more breathing room to content.
        if (!slide.hasIllustration) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 1),
              Expanded(
                flex: 8,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _buildContentBox(),
                ),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: isLargeText ? 4 : 55,
              child: _buildIllustrationBox(),
            ),
            const SizedBox(height: 14),
            Expanded(
              flex: isLargeText ? 6 : 45,
              child: Align(
                alignment: Alignment.bottomLeft,
                child: _buildContentBox(),
              ),
            ),
          ],
        );
    }
  }
}

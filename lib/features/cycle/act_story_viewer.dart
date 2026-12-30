import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/daily_story.dart';
import '../stories/engines/story_background_engine.dart';
import '../stories/engines/story_palette_engine.dart';
import '../stories/engines/story_playback_engine.dart';
import '../stories/models/daily_story_slide.dart';
import '../stories/repositories/story_repository.dart';
import '../stories/widgets/legacy_story_renderer.dart';
import '../stories/widgets/story_illustration.dart';
import '../stories/widgets/story_progress_bar.dart';
import '../stories/widgets/story_slide_renderer.dart';

/// Full-screen immersive Daily Story viewer supporting both:
///   - Version 2: 4-layer native architecture (background, transparent
///     illustration, native educational text, independent controls).
///   - Version 1 (Legacy): Existing full-screen `images` array via
///     [LegacyStoryRenderer].
class StoryViewerScreen extends StatefulWidget {
  final DailyStory story;
  final List<DailyStory>? stories;
  final int? initialStoryIndex;
  final StoryRepository? repository;
  final int? paletteSeed;
  final void Function(String storyId)? onStoryViewed;

  const StoryViewerScreen({
    super.key,
    required this.story,
    this.stories,
    this.initialStoryIndex,
    this.repository,
    this.paletteSeed,
    this.onStoryViewed,
  });

  @override
  State<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends State<StoryViewerScreen>
    with WidgetsBindingObserver {
  late final List<DailyStory> _storyQueue;
  late int _currentStoryIndex;
  late final StoryRepository _repository;
  late final StoryPlaybackEngine _playbackEngine;

  List<DailyStorySlide> _currentSlides = const [];
  bool _isLoadingSlides = false;
  bool _useLegacyFallback = false;

  /// Session-cached palettes per story ID so random colours stay 100% stable
  /// across widget rebuilds, progress ticks, image loads, and rotations.
  final Map<String, StorySessionPalettes> _sessionPalettesByStoryId = {};

  DailyStory get _activeStory => _storyQueue[_currentStoryIndex];

  bool get _isRenderingV2 => _activeStory.isVersion2 && !_useLegacyFallback;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _repository = widget.repository ?? StoryRepository.instance;
    if (widget.stories != null && widget.stories!.isNotEmpty) {
      _storyQueue = List<DailyStory>.unmodifiable(widget.stories!);
      final idx = widget.initialStoryIndex ??
          _storyQueue.indexWhere((s) => s.id == widget.story.id);
      _currentStoryIndex = idx >= 0 ? idx.clamp(0, _storyQueue.length - 1) : 0;
    } else {
      _storyQueue = [widget.story];
      _currentStoryIndex = 0;
    }

    _playbackEngine = StoryPlaybackEngine(
      slideCount: 0,
      onStoryComplete: _handleStoryCompleted,
      onSlideChanged: _handleSlideChanged,
    );

    _loadActiveStory();
  }

  @override
  void didUpdateWidget(covariant StoryViewerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.story.id != widget.story.id) {
      _loadActiveStory();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _playbackEngine.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _playbackEngine.pause(StoryPauseReason.appLifecycle);
    } else if (state == AppLifecycleState.resumed) {
      _playbackEngine.resume(StoryPauseReason.appLifecycle);
    }
  }

  Future<void> _loadActiveStory() async {
    final story = _activeStory;
    _repository.markStoryViewed(story.id);
    widget.onStoryViewed?.call(story.id);

    // Prefetch the next v2 story's slides in the background if available.
    if (_currentStoryIndex + 1 < _storyQueue.length) {
      _repository.prefetchNextStorySlides(_storyQueue[_currentStoryIndex + 1]);
    }

    if (story.isLegacy) {
      if (!mounted) return;
      setState(() {
        _isLoadingSlides = false;
        _useLegacyFallback = true;
        _currentSlides = const [];
      });
      _playbackEngine.loadLegacyImages(story.images.length);
      return;
    }

    // Version 2 story: use pre-populated slides immediately if present,
    // otherwise fetch lazily from StoryRepository.
    if (story.slides.isNotEmpty) {
      _applyV2Slides(story, story.slides);
      return;
    }

    setState(() {
      _isLoadingSlides = true;
      _useLegacyFallback = false;
      _currentSlides = const [];
    });
    _playbackEngine.pause(StoryPauseReason.loading);

    final fetched = await _repository.fetchSlidesForStory(story.id);
    if (!mounted || _activeStory.id != story.id) return;

    if (fetched.isEmpty) {
      // Graceful fallback: if v2 story has legacy images, show them;
      // otherwise show an informative empty/incomplete story state.
      if (story.images.isNotEmpty) {
        setState(() {
          _isLoadingSlides = false;
          _useLegacyFallback = true;
          _currentSlides = const [];
        });
        _playbackEngine.loadLegacyImages(story.images.length);
      } else {
        setState(() {
          _isLoadingSlides = false;
          _useLegacyFallback = false;
          _currentSlides = const [];
        });
        _playbackEngine.loadSlides(const [], autoStart: false);
      }
      return;
    }

    _applyV2Slides(story, fetched);
  }

  void _applyV2Slides(DailyStory story, List<DailyStorySlide> slides) {
    final ordered = List<DailyStorySlide>.from(slides)
      ..sort((a, b) => a.slideOrder.compareTo(b.slideOrder));

    // Present the story's cover/thumbnail + title as the first slide when a
    // dedicated cover image is present and not already a cover slide.
    final hasCoverSlide =
        ordered.isNotEmpty && ordered.first.slideType == StorySlideType.cover;
    final hasCoverImage = (story.coverImageUrl ?? '').trim().isNotEmpty;
    if (!hasCoverSlide && hasCoverImage) {
      ordered.insert(
        0,
        DailyStorySlide(
          id: '${story.id}_cover',
          storyId: story.id,
          slideOrder: -1,
          heading: story.title,
          content: story.description,
          illustrationUrl: story.coverImageUrl,
          backgroundColor: story.coverBackgroundColor,
          backgroundStyle: story.backgroundStyle,
          textColor: story.coverTextColor,
          slideType: StorySlideType.cover,
          durationSeconds: 4,
        ),
      );
    }

    _sessionPalettesByStoryId.putIfAbsent(
      story.id,
      () => StoryPaletteEngine.createSessionPalettes(
        story: story,
        slides: ordered,
        seed: widget.paletteSeed,
      ),
    );

    setState(() {
      _isLoadingSlides = false;
      _useLegacyFallback = false;
      _currentSlides = ordered;
    });

    _playbackEngine.loadSlides(ordered);
    _prefetchUpcomingIllustrations(0);
  }

  void _handleSlideChanged(int slideIndex) {
    if (!mounted) return;
    setState(() {});
    _prefetchUpcomingIllustrations(slideIndex);
  }

  void _prefetchUpcomingIllustrations(int fromIndex) {
    if (!_isRenderingV2 || _currentSlides.isEmpty) return;
    final upcoming = <String?>[];
    for (var i = fromIndex + 1; i <= fromIndex + 2 && i < _currentSlides.length; i++) {
      upcoming.add(_currentSlides[i].illustrationUrl);
    }
    if (upcoming.isNotEmpty) {
      StoryIllustration.prefetchUrls(context, upcoming, maxCount: 2);
    }
  }

  void _handleStoryCompleted() {
    if (!mounted) return;
    Navigator.of(context).maybePop();
  }

  void _goToPreviousStory() {
    if (_currentStoryIndex > 0) {
      setState(() {
        _currentStoryIndex -= 1;
      });
      _loadActiveStory();
    } else {
      _playbackEngine.previousSlide();
    }
  }

  void _goToNextStory() {
    if (_currentStoryIndex + 1 < _storyQueue.length) {
      setState(() {
        _currentStoryIndex += 1;
      });
      _loadActiveStory();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _onTapUp(TapUpDetails details) {
    final width = MediaQuery.sizeOf(context).width;
    final dx = details.globalPosition.dx;
    if (dx < width * 0.30) {
      HapticFeedback.selectionClick();
      if (_playbackEngine.currentSlideIndex == 0 && _currentStoryIndex > 0) {
        _goToPreviousStory();
      } else {
        _playbackEngine.previousSlide();
      }
    } else {
      HapticFeedback.selectionClick();
      _playbackEngine.nextSlide();
    }
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity < -300) {
      _goToNextStory();
    } else if (velocity > 300) {
      _goToPreviousStory();
    }
  }

  ResolvedSlideVisuals _currentVisuals() {
    final story = _activeStory;
    final session = _sessionPalettesByStoryId[story.id];
    if (session != null) {
      return session.visualsForSlide(_playbackEngine.currentSlideIndex);
    }
    final thumbPalette = StoryPaletteEngine.resolveThumbnailPalette(story);
    return StoryPaletteEngine.buildResolvedVisuals(
      thumbPalette,
      textColorOverride: story.coverTextColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    final story = _activeStory;
    final visuals = _currentVisuals();
    final controlsColor = _isRenderingV2 ? visuals.textColor : Colors.white;
    final controlsMuted = controlsColor.withValues(alpha: 0.34);

    final isLightSlide = visuals.textColor.computeLuminance() < 0.5;
    return Scaffold(
      backgroundColor: _isRenderingV2
          ? (isLightSlide ? visuals.palette.primary : visuals.palette.dark)
          : Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: _onTapUp,
        onLongPressStart: (_) =>
            _playbackEngine.pause(StoryPauseReason.userHold),
        onLongPressEnd: (_) =>
            _playbackEngine.resume(StoryPauseReason.userHold),
        onHorizontalDragEnd:
            _storyQueue.length > 1 ? _onHorizontalDragEnd : null,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Layers 1, 2, 3 — Content & Background
            _buildBody(story, visuals),

            // Layer 4 — Independent Story Controls (Safe Area)
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _playbackEngine,
                      builder: (context, _) {
                        return StoryProgressBar(
                          count: _playbackEngine.slideCount,
                          currentIndex: _playbackEngine.currentSlideIndex,
                          currentProgress: _playbackEngine.progress,
                          activeColor: controlsColor,
                          inactiveColor: controlsMuted,
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _isRenderingV2
                                ? visuals.surfaceTint
                                : Colors.pink,
                          ),
                          child: Icon(
                            Icons.auto_awesome,
                            color: controlsColor,
                            size: 17,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                story.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.roboto(
                                  color: controlsColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if ((story.category ?? '').trim().isNotEmpty)
                                Text(
                                  story.category!.trim(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.roboto(
                                    color: controlsColor.withValues(alpha: 0.78),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close story',
                          icon: Icon(Icons.close_rounded, color: controlsColor),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Educational & Medical Disclaimer Footer
            Positioned(
              left: 16,
              right: 16,
              bottom: MediaQuery.of(context).padding.bottom + 12,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.42),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 13,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'For educational purposes only. Not medical advice — consult a doctor for medical concerns.',
                          style: GoogleFonts.roboto(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 10.5,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(DailyStory story, ResolvedSlideVisuals visuals) {
    if (_isLoadingSlides) {
      return Stack(
        fit: StackFit.expand,
        children: [
          StoryBackgroundEngine.buildBackground(
            palette: visuals.palette,
            style: story.backgroundStyle,
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    story.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.roboto(
                      color: visuals.textColor,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if ((story.description ?? '').trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      story.description!.trim(),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.roboto(
                        color: visuals.secondaryTextColor,
                        fontSize: 15,
                        height: 1.45,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: visuals.textColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    // Legacy v1 rendering path
    if (!_isRenderingV2) {
      if (story.images.isEmpty) {
        return _buildEmptyStoryState(story, visuals);
      }
      final idx = _playbackEngine.currentSlideIndex.clamp(
        0,
        story.images.length - 1,
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          LegacyStoryRenderer(imageUrl: story.images[idx]),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 110,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.62),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Version 2 rendering path
    if (_currentSlides.isEmpty) {
      return _buildEmptyStoryState(story, visuals);
    }

    final idx = _playbackEngine.currentSlideIndex.clamp(
      0,
      _currentSlides.length - 1,
    );
    final slide = _currentSlides[idx];

    return StorySlideRenderer(
      key: ValueKey('story_${story.id}_slide_${slide.id}'),
      slide: slide,
      visuals: visuals,
      fallbackBackgroundStyle: story.backgroundStyle,
      storyCategory: story.category,
      onContentInteractionStart: () =>
          _playbackEngine.pause(StoryPauseReason.userScroll),
      onContentInteractionEnd: () =>
          _playbackEngine.resume(StoryPauseReason.userScroll),
    );
  }

  Widget _buildEmptyStoryState(DailyStory story, ResolvedSlideVisuals visuals) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (story.isVersion2)
          StoryBackgroundEngine.buildBackground(
            palette: visuals.palette,
            style: story.backgroundStyle,
          )
        else
          const ColoredBox(color: Colors.black),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.menu_book_rounded,
                  size: 42,
                  color: story.isVersion2 ? visuals.textColor : Colors.white70,
                ),
                const SizedBox(height: 12),
                Text(
                  story.title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    color: story.isVersion2 ? visuals.textColor : Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  (story.description ?? '').trim().isNotEmpty
                      ? story.description!.trim()
                      : 'This story is currently being updated. Please check back soon.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    color: story.isVersion2
                        ? visuals.secondaryTextColor
                        : Colors.white70,
                    fontSize: 14.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

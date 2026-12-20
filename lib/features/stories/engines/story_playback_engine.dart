import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/daily_story_slide.dart';

/// Pause reasons tracked independently so scroll, long-press, and app lifecycle
/// never accidentally unpause each other.
enum StoryPauseReason {
  userHold,
  userScroll,
  appLifecycle,
  loading,
}

/// Layer 4 — Reusable playback engine for Daily Stories.
///
/// Tracks active slide index, progress, content-aware reading duration,
/// multi-reason pause/resume, manual navigation, completion, and viewed state.
/// Strictly independent of illustration loading state.
class StoryPlaybackEngine extends ChangeNotifier {
  static const int _tickMs = 50;
  static const int _minDurationSeconds = 5;
  static const int _maxDurationSeconds = 22;
  static const int _legacyDefaultSeconds = 5;

  int _slideCount;
  List<Duration> _slideDurations;
  int _currentSlideIndex = 0;
  double _progress = 0.0;
  bool _isCompleted = false;
  bool _isDisposed = false;
  final Set<StoryPauseReason> _pauseReasons = <StoryPauseReason>{};
  final VoidCallback? onStoryComplete;
  final void Function(int slideIndex)? onSlideChanged;

  Timer? _timer;
  int _elapsedMs = 0;

  StoryPlaybackEngine({
    required int slideCount,
    List<Duration>? slideDurations,
    this.onStoryComplete,
    this.onSlideChanged,
  })  : _slideCount = slideCount < 0 ? 0 : slideCount,
        _slideDurations = slideDurations ??
            List<Duration>.filled(
              slideCount < 0 ? 0 : slideCount,
              const Duration(seconds: _legacyDefaultSeconds),
            );

  int get slideCount => _slideCount;
  int get currentSlideIndex => _currentSlideIndex;
  double get progress => _progress;
  bool get isCompleted => _isCompleted;
  bool get isPaused => _pauseReasons.isNotEmpty;
  Set<StoryPauseReason> get activePauseReasons =>
      Set.unmodifiable(_pauseReasons);

  Duration get currentSlideDuration {
    if (_slideCount == 0 || _currentSlideIndex >= _slideDurations.length) {
      return const Duration(seconds: _legacyDefaultSeconds);
    }
    return _slideDurations[_currentSlideIndex];
  }

  /// Calculates a comfortable content-aware reading duration for a v2 slide
  /// when `duration_seconds` is not explicitly configured.
  static Duration computeReadingDuration(DailyStorySlide slide) {
    if (slide.durationSeconds != null && slide.durationSeconds! >= 2) {
      return Duration(seconds: slide.durationSeconds!.clamp(2, 120));
    }
    final words = slide.estimatedWordCount;
    if (words <= 0) {
      return const Duration(seconds: 6);
    }
    // ~170 words/minute reading speed (~2.8 words/sec) + 3s visual orientation
    final seconds = (3 + (words / 2.8).ceil()).clamp(
      _minDurationSeconds,
      _maxDurationSeconds,
    );
    return Duration(seconds: seconds);
  }

  /// Configures the engine for a new list of v2 slides and starts playback.
  void loadSlides(List<DailyStorySlide> slides, {bool autoStart = true}) {
    _stopTimer();
    _slideCount = slides.length;
    _slideDurations = slides.map(computeReadingDuration).toList();
    _currentSlideIndex = 0;
    _elapsedMs = 0;
    _progress = 0.0;
    _isCompleted = false;
    _pauseReasons.remove(StoryPauseReason.loading);
    _safeNotify();
    if (autoStart && _slideCount > 0) {
      start();
    }
  }

  /// Configures the engine for legacy v1 full-screen image arrays.
  void loadLegacyImages(int imageCount, {bool autoStart = true}) {
    _stopTimer();
    _slideCount = imageCount < 0 ? 0 : imageCount;
    _slideDurations = List<Duration>.filled(
      _slideCount,
      const Duration(seconds: _legacyDefaultSeconds),
    );
    _currentSlideIndex = 0;
    _elapsedMs = 0;
    _progress = 0.0;
    _isCompleted = false;
    _pauseReasons.remove(StoryPauseReason.loading);
    _safeNotify();
    if (autoStart && _slideCount > 0) {
      start();
    }
  }

  void start() {
    if (_isDisposed || _slideCount == 0 || _isCompleted) return;
    if (_pauseReasons.isNotEmpty) return;
    _startTimer();
  }

  void pause(StoryPauseReason reason) {
    if (_isDisposed) return;
    final added = _pauseReasons.add(reason);
    _stopTimer();
    if (added) _safeNotify();
  }

  void resume(StoryPauseReason reason) {
    if (_isDisposed) return;
    final removed = _pauseReasons.remove(reason);
    if (_pauseReasons.isEmpty && !_isCompleted && _slideCount > 0) {
      _startTimer();
    }
    if (removed) _safeNotify();
  }

  /// Advances to the next slide, or completes the story on the last slide.
  void nextSlide() {
    if (_isDisposed || _slideCount == 0) return;
    _stopTimer();
    if (_currentSlideIndex + 1 < _slideCount) {
      _currentSlideIndex += 1;
      _elapsedMs = 0;
      _progress = 0.0;
      onSlideChanged?.call(_currentSlideIndex);
      _safeNotify();
      if (_pauseReasons.isEmpty) _startTimer();
    } else {
      _progress = 1.0;
      _isCompleted = true;
      _safeNotify();
      onStoryComplete?.call();
    }
  }

  /// Moves to the previous slide, or restarts the first slide if at index 0.
  void previousSlide() {
    if (_isDisposed || _slideCount == 0) return;
    _stopTimer();
    if (_currentSlideIndex > 0) {
      _currentSlideIndex -= 1;
    }
    _elapsedMs = 0;
    _progress = 0.0;
    _isCompleted = false;
    onSlideChanged?.call(_currentSlideIndex);
    _safeNotify();
    if (_pauseReasons.isEmpty) _startTimer();
  }

  void jumpToSlide(int index) {
    if (_isDisposed || _slideCount == 0) return;
    final clamped = index.clamp(0, _slideCount - 1);
    _stopTimer();
    _currentSlideIndex = clamped;
    _elapsedMs = 0;
    _progress = 0.0;
    _isCompleted = false;
    onSlideChanged?.call(_currentSlideIndex);
    _safeNotify();
    if (_pauseReasons.isEmpty) _startTimer();
  }

  void _startTimer() {
    _stopTimer(); // Prevent duplicate timers
    final totalMs = currentSlideDuration.inMilliseconds;
    if (totalMs <= 0) return;

    _timer = Timer.periodic(const Duration(milliseconds: _tickMs), (timer) {
      if (_isDisposed || _pauseReasons.isNotEmpty) {
        _stopTimer();
        return;
      }
      _elapsedMs += _tickMs;
      if (_elapsedMs >= totalMs) {
        _progress = 1.0;
        nextSlide();
      } else {
        _progress = (_elapsedMs / totalMs).clamp(0.0, 1.0);
        _safeNotify();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _stopTimer();
    super.dispose();
  }
}

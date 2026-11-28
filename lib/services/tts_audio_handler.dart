import 'package:audio_service/audio_service.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsAudioHandler extends BaseAudioHandler {
  FlutterTts? _tts;
  bool _ttsInitialized = false;
  String _currentText = '';

  TtsAudioHandler();

  Future<FlutterTts> _ensureTts() async {
    if (_ttsInitialized && _tts != null) return _tts!;
    final tts = _tts ??= FlutterTts();
    _ttsInitialized = true;
    await tts.setSharedInstance(true);
    await tts.setIosAudioCategory(
      IosTextToSpeechAudioCategory.playback,
      [
        IosTextToSpeechAudioCategoryOptions.allowBluetooth,
        IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
        IosTextToSpeechAudioCategoryOptions.mixWithOthers,
      ],
    );

    await tts.setSpeechRate(0.40);
    await tts.setPitch(0.95);

    tts.setStartHandler(() {
      playbackState.add(playbackState.value.copyWith(
        playing: true,
        controls: [MediaControl.pause, MediaControl.stop],
        systemActions: const {MediaAction.playPause, MediaAction.stop},
        androidCompactActionIndices: const [0, 1],
        processingState: AudioProcessingState.ready,
      ));
    });

    tts.setCompletionHandler(() {
      playbackState.add(playbackState.value.copyWith(
        playing: false,
        controls: [MediaControl.play, MediaControl.stop],
        systemActions: const {MediaAction.playPause, MediaAction.stop},
        androidCompactActionIndices: const [0, 1],
        processingState: AudioProcessingState.idle,
      ));
    });

    tts.setPauseHandler(() {
      playbackState.add(playbackState.value.copyWith(
        playing: false,
        controls: [MediaControl.play, MediaControl.stop],
        systemActions: const {MediaAction.playPause, MediaAction.stop},
        androidCompactActionIndices: const [0, 1],
        processingState: AudioProcessingState.ready,
      ));
    });

    tts.setCancelHandler(() {
      playbackState.add(playbackState.value.copyWith(
        playing: false,
        controls: [MediaControl.play, MediaControl.stop],
        systemActions: const {MediaAction.playPause, MediaAction.stop},
        androidCompactActionIndices: const [0, 1],
        processingState: AudioProcessingState.idle,
      ));
    });
    return tts;
  }

  @override
  Future<void> customAction(String name, [Map<String, dynamic>? extras]) async {
    if (name == 'speak') {
      _currentText = extras?['text'] ?? '';
      final tts = await _ensureTts();
      await tts.speak(_currentText);
    } else if (name == 'setMediaItem') {
      mediaItem.add(MediaItem(
        id: extras?['id'] ?? '1',
        title: extras?['title'] ?? 'Bloom Audio',
        artist: 'Bloom',
      ));
    }
  }

  @override
  Future<void> play() async {
    if (_currentText.isNotEmpty) {
      final tts = await _ensureTts();
      await tts.speak(_currentText);
    }
  }

  @override
  Future<void> pause() async {
    await _tts?.pause();
  }

  @override
  Future<void> stop() async {
    await _tts?.stop();
  }

  @override
  Future<void> onTaskRemoved() async {
    await stop();
    return super.onTaskRemoved();
  }

  @override
  Future<void> onNotificationDeleted() async {
    await stop();
    return super.onNotificationDeleted();
  }
}

import 'package:audio_service/audio_service.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsAudioHandler extends BaseAudioHandler {
  final FlutterTts _tts = FlutterTts();
  String _currentText = '';

  TtsAudioHandler() {
    _initTts();
  }

  Future<void> _initTts() async {
    await _tts.setSharedInstance(true);
    await _tts.setIosAudioCategory(
      IosTextToSpeechAudioCategory.playback,
      [
        IosTextToSpeechAudioCategoryOptions.allowBluetooth,
        IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
        IosTextToSpeechAudioCategoryOptions.mixWithOthers,
      ],
    );

    await _tts.setSpeechRate(0.40);
    await _tts.setPitch(0.95);

    _tts.setStartHandler(() {
      playbackState.add(playbackState.value.copyWith(
        playing: true,
        controls: [MediaControl.pause, MediaControl.stop],
        systemActions: const {MediaAction.playPause, MediaAction.stop},
        androidCompactActionIndices: const [0, 1],
        processingState: AudioProcessingState.ready,
      ));
    });

    _tts.setCompletionHandler(() {
      playbackState.add(playbackState.value.copyWith(
        playing: false,
        controls: [MediaControl.play, MediaControl.stop],
        systemActions: const {MediaAction.playPause, MediaAction.stop},
        androidCompactActionIndices: const [0, 1],
        processingState: AudioProcessingState.idle,
      ));
    });

    _tts.setPauseHandler(() {
      playbackState.add(playbackState.value.copyWith(
        playing: false,
        controls: [MediaControl.play, MediaControl.stop],
        systemActions: const {MediaAction.playPause, MediaAction.stop},
        androidCompactActionIndices: const [0, 1],
        processingState: AudioProcessingState.ready,
      ));
    });

    _tts.setCancelHandler(() {
      playbackState.add(playbackState.value.copyWith(
        playing: false,
        controls: [MediaControl.play, MediaControl.stop],
        systemActions: const {MediaAction.playPause, MediaAction.stop},
        androidCompactActionIndices: const [0, 1],
        processingState: AudioProcessingState.idle,
      ));
    });
  }

  @override
  Future<void> customAction(String name, [Map<String, dynamic>? extras]) async {
    if (name == 'speak') {
      _currentText = extras?['text'] ?? '';
      await _tts.speak(_currentText);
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
      await _tts.speak(_currentText);
    }
  }

  @override
  Future<void> pause() async {
    await _tts.pause();
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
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

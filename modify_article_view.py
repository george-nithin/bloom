with open('lib/features/guides/act_article_view.dart', 'r') as f:
    content = f.read()

# Add imports
if "import '../../main.dart';" not in content:
    content = content.replace("import '../../services/analytics_service.dart';", "import '../../services/analytics_service.dart';\nimport '../../main.dart';\nimport 'package:audio_service/audio_service.dart';")

# Replace flutterTts initialization and _initTts
old_init_tts = """  FlutterTts flutterTts = FlutterTts();
  bool _isPlaying = false;
  bool _isPaused = false;
  String get _title => widget.article?.title ?? widget.guide?.title ?? '';
  String? get _content => widget.article?.content ?? widget.guide?.content;
  String get _category => widget.article?.category ?? widget.guide?.category ?? '';
  String? get _heroImageUrl => widget.article?.heroImageUrl;
  List<String> get _extraImages => widget.article?.extraImages ?? [];
  List<ArticleProduct> get _products => widget.article?.products ?? [];
  String? get _description => widget.article?.description;
  List<String> get _phases => widget.article?.phase ?? [];

  @override
  void initState() {
    super.initState();
    if (widget.article != null) {
      AnalyticsService.logArticleView(widget.article!.id, widget.article!.title);
    } else if (widget.guide != null) {
      AnalyticsService.logGuideView(widget.guide!.id, widget.guide!.title);
    }
    _initTts();
  }

  Future<void> _initTts() async {
    await flutterTts.setSharedInstance(true);
    await flutterTts.setIosAudioCategory(IosTextToSpeechAudioCategory.playback, [
      IosTextToSpeechAudioCategoryOptions.allowBluetooth,
      IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
      IosTextToSpeechAudioCategoryOptions.mixWithOthers,
    ]);

    // Create a softer, more relaxing voice by tweaking pitch and rate
    await flutterTts.setSpeechRate(0.40);
    await flutterTts.setPitch(0.95);
    
    flutterTts.setStartHandler(() {
      if (mounted) {
        setState(() {
          _isPlaying = true;
          _isPaused = false;
        });
      }
    });

    flutterTts.setCompletionHandler(() {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _isPaused = false;
        });
      }
    });

    flutterTts.setPauseHandler(() {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _isPaused = true;
        });
      }
    });
    
    flutterTts.setCancelHandler(() {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _isPaused = false;
        });
      }
    });
  }"""

new_init_tts = """  bool _isPlaying = false;
  bool _isPaused = false;
  String get _title => widget.article?.title ?? widget.guide?.title ?? '';
  String? get _content => widget.article?.content ?? widget.guide?.content;
  String get _category => widget.article?.category ?? widget.guide?.category ?? '';
  String? get _heroImageUrl => widget.article?.heroImageUrl;
  List<String> get _extraImages => widget.article?.extraImages ?? [];
  List<ArticleProduct> get _products => widget.article?.products ?? [];
  String? get _description => widget.article?.description;
  List<String> get _phases => widget.article?.phase ?? [];

  @override
  void initState() {
    super.initState();
    if (widget.article != null) {
      AnalyticsService.logArticleView(widget.article!.id, widget.article!.title);
    } else if (widget.guide != null) {
      AnalyticsService.logGuideView(widget.guide!.id, widget.guide!.title);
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
  }"""

content = content.replace(old_init_tts, new_init_tts)

# Replace _speak, _pause, _stop
old_methods = """  Future<void> _speak() async {
    final text = _content ?? '';
    if (text.isNotEmpty) {
      final plainText = text.replaceAll(RegExp(r'[*#_`]'), '');
      await flutterTts.speak(plainText);
    }
  }

  Future<void> _pause() async {
    await flutterTts.pause();
  }

  Future<void> _stop() async {
    await flutterTts.stop();
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }"""

new_methods = """  Future<void> _speak() async {
    final text = _content ?? '';
    if (text.isNotEmpty) {
      final plainText = text.replaceAll(RegExp(r'[*#_`]'), '');
      
      // Update the media item so the notification shows the correct title
      audioHandler.mediaItem.add(MediaItem(
        id: widget.article?.id ?? widget.guide?.id ?? '1',
        title: _title,
        artist: 'Bloom',
      ));
      
      await audioHandler.customAction('speak', {'text': plainText});
    }
  }

  Future<void> _pause() async {
    await audioHandler.pause();
  }

  Future<void> _stop() async {
    await audioHandler.stop();
  }

  @override
  void dispose() {
    audioHandler.stop();
    super.dispose();
  }"""

content = content.replace(old_methods, new_methods)

with open('lib/features/guides/act_article_view.dart', 'w') as f:
    f.write(content)
print("Done")

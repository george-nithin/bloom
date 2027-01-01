import 'package:flutter/foundation.dart';

/// Only publish eligibility after both UMP and SDK initialization complete.
class AdConsentGate {
  AdConsentGate({
    required this.collect,
    required this.canRequest,
    required this.initialize,
  });

  final Future<void> Function(bool privacyOptions) collect;
  final Future<bool> Function() canRequest;
  final Future<void> Function() initialize;
  final _ready = ValueNotifier(false);
  ValueListenable<bool> get ready => _ready;
  Future<void>? _startup;
  Future<void>? _sdk;
  bool _busy = false;
  int _revision = 0;
  int get revision => _revision;

  Future<void> init() => _startup ??= _run(false);

  Future<void> showOptions() async {
    await init();
    if (!_busy) await _run(true);
  }

  Future<void> _run(bool options) async {
    _busy = true;
    _revision++;
    _ready.value = false;
    try {
      await collect(options);
      if (await canRequest()) {
        await (_sdk ??= initialize());
        _ready.value = true;
      }
    } catch (_) {
      // Fail closed. Never log platform errors that may contain user data.
    } finally {
      _busy = false;
    }
  }
}

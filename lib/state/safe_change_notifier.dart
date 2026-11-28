import 'package:flutter/foundation.dart';

/// Mixin for [ChangeNotifier] controllers that perform asynchronous work
/// (Supabase queries, SharedPreferences I/O, timers) so in-flight completions
/// never throw `FlutterError: A ChangeNotifier was used after being disposed`.
mixin SafeChangeNotifier on ChangeNotifier {
  bool _isDisposed = false;

  bool get isDisposed => _isDisposed;

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

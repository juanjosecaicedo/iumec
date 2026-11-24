import 'package:flutter/foundation.dart';

/// Skips notifications after dispose (async calls may finish once the
/// sheet or screen that owned the notifier has been closed).
mixin SafeNotifierMixin on ChangeNotifier {
  bool _disposed = false;

  bool get isDisposed => _disposed;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

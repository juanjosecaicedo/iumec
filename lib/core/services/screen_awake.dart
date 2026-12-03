import 'package:flutter/foundation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the screen on while any of [sources] is true (the metronome playing, a
/// chart scrolling by itself), and lets it sleep again when none is.
class ScreenAwake {
  final List<ValueListenable<bool>> sources;
  bool _on = false;

  ScreenAwake(this.sources) {
    for (final s in sources) {
      s.addListener(_update);
    }
    _update();
  }

  void _update() {
    final on = sources.any((s) => s.value);
    if (on == _on) return;
    _on = on;
    (on ? WakelockPlus.enable() : WakelockPlus.disable()).catchError((_) {});
  }

  void dispose() {
    for (final s in sources) {
      s.removeListener(_update);
    }
    if (_on) WakelockPlus.disable().catchError((_) {});
    _on = false;
  }
}

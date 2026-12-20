import 'dart:async';

/// Turns the changes of a message field into "is writing" signals: on at the
/// first letter and again every [every] while letters keep coming, off after
/// [idle] without changes or when the field is emptied.
class TypingSignal {
  final void Function(bool typing) send;
  final Duration every;
  final Duration idle;

  TypingSignal(
    this.send, {
    this.every = const Duration(milliseconds: 2500),
    this.idle = const Duration(seconds: 4),
  });

  Timer? _idle;
  DateTime? _last;
  String _text = '';

  void changed(String text) {
    if (text == _text) return; // cursor moves only
    _text = text;
    if (text.trim().isEmpty) return stop();
    final now = DateTime.now();
    final last = _last;
    if (last == null || now.difference(last) >= every) {
      _last = now;
      send(true);
    }
    _idle?.cancel();
    _idle = Timer(idle, stop);
  }

  void stop() {
    _idle?.cancel();
    _idle = null;
    if (_last == null) return;
    _last = null;
    send(false);
  }

  void dispose() => stop();
}

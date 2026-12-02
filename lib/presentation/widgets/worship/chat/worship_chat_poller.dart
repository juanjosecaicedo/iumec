import 'dart:async';
import 'package:material_ui/material_ui.dart';

/// Calls [onTick] every [interval] while the app is in the foreground. Stands in
/// for a WebSocket client until the app has one.
class WorshipChatPoller with WidgetsBindingObserver {
  final VoidCallback onTick;
  final Duration interval;
  Timer? _timer;

  WorshipChatPoller(this.onTick, {this.interval = const Duration(seconds: 5)});

  void start() {
    WidgetsBinding.instance.addObserver(this);
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => onTick());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      onTick();
      _schedule();
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    WidgetsBinding.instance.removeObserver(this);
  }
}

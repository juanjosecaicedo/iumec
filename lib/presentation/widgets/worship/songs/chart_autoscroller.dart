import 'dart:async';
import 'package:material_ui/material_ui.dart';

/// Scrolls a chart by itself, locally: speed is pixels per second.
class ChartAutoScroller {
  static const defaultSpeed = 20;
  static const _tick = Duration(milliseconds: 50);

  final ScrollController controller;
  final running = ValueNotifier<bool>(false);
  int speed;
  Timer? _timer;

  ChartAutoScroller(this.controller, {this.speed = defaultSpeed});

  void toggle() => running.value ? stop() : start();

  void start() {
    if (running.value) return;
    running.value = true;
    _timer = Timer.periodic(_tick, (_) {
      if (!controller.hasClients) return;
      final pos = controller.position;
      if (pos.pixels >= pos.maxScrollExtent) return stop();
      controller.jumpTo(
        (pos.pixels + speed * _tick.inMilliseconds / 1000).clamp(
          0,
          pos.maxScrollExtent,
        ),
      );
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    running.value = false;
  }

  void dispose() {
    _timer?.cancel();
    running.dispose();
  }
}

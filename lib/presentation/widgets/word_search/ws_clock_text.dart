import 'dart:async';
import 'package:material_ui/material_ui.dart';

/// The time on the level's clock, refreshed every second.
class WsClockText extends StatefulWidget {
  final Duration Function() elapsed;
  final bool running;

  const WsClockText({super.key, required this.elapsed, required this.running});

  @override
  State<WsClockText> createState() => _WsClockTextState();
}

class _WsClockTextState extends State<WsClockText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.running) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      formatWsDuration(widget.elapsed()),
      style: const TextStyle(fontWeight: FontWeight.w600, fontFeatures: [FontFeature.tabularFigures()]),
    );
  }
}

String formatWsDuration(Duration d) =>
    '${d.inMinutes.toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

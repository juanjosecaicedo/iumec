import 'package:material_ui/material_ui.dart';

/// A gentle one-minute ring. It only suggests a pace; nothing happens when it ends.
class PrayNowTimer extends StatefulWidget {
  final Duration duration;
  const PrayNowTimer({super.key, this.duration = const Duration(minutes: 1)});

  @override
  State<PrayNowTimer> createState() => _PrayNowTimerState();
}

class _PrayNowTimerState extends State<PrayNowTimer> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(vsync: this, duration: widget.duration)..forward();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: 72,
      height: 72,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final left = widget.duration * (1 - _ctrl.value);
          final seconds = left.inSeconds;
          return Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: 1 - _ctrl.value,
                  strokeWidth: 4,
                  backgroundColor: cs.outlineVariant,
                  color: cs.primary,
                ),
              ),
              Text(
                '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          );
        },
      ),
    );
  }
}

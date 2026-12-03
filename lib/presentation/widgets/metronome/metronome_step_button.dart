import 'dart:async';
import 'package:material_ui/material_ui.dart';

/// A round − or + that steps once per tap and keeps stepping while held.
class MetronomeStepButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onStep;

  const MetronomeStepButton({super.key, required this.icon, required this.onStep});

  @override
  State<MetronomeStepButton> createState() => _MetronomeStepButtonState();
}

class _MetronomeStepButtonState extends State<MetronomeStepButton> {
  Timer? _repeat;

  void _start() {
    widget.onStep();
    _repeat = Timer(const Duration(milliseconds: 400), () {
      _repeat = Timer.periodic(const Duration(milliseconds: 70), (_) => widget.onStep());
    });
  }

  void _stop() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTapDown: (_) => _start(),
      onTapUp: (_) => _stop(),
      onTapCancel: _stop,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Icon(widget.icon, color: cs.onSurface),
      ),
    );
  }
}

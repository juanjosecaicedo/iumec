import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

/// The button's drawing: its color fills from the left as it is held.
class ChallengeHoldFace extends StatelessWidget {
  final Animation<double> fill;
  final String label;
  final bool active;
  final DawnColors dawn;

  const ChallengeHoldFace({super.key, required this.fill, required this.label, required this.active, required this.dawn});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: ColoredBox(
        color: active ? dawn.action : cs.surfaceContainerHigh,
        child: SizedBox(
          height: 60,
          width: double.infinity,
          child: Stack(alignment: Alignment.center, children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: fill,
                builder: (context, _) => FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: fill.value,
                  child: ColoredBox(color: dawn.actionFill),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: active ? dawn.onAction : cs.onSurfaceVariant),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

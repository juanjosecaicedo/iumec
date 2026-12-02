import 'package:material_ui/material_ui.dart';

/// A musical key such as "G" or "Am". [highlighted] marks one that was changed
/// for a single service, the only use of green here besides selection.
class WorshipKeyChip extends StatelessWidget {
  final String label;
  final bool highlighted;

  const WorshipKeyChip(this.label, {super.key, this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 36),
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: highlighted ? cs.primaryContainer : cs.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: highlighted ? cs.onPrimaryContainer : cs.onSurface,
        ),
      ),
    );
  }
}

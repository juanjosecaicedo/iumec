import 'package:material_ui/material_ui.dart';

/// A division's name in a rounded tile; the new one is outlined, and lit when
/// the member moved up.
class ChallengeLeagueBadge extends StatelessWidget {
  final String name;
  final bool target;
  final bool up;

  const ChallengeLeagueBadge({super.key, required this.name, this.target = false, this.up = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lit = target && up;

    return Container(
      constraints: const BoxConstraints(minWidth: 96),
      height: 96,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: lit ? cs.primaryContainer : cs.surfaceContainer,
        border: target ? Border.all(color: up ? cs.primary : cs.outline, width: 2) : null,
      ),
      child: Text(name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: lit ? cs.primary : cs.onSurface)),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

/// White card with a thin border, tappable when [onTap] is given.
class ChallengeGameCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final bool highlighted;

  const ChallengeGameCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(LuminaFaithDesignSystem.radiusLg);

    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: highlighted ? cs.primary : cs.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// A thin rounded bar that fills to [value] (0–1).
class ChallengeBar extends StatelessWidget {
  final double value;
  final bool active;
  final double height;

  const ChallengeBar({super.key, required this.value, this.active = false, this.height = 6});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1).toDouble(),
        minHeight: height,
        backgroundColor: cs.outlineVariant,
        color: active ? cs.primary : cs.onSurface,
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// Small card of a game: its icon, what the member has won, and where they are.
class HomeGameTile extends StatelessWidget {
  final IconData icon;
  final Widget? score;
  final String title;
  final String detail;
  final VoidCallback onTap;

  const HomeGameTile({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
    this.score,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 24, color: cs.onSurface),
                  const Spacer(),
                  ?score,
                ],
              ),
              const SizedBox(height: 10),
              Text(title, style: LuminaFaithDesignSystem.interText(15, weight: FontWeight.w600, height: 1.4)),
              Text(
                detail,
                style: LuminaFaithDesignSystem.interText(14, height: 1.4, color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A number won in a game, with its sign.
class HomeGameScore extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color? textColor;
  final int value;
  final String label;

  const HomeGameScore({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label: $value',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 4),
        Text('$value', style: LuminaFaithDesignSystem.interText(14, weight: FontWeight.w700, color: textColor)),
      ],
    ),
  );
}

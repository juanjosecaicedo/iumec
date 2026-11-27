import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge.dart';

/// A large, full-width answer option, easy to read and tap.
class ChallengeOptionButton extends StatelessWidget {
  final DailyChallengeOption option;
  final bool selected;
  final VoidCallback? onTap;

  const ChallengeOptionButton({
    super.key,
    required this.option,
    required this.selected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(LuminaFaithDesignSystem.radiusLg);

    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: selected ? cs.primaryContainer : cs.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? cs.primary : cs.outline,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: selected ? cs.primary : cs.surfaceContainer,
                    foregroundColor: selected ? cs.onPrimary : cs.onSurfaceVariant,
                    child: Text(
                      option.letter,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      option.text,
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: selected ? cs.onPrimaryContainer : cs.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

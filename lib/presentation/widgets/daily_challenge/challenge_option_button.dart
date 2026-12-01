import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge.dart';
import 'motion/challenge_motion.dart';

/// A large, full-width answer option, easy to read and tap. Selecting it
/// fades in the green fill, grows it slightly and gives a light tick.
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
    final duration = ChallengeMotion.of(context, ChallengeMotion.quick);
    final tap = onTap;

    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: AnimatedScale(
        scale: selected ? 1.02 : 1,
        duration: duration,
        curve: ChallengeMotion.change,
        child: AnimatedContainer(
          duration: duration,
          curve: ChallengeMotion.change,
          constraints: const BoxConstraints(minHeight: 64),
          decoration: BoxDecoration(
            color: selected ? cs.primaryContainer : cs.surface,
            borderRadius: radius,
            border: Border.all(color: selected ? cs.primary : cs.outline, width: selected ? 2 : 1),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: tap == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      tap();
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: duration,
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? cs.primary : cs.surfaceContainer,
                      ),
                      child: Text(
                        option.letter,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: selected ? cs.onPrimary : cs.onSurfaceVariant,
                        ),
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
      ),
    );
  }
}

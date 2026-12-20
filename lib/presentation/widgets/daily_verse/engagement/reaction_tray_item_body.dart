import 'package:material_ui/material_ui.dart';
import 'reaction_emoji.dart';
import 'reaction_tray_motion.dart';

/// Visual part of a tray reaction: selected ring, animated emoji, the dot
/// under the viewer's reaction and the floating label.
class ReactionTrayItemBody extends StatelessWidget {
  final String type;
  final Animation<double> entry;
  final AnimationController pop;
  final bool active;
  final bool dimmed;
  final bool selected;
  final Widget label;

  const ReactionTrayItemBody({
    super.key,
    required this.type,
    required this.entry,
    required this.pop,
    required this.active,
    required this.dimmed,
    required this.selected,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    const motion = ReactionTrayMotion.hover;
    final ring = Colors.white.withValues(alpha: selected ? 0.32 : 0);
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedContainer(
            duration: motion,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: selected ? 0.18 : 0),
              border: Border.all(color: ring),
            ),
          ),
          AnimatedBuilder(
            animation: Listenable.merge([entry, pop]),
            builder: (context, child) {
              final t = Curves.easeOutBack.transform(entry.value);
              final popScale = pop.isAnimating ? ReactionTrayMotion.popScale.evaluate(pop) : 1.0;
              return Opacity(
                opacity: entry.value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, 18 * (1 - t)),
                  child: Transform.scale(scale: (0.4 + 0.6 * t) * popScale, child: child),
                ),
              );
            },
            child: AnimatedSlide(
              offset: Offset(0, active ? -0.32 : 0),
              duration: motion,
              curve: Curves.easeOutBack,
              child: AnimatedScale(
                scale: active ? 1.5 : (dimmed ? 0.88 : 1),
                duration: motion,
                curve: Curves.easeOutBack,
                child: AnimatedOpacity(
                  opacity: dimmed && !active ? 0.7 : 1,
                  duration: motion,
                  child: ReactionEmoji(type: type, size: 27),
                ),
              ),
            ),
          ),
          if (selected)
            Positioned(
              bottom: 3,
              child: Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
            ),
          Positioned(bottom: 62, child: label),
        ],
      ),
    );
  }
}

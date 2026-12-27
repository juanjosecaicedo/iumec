import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../motion/challenge_motion.dart';
import '../motion/challenge_pulse.dart';

/// How an option looks at each moment of the question.
enum ChallengeOptionLook { open, picked, waiting, right, wrong, faded }

/// One answer in play, with its own color. The verdict lands on it: the right
/// one turns green and jumps, a wrong one turns red and shakes.
class ChallengePlayOption extends StatelessWidget {
  final DailyChallengeOption option;
  final Color tone;
  final ChallengeOptionLook look;
  final VoidCallback? onTap;

  const ChallengePlayOption({super.key, required this.option, required this.tone, required this.look, this.onTap});

  bool get _verdict => look == ChallengeOptionLook.right || look == ChallengeOptionLook.wrong;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fill = switch (look) {
      ChallengeOptionLook.picked || ChallengeOptionLook.waiting => tone,
      ChallengeOptionLook.right => LuminaFaithDesignSystem.answerRight,
      ChallengeOptionLook.wrong => LuminaFaithDesignSystem.answerWrong,
      _ => null,
    };
    final radius = BorderRadius.circular(18);
    final quick = ChallengeMotion.of(context, ChallengeMotion.quick);

    return Semantics(
      selected: look == ChallengeOptionLook.picked || look == ChallengeOptionLook.waiting,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: AnimatedOpacity(
        opacity: look == ChallengeOptionLook.faded ? 0.38 : 1,
        duration: quick,
        child: _move(
          context,
          AnimatedContainer(
            duration: quick,
            constraints: const BoxConstraints(minHeight: 60),
            decoration: BoxDecoration(
              color: fill ?? cs.surface,
              borderRadius: radius,
              border: Border.all(color: fill ?? cs.outline, width: 2),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(borderRadius: radius, onTap: onTap, child: _content(cs, fill)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(ColorScheme cs, Color? fill) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: fill == null ? tone : Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Text(option.letter, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: fill ?? Colors.white)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(option.text, style: TextStyle(fontSize: 17, height: 1.3, fontWeight: FontWeight.w700, color: fill == null ? cs.onSurface : Colors.white)),
          ),
          if (_verdict) Icon(look == ChallengeOptionLook.right ? Icons.check_rounded : Icons.close_rounded, size: 28, color: Colors.white),
        ]),
      );

  /// The pulse while waiting, and once the jump of the right answer or the
  /// shake of a wrong one.
  Widget _move(BuildContext context, Widget child) => TweenAnimationBuilder<double>(
        key: ValueKey(_verdict),
        tween: Tween(begin: _verdict && !ChallengeMotion.reduced(context) ? 0 : 1, end: 1),
        duration: const Duration(milliseconds: 520),
        child: look == ChallengeOptionLook.waiting ? ChallengePulse(child: child) : child,
        builder: (context, t, child) => Transform.translate(
          offset: look == ChallengeOptionLook.wrong
              ? Offset(math.sin(t * math.pi * 5) * 8 * (1 - t), 0)
              : Offset(0, -math.sin(t * math.pi) * 10),
          child: child,
        ),
      );
}

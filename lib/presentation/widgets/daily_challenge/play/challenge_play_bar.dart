import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../games/game_sound_button.dart';
import '../motion/challenge_motion.dart';

/// The top of a question: close, one segment per question of the day and the
/// sound button.
class ChallengePlayBar extends StatelessWidget {
  final int done;
  final int total;

  const ChallengePlayBar({super.key, required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final dawn = LuminaFaithDesignSystem.dawn(context);
    return Row(children: [
      IconButton(
        color: dawn.ink,
        tooltip: context.tr('Cerrar'),
        icon: const Icon(Icons.close_rounded),
        onPressed: () => Navigator.of(context).pop(),
      ),
      const SizedBox(width: 4),
      for (var i = 0; i < total; i++)
        Expanded(
          child: AnimatedContainer(
            duration: ChallengeMotion.of(context, ChallengeMotion.normal),
            height: 10,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(color: i < done ? dawn.ink : dawn.track, borderRadius: BorderRadius.circular(999)),
          ),
        ),
      const SizedBox(width: 4),
      GameSoundButton(color: dawn.ink),
    ]);
  }
}

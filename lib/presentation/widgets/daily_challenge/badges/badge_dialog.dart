import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_league.dart';
import '../../games/game_feel.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_bar.dart';
import '../../games/stage/game_button.dart';
import '../motion/challenge_confetti.dart';
import '../motion/challenge_motion.dart';
import 'badge_look.dart';
import 'badge_medal.dart';

Future<void> showBadge(BuildContext context, ChallengeBadge badge) =>
    showDialog<void>(context: context, builder: (_) => BadgeDialog(badge: badge));

/// A badge up close: it turns to face the member and tells what the next
/// level asks.
class BadgeDialog extends StatefulWidget {
  final ChallengeBadge badge;

  const BadgeDialog({super.key, required this.badge});

  @override
  State<BadgeDialog> createState() => _BadgeDialogState();
}

class _BadgeDialogState extends State<BadgeDialog> {
  Timer? _second;

  @override
  void initState() {
    super.initState();
    GameFeel.light();
    if (!widget.badge.earned) return GameFeel.solo(GameSound.tap);
    GameFeel.solo(GameSound.star, step: 1);
    _second = Timer(const Duration(milliseconds: 550), () => GameFeel.solo(GameSound.star, step: 2));
  }

  @override
  void dispose() {
    _second?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final b = widget.badge;
    final next = b.nextThreshold;
    final color = b.earned ? BadgeLook.of(b.badge).color : GamePalette.badgeOff;
    final left = next == null ? 0 : (next - b.value).clamp(0, next);
    final state = next == null
        ? context.tr('Llegaste al último nivel')
        : b.earned || b.value > 0
            ? context.tr(left == 1 ? 'Te falta 1' : 'Te faltan {n}').replaceAll('{n}', '$left')
            : context.tr('Todavía no la tienes');

    return Dialog(
      backgroundColor: c.card,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ChallengeConfetti(
              play: b.earned && !ChallengeMotion.reduced(context),
              delay: const Duration(milliseconds: 550),
              colors: [color, GamePalette.star, GamePalette.goldLight],
              child: GameAnimated(GameMove.flip, child: BadgeMedal(badge: b.badge, width: 150, earned: b.earned)),
            ),
            const SizedBox(height: 14),
            Text('${b.name} ${BadgeLook.roman(next == null ? b.level : b.level + 1)}', textAlign: TextAlign.center, style: GamePalette.title(24, color: c.ink)),
            const SizedBox(height: 14),
            Text(b.description, textAlign: TextAlign.center, style: GamePalette.text(15, color: c.muted)),
            const SizedBox(height: 14),
            GameBar(value: b.ratio, height: 12, color: color, track: c.soft),
            const SizedBox(height: 14),
            Text(state, textAlign: TextAlign.center, style: GamePalette.text(15, weight: FontWeight.w700, color: c.ink)),
            const SizedBox(height: 14),
            GameButton(label: context.tr('Seguir'), color: c.accent, textColor: c.onAccent, onPressed: () => Navigator.of(context).pop()),
          ]),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../badges/badge_look.dart';

/// The color and the words of each celebration.
class CelebrationLook {
  final Color color;
  final String kicker;
  final String title;
  final String text;
  final String? prize;

  const CelebrationLook({required this.color, required this.kicker, required this.title, required this.text, this.prize});

  /// A spent shield is good news, not a party.
  static bool calm(ChallengeEvent event) => event.type == ChallengeEvent.freezeUsed;

  static CelebrationLook of(BuildContext context, ChallengeEvent event) {
    final points = event.points ?? 0;
    final prize = points > 0 ? '+$points ${context.tr('pts')}' : null;
    final left = event.freezes ?? 0;
    return switch (event.type) {
      ChallengeEvent.milestone => CelebrationLook(
          color: GamePalette.night,
          kicker: context.tr('Hito de racha'),
          title: context.tr('¡{n} días seguidos!').replaceAll('{n}', '${event.days}'),
          text: context.tr('Tu constancia buscando la Palabra cada día da fruto.'),
          prize: prize,
        ),
      ChallengeEvent.badgeEarned => CelebrationLook(
          color: GamePalette.blue,
          kicker: context.tr('Nueva insignia'),
          title: '${event.name ?? ''} ${BadgeLook.roman(event.level)}'.trim(),
          text: context.tr('Sigue respondiendo para subir de nivel.'),
          prize: prize ?? context.tr('Nivel {n}').replaceAll('{n}', BadgeLook.roman(event.level)),
        ),
      _ => CelebrationLook(
          color: GamePalette.teal,
          kicker: context.tr('Protector usado'),
          title: context.tr('Tu racha sigue viva'),
          text: context.tr('Un día quedó sin responder, pero un protector cuidó tu racha.'),
          prize: context.tr(left == 1 ? 'Te queda 1' : 'Te quedan {n}').replaceAll('{n}', '$left'),
        ),
    };
  }
}

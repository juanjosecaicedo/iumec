import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../../games/art/emblem_art.dart';
import '../../games/art/game_svg.dart';

/// How many shields the member keeps, what they do and the last one used.
class StreakShieldCard extends StatelessWidget {
  final ChallengeStreakInfo streak;

  const StreakShieldCard({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    final used = streak.lastFreezeUsedOn;
    final spanish = Localizations.localeOf(context).languageCode != 'en';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: GamePalette.teal, borderRadius: BorderRadius.circular(20)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const GameSvg(shieldArt, viewBox: shieldGrid, width: 52, height: 60),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              context.tr('Tienes {n} de {max} protectores').replaceAll('{n}', '${streak.freezes}').replaceAll('{max}', '${streak.freezesMax}'),
              style: GamePalette.text(16, weight: FontWeight.w700, color: Colors.white),
            ),
            const SizedBox(height: 3),
            Text(
              context.tr('Si un día no alcanzas a responder, uno se usa solo y tu racha sigue viva.'),
              style: GamePalette.text(14, height: 20 / 14, color: Colors.white),
            ),
            const SizedBox(height: 3),
            Text(
              used == null
                  ? context.tr('Ganas uno cada {n} días de racha').replaceAll('{n}', '${streak.freezeEvery}')
                  : context
                      .tr('Último uso: {date}')
                      .replaceAll('{date}', DateFormat(spanish ? "EEEE d 'de' MMMM" : 'EEEE, MMMM d', spanish ? 'es' : 'en').format(used)),
              style: GamePalette.text(13, color: Colors.white),
            ),
          ]),
        ),
      ]),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../../games/art/emblem_art.dart';
import '../../games/art/game_svg.dart';
import '../game/challenge_dashed_ring.dart';
import '../play/challenge_flame.dart';

/// The last seven days: a flame when answered, a shield when one covered the
/// day, and a dashed circle for today while it waits.
class HubWeek extends StatelessWidget {
  final List<ChallengeStreakDay> days;

  const HubWeek({super.key, required this.days});

  static const _es = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
  static const _en = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final names = Localizations.localeOf(context).languageCode == 'en' ? _en : _es;
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      for (final day in days)
        Semantics(
          label: '${names[day.date.weekday - 1]}: ${context.tr(_label(day.state))}',
          excludeSemantics: true,
          child: Column(children: [
            Text(names[day.date.weekday - 1], style: GamePalette.text(11, weight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 5),
            _day(day.state),
          ]),
        ),
    ]);
  }

  Widget _day(String state) {
    if (state == 'today') return const ChallengeDashedRing(color: GamePalette.nightToday, width: 2, child: SizedBox.square(dimension: 36));
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: GamePalette.nightTrack, shape: BoxShape.circle),
      child: switch (state) {
        'answered' => const ChallengeFlame(size: 20),
        'frozen' => const GameSvg(plainShield, viewBox: shieldGrid, width: 17, height: 20),
        _ => null,
      },
    );
  }

  static String _label(String state) => switch (state) {
        'answered' => 'Respondido',
        'frozen' => 'Protegido',
        'today' => 'Hoy',
        'rest' => 'Sin pregunta',
        _ => 'Sin responder',
      };
}

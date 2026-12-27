import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../game/challenge_dashed_ring.dart';

/// A day of the calendar: orange when it was answered in the streak that is
/// [running], teal when a shield covered it, grey when it was answered in an
/// earlier one, and with a dashed ring while today waits.
class StreakDay extends StatelessWidget {
  final ChallengeStreakDay day;
  final bool running;

  const StreakDay({super.key, required this.day, required this.running});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final answered = day.state == 'answered';
    final frozen = day.state == 'frozen';
    final fill = answered ? (running ? GamePalette.streakDay : c.soft) : (frozen ? GamePalette.covered : null);
    final now = DateTime.now();
    final today = DateUtils.isSameDay(day.date, now);

    Widget circle = Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
      child: Text(
        '${day.date.day}',
        textScaler: TextScaler.noScaling,
        style: GamePalette.text(14, weight: FontWeight.w700, color: (answered && running) || frozen ? Colors.white : c.muted),
      ),
    );
    if (day.state == 'today') circle = ChallengeDashedRing(color: GamePalette.streakDay, width: 2, child: circle);
    if (today && answered) {
      // It lands when the flame grows.
      circle = GameAnimated(GameMove.pop, delay: const Duration(milliseconds: 900), child: circle);
    }
    final state = switch (day.state) {
      'answered' => 'Respondido',
      'frozen' => 'Protegido',
      'today' => 'Hoy',
      'rest' => 'Sin pregunta',
      'upcoming' => 'Próximamente',
      _ => 'Sin responder',
    };
    return Semantics(label: '${day.date.day} ${context.tr(state)}', excludeSemantics: true, child: circle);
  }
}

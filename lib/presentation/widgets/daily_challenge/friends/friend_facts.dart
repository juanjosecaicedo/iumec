import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../challenge_labels.dart';
import 'friend_labels.dart';

/// What the invited member needs to know: when, how it is played, how it is
/// won and that they can leave.
class FriendFacts extends StatelessWidget {
  final FriendChallengeDetail detail;

  const FriendFacts({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final d = detail;
    final s = d.summary;
    final when = '${ChallengeLabels.span(context, s.startsOn, s.endsOn)}, ${FriendLabels.t(context, '{n} días', {'n': s.days})}. ${FriendLabels.scope(context, s)}.';
    return Column(children: [
      _fact(context, Icons.calendar_today_outlined, GamePalette.podiumBlue, when),
      _fact(context, Icons.lightbulb_outline, GamePalette.wood, context.tr('Juegas con las preguntas del reto diario, nada extra.')),
      _fact(
        context,
        Icons.groups_outlined,
        GamePalette.podiumViolet,
        s.isTeams
            ? FriendLabels.t(context, 'Tu equipo suma el promedio de sus puntos y +{n} cada día que todos responden.', {'n': d.bonus})
            : context.tr('Cada quien suma sus propios puntos del reto diario.'),
      ),
      _fact(context, Icons.logout, GamePalette.slate, context.tr('Puedes salir del reto antes de que empiece.')),
    ]);
  }

  Widget _fact(BuildContext context, IconData icon, Color color, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(13)),
            child: Icon(icon, size: 22, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: GamePalette.text(15, height: 1.4, color: GamePalette.of(context).ink))),
        ]),
      );
}

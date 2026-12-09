import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import '../game/challenge_glyph.dart';
import 'competition_labels.dart';

/// "¡Fuiste elegido!" with the votes, or the result of the election for everyone else.
class CompetitionElectedHeader extends StatelessWidget {
  final ChallengeCompetitionDetail detail;
  final bool isMe;

  const CompetitionElectedHeader({super.key, required this.detail, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = detail;
    final days = CompetitionLabels.range(context, d.competition.startsOn, d.competition.endsOn);
    final title = isMe ? context.tr('¡Fuiste elegido!') : context.tr('Ya hay representantes');
    final body = isMe
        ? context
            .tr('Representas a {unit} con {v} votos. Responde la ronda de cada día ({days}).')
            .replaceAll('{v}', '${d.myCandidacy?.votesCount ?? 0}')
        : context.tr('Ellos responderán las preguntas por {unit} ({days}). Anímalos y sigue la clasificación.');

    return Column(children: [
      Container(
        width: 80,
        height: 80,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: isMe ? cs.primaryContainer : cs.surfaceContainer),
        child: ChallengeGlyph(ChallengeGlyphKind.medal, size: 40, color: isMe ? cs.primary : cs.onSurfaceVariant),
      ),
      const SizedBox(height: 14),
      Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text(
        body.replaceAll('{unit}', d.myUnit.name).replaceAll('{days}', days),
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 15, height: 1.45, color: cs.onSurfaceVariant),
      ),
    ]);
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import '../game/challenge_game_card.dart';
import 'competition_labels.dart';

/// The featured competition in the hub: image, stage and what to do now.
class CompetitionHubCard extends StatelessWidget {
  final ChallengeCompetition competition;
  final VoidCallback onTap;

  const CompetitionHubCard({super.key, required this.competition, required this.onTap});

  String _line(BuildContext context) {
    final c = competition;
    final unit = c.unitName;
    final text = switch (c.stage) {
      CompetitionStage.applications when c.hasApplied => context.tr('Ya estás postulado. Invita a {unit} a votar.'),
      CompetitionStage.applications => context.tr('Postúlate para representar a {unit}.'),
      CompetitionStage.voting => context.tr('La votación está abierta: elige a los representantes de {unit}.'),
      CompetitionStage.active when c.isRepresentative => context.tr('Eres representante: responde la ronda de hoy.'),
      CompetitionStage.active => context.tr('{unit} compite. Quedan {n} días.').replaceAll('{n}', '${c.daysLeft}'),
      CompetitionStage.scheduled => context.tr('Empieza el {date}.').replaceAll('{date}', MaterialLocalizations.of(context).formatMediumDate(c.startsOn)),
      CompetitionStage.finished => context.tr('Terminó. Mira cómo quedó {unit}.'),
    };
    return text.replaceAll('{unit}', unit);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = competition;
    final needsMe = (c.stage == CompetitionStage.applications && !c.hasApplied) ||
        c.stage == CompetitionStage.voting ||
        (c.stage == CompetitionStage.active && c.isRepresentative);
    final hasImage = c.imageUrl != null && c.imageUrl!.isNotEmpty;

    return ChallengeGameCard(
      onTap: onTap,
      highlighted: needsMe,
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 96,
            height: 54,
            child: hasImage
                ? Image.network(webHtmlElementStrategy: WebHtmlElementStrategy.fallback, c.imageUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => ColoredBox(color: cs.surfaceContainer))
                : ColoredBox(color: cs.surfaceContainer, child: Icon(Icons.emoji_events_outlined, color: cs.onSurfaceVariant)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              '${CompetitionLabels.stage(context, c.stage)} · ${c.betweenChurches ? context.tr('Entre iglesias') : context.tr('Entre células')}',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: needsMe ? cs.primary : cs.onSurfaceVariant),
            ),
            Text(c.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis),
            Text(_line(context), style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant), maxLines: 2, overflow: TextOverflow.ellipsis),
          ]),
        ),
        Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
      ]),
    );
  }
}

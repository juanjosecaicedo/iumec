import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import '../game/challenge_game_card.dart';
import 'competition_avatar.dart';

/// A candidate with their streak, right answers and message, and the vote button.
class CompetitionCandidateTile extends StatelessWidget {
  final CompetitionCandidate candidate;
  final bool voted;

  /// Null when the member can't vote for them now.
  final VoidCallback? onToggle;
  final bool showButton;

  const CompetitionCandidateTile({super.key, required this.candidate, required this.voted, this.onToggle, this.showButton = true});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = candidate;
    final meta = context.tr('racha {s} días · {c} aciertos').replaceAll('{s}', '${c.streak}').replaceAll('{c}', '${c.correctCount}');

    return ChallengeGameCard(
      highlighted: voted,
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CompetitionAvatar(name: c.name, highlighted: voted),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(c.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
                if (c.isMe) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(6)),
                    child: Text(context.tr('Tú'), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
                  ),
                ],
              ]),
              Text(meta, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ]),
          ),
          if (showButton && !c.isMe) ...[
            const SizedBox(width: 8),
            voted
                ? FilledButton.tonal(onPressed: onToggle, child: Text(context.tr('Votado')))
                : OutlinedButton(onPressed: onToggle, child: Text(context.tr('Votar'))),
          ],
        ]),
        const SizedBox(height: 8),
        Text(
          c.pitch == null || c.pitch!.isEmpty ? context.tr('Sin mensaje.') : '«${c.pitch!}»',
          style: TextStyle(fontSize: 14, height: 1.4, color: c.pitch == null ? cs.onSurfaceVariant : cs.onSurface),
        ),
      ]),
    );
  }
}

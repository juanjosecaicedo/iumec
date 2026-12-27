import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../providers/daily_challenge_extras_provider.dart';
import 'challenge_rank_hidden_note.dart';

/// Above the list, why the member is not in it: they hide from the ranking,
/// or have no points yet.
class ChallengeRankNote extends StatelessWidget {
  final DailyChallengeExtrasProvider provider;

  const ChallengeRankNote({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final ranking = provider.ranking!;
    if (ranking.hidden) return ChallengeRankHiddenNote(provider: provider);
    final c = GamePalette.of(context);
    final message = switch (ranking.period) {
      'week' => 'Cada punto que ganes esta semana te sube de puesto.',
      'month' => 'Cada punto que ganes este mes te sube de puesto.',
      _ => 'Cada punto que ganes te sube de puesto.',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 20),
      child: Column(children: [
        Icon(Icons.emoji_events_outlined, size: 32, color: c.muted),
        const SizedBox(height: 8),
        Text(
          context.tr(ranking.around.isEmpty ? 'Aún no hay puntos en este período' : 'Responde el reto de hoy para entrar al ranking'),
          textAlign: TextAlign.center,
          style: GamePalette.text(16, weight: FontWeight.w700, color: c.ink),
        ),
        const SizedBox(height: 4),
        Text(context.tr(message), textAlign: TextAlign.center, style: GamePalette.text(14, color: c.muted)),
      ]),
    );
  }
}

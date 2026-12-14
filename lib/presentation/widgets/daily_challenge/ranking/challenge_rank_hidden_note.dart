import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_challenge_extras_provider.dart';
import 'challenge_rank_menu.dart';

/// Above the list when the member chose not to appear in the ranking.
class ChallengeRankHiddenNote extends StatelessWidget {
  final DailyChallengeExtrasProvider provider;

  const ChallengeRankHiddenNote({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      child: Column(children: [
        Icon(Icons.visibility_off_outlined, size: 32, color: cs.onSurfaceVariant),
        const SizedBox(height: 8),
        Text(context.tr('No apareces en el ranking'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(
          context.tr('Nadie ve tu nombre ni tus puntos aquí. Tus puntos y tu racha siguen guardados.'),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: provider.savingVisibility ? null : () => setChallengeRankHidden(context, provider, false),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
          child: Text(context.tr('Volver a aparecer')),
        ),
      ]),
    );
  }
}

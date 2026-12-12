import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/word_search_ranking_provider.dart';
import 'ws_rank_menu.dart';

/// In place of the list when the member chose not to appear in the rankings.
class WsRankHiddenNote extends StatelessWidget {
  final WordSearchRankingProvider provider;

  const WsRankHiddenNote({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      child: Column(children: [
        Icon(Icons.visibility_off_outlined, size: 32, color: cs.onSurfaceVariant),
        const SizedBox(height: 8),
        Text(context.tr('No apareces en las posiciones'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(
          context.tr('Nadie ve tu nombre ni tus estrellas aquí. Tus niveles y estrellas siguen guardados.'),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: provider.savingVisibility ? null : () => setRankHidden(context, provider, false),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
          child: Text(context.tr('Volver a aparecer')),
        ),
      ]),
    );
  }
}

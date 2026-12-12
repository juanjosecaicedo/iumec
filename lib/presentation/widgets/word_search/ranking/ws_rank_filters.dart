import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/word_search_ranking.dart';
import '../../../providers/word_search_ranking_provider.dart';

/// This week or always, and my church or every church.
class WsRankPeriodTabs extends StatelessWidget {
  final WordSearchRankingProvider provider;

  const WsRankPeriodTabs({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget tab(WordSearchRankPeriod period, String label) {
      final selected = provider.period == period;
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          child: Material(
            color: selected ? cs.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => provider.setPeriod(period),
              child: SizedBox(
                height: 44,
                child: Center(
                  child: Text(context.tr(label), style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: selected ? cs.primary : cs.onSurfaceVariant)),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [tab(WordSearchRankPeriod.week, 'Esta semana'), tab(WordSearchRankPeriod.all, 'Siempre')]),
    );
  }
}

class WsRankScopeChips extends StatelessWidget {
  final WordSearchRankingProvider provider;
  final bool showReset;

  const WsRankScopeChips({super.key, required this.provider, this.showReset = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget chip(WordSearchRankScope scope, String label) {
      final selected = provider.scope == scope;
      return Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? cs.primaryContainer : cs.surface,
          shape: StadiumBorder(side: BorderSide(color: selected ? cs.primaryContainer : cs.outline)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => provider.setScope(scope),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              child: Text(context.tr(label), style: TextStyle(fontSize: 13, fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: selected ? cs.primary : cs.onSurface)),
            ),
          ),
        ),
      );
    }

    return Row(mainAxisSize: showReset ? MainAxisSize.max : MainAxisSize.min, children: [
      chip(WordSearchRankScope.church, 'Mi sede'),
      const SizedBox(width: 8),
      chip(WordSearchRankScope.all, 'Todas las sedes'),
      if (showReset && provider.period == WordSearchRankPeriod.week) ...[
        const Spacer(),
        Flexible(child: Text(context.tr('Se reinicia el lunes'), textAlign: TextAlign.right, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant))),
      ],
    ]);
  }
}

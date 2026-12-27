import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../providers/word_search_ranking_provider.dart';

/// Menu of the ranking: whether the member appears in it.
class WsRankMenu extends StatelessWidget {
  final WordSearchRankingProvider provider;

  const WsRankMenu({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final hidden = provider.board?.hidden ?? false;
    final c = GamePalette.of(context);
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: c.card, shape: BoxShape.circle),
      child: PopupMenuButton<bool>(
        tooltip: context.tr('Opciones'),
        padding: EdgeInsets.zero,
        icon: Icon(Icons.adaptive.more, size: 22, color: c.ink),
        enabled: !provider.savingVisibility,
        onSelected: (wasHidden) => setRankHidden(context, provider, !wasHidden),
        itemBuilder: (context) => [
          CheckedPopupMenuItem<bool>(
            value: hidden,
            checked: !hidden,
            child: Text(context.tr('Aparecer en las posiciones')),
          ),
        ],
      ),
    );
  }
}

/// Saves the choice and tells the member what changed (or why it failed).
Future<void> setRankHidden(BuildContext context, WordSearchRankingProvider provider, bool hidden) async {
  final messenger = ScaffoldMessenger.of(context);
  final error = await provider.setHidden(hidden);
  if (!context.mounted) return;
  final text = error ?? (hidden ? 'Ya no apareces en las posiciones.' : 'Vuelves a aparecer en las posiciones.');
  messenger.showSnackBar(SnackBar(content: Text(context.tr(text))));
}

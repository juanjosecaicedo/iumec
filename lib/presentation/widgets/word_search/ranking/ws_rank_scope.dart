import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/word_search_ranking.dart';
import '../../../providers/word_search_ranking_provider.dart';
import '../../games/game_feel.dart';

/// Who is compared, the member's church or all of them, and until when.
class WsRankScope extends StatelessWidget {
  final WordSearchRankingProvider provider;

  const WsRankScope({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    Widget chip(WordSearchRankScope scope, String label) {
      final on = provider.scope == scope;
      return Semantics(
        selected: on,
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: () {
            GameFeel.solo(GameSound.tap);
            provider.setScope(scope);
          },
          // 44 to touch, 36 to see.
          child: Container(
            height: 36,
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: on ? GamePalette.podiumBlue : c.soft, borderRadius: BorderRadius.circular(99)),
            child: Text(context.tr(label), style: GamePalette.text(13, weight: FontWeight.w700, color: on ? Colors.white : c.ink)),
          ),
        ),
      );
    }

    return Row(children: [
      chip(WordSearchRankScope.church, 'Mi sede'),
      const SizedBox(width: 8),
      chip(WordSearchRankScope.all, 'Todas las sedes'),
      const SizedBox(width: 8),
      if (provider.period == WordSearchRankPeriod.week)
        Expanded(child: Text(context.tr('Hasta el lunes'), textAlign: TextAlign.right, style: GamePalette.text(12, color: c.muted))),
    ]);
  }
}

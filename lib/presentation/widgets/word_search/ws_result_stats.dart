import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/word_search_play.dart';
import '../daily_challenge/motion/challenge_count_up.dart';
import 'ws_card.dart';
import 'ws_clock_text.dart';

/// Time, hints and points of the play.
class WsResultStats extends StatelessWidget {
  final WordSearchLevelResult result;

  const WsResultStats({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 20, fontWeight: FontWeight.w700);
    final items = <(Widget, String)>[
      (Text(formatWsDuration(Duration(milliseconds: result.durationMs)), style: style), context.tr('Tiempo')),
      (Text('${result.hintsUsed}', style: style), context.tr('Pistas')),
      // The points count up while the stars appear.
      (ChallengeCountUp(value: result.points, prefix: '+', style: style), context.tr('Puntos')),
    ];
    return Row(
      children: [
        for (final (value, label) in items) ...[
          Expanded(
            child: WsCard(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  value,
                  Text(label, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          ),
          if (label != items.last.$2) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../../../../domain/entities/daily_challenge_ranking.dart';
import '../../games/game_feel.dart';
import 'history_day_card.dart';

/// The earlier days, one card each and only one open at a time: the latest,
/// until the member touches another.
class HistoryDays extends StatefulWidget {
  final List<DailyChallengeHistoryDay> days;
  final ValueChanged<DailyChallengeQuestion> onOpen;

  const HistoryDays({super.key, required this.days, required this.onOpen});

  @override
  State<HistoryDays> createState() => _HistoryDaysState();
}

class _HistoryDaysState extends State<HistoryDays> {
  late DateTime? _open = widget.days.firstOrNull?.date;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final day in widget.days)
          Padding(
            key: ValueKey(day.date),
            padding: const EdgeInsets.only(bottom: 12),
            child: HistoryDayCard(
              day: day,
              open: day.date == _open,
              onOpen: widget.onOpen,
              onToggle: () {
                GameFeel.solo(GameSound.tap);
                setState(() => _open = day.date == _open ? null : day.date);
              },
            ),
          ),
      ]);
}

import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../../../providers/daily_challenge_extras_provider.dart';
import '../challenge_message_view.dart';
import 'history_days.dart';

/// The list of earlier days with the button for more, or why it is empty.
class HistoryPanel extends StatelessWidget {
  final DailyChallengeExtrasProvider history;
  final ValueChanged<DailyChallengeQuestion> onOpen;

  const HistoryPanel({super.key, required this.history, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final days = history.history;
    final error = history.historyError;
    if (days.isEmpty) {
      if (error != null) {
        return Center(
          child: ChallengeMessageView(icon: Icons.history_rounded, title: error, onRetry: () => history.loadHistory(reset: true)),
        );
      }
      // Nothing loaded and nothing more to load: there are none.
      return Center(
        child: history.historyLoading || history.historyHasMore
            ? const Padding(padding: EdgeInsets.all(48), child: CircularProgressIndicator())
            : ChallengeMessageView(icon: Icons.history_rounded, title: context.tr('Aún no hay retos anteriores')),
      );
    }

    final c = GamePalette.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      HistoryDays(days: days, onOpen: onOpen),
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(error, textAlign: TextAlign.center, style: GamePalette.text(14, color: c.muted)),
        ),
      if (history.historyHasMore)
        OutlinedButton(
          onPressed: history.historyLoading ? null : history.loadHistory,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            foregroundColor: c.ink,
            side: BorderSide(color: c.line, width: 2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: GamePalette.text(16, weight: FontWeight.w700),
          ),
          child: history.historyLoading
              ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
              : Text(context.tr('Ver días anteriores')),
        ),
    ]);
  }
}

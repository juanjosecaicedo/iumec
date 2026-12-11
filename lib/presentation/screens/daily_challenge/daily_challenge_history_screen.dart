import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge.dart';
import '../../providers/daily_challenge_extras_provider.dart';
import '../../widgets/daily_challenge/challenge_history_day_card.dart';
import '../../widgets/daily_challenge/challenge_message_view.dart';
import '../../widgets/daily_challenge/challenge_single_attempt_note.dart';
import '../../widgets/daily_challenge/motion/challenge_fade_in.dart';
import 'daily_challenge_play.dart';
import 'daily_challenge_result_screen.dart';
import 'daily_challenge_routes.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';

/// Earlier days, to review answers or practice the ones not answered.
class DailyChallengeHistoryScreen extends StatefulWidget {
  const DailyChallengeHistoryScreen({super.key});

  @override
  State<DailyChallengeHistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<DailyChallengeHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailyChallengeExtrasProvider>().loadHistory(reset: true);
    });
  }

  Future<void> _open(DailyChallengeQuestion question) async {
    final extras = context.read<DailyChallengeExtrasProvider>();
    final answer = question.answer;
    if (answer != null) {
      await pushDailyChallenge(context, DailyChallengeResultScreen(question: question, answer: answer));
      return;
    }
    await pushDailyChallenge(context, dailyChallengePlayScreen(question, isPractice: true));
    await extras.refreshQuestion(question.id);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyChallengeExtrasProvider>();
    final days = provider.history;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Retos anteriores'))),
      body: ChallengeReadable(child: RefreshIndicator(
        onRefresh: () => provider.loadHistory(reset: true),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const ChallengeSingleAttemptNote(isPractice: true),
            const SizedBox(height: 12),
            if (days.isEmpty && provider.historyLoading)
              const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
            else if (days.isEmpty && provider.historyError != null)
              ChallengeMessageView(
                icon: Icons.history_rounded,
                title: provider.historyError!,
                onRetry: () => provider.loadHistory(reset: true),
              )
            else if (days.isEmpty)
              ChallengeMessageView(icon: Icons.history_rounded, title: context.tr('Aún no hay retos anteriores'))
            else ...[
              ...staggered([for (final day in days) ChallengeHistoryDayCard(day: day, onOpen: _open)]),
              if (provider.historyHasMore)
                OutlinedButton(
                  onPressed: provider.historyLoading ? null : provider.loadHistory,
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  child: Text(context.tr('Cargar más')),
                ),
            ],
          ],
        ),
      )),
    );
  }
}

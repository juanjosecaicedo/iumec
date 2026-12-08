import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../screens/daily_challenge/daily_challenge_question_screen.dart';
import '../../screens/daily_challenge/daily_challenge_result_screen.dart';
import '../../screens/daily_challenge/daily_challenge_routes.dart';
import 'challenge_completed_banner.dart';
import 'challenge_current_card.dart';
import 'challenge_labels.dart';
import 'challenge_message_view.dart';
import 'challenge_progress_header.dart';
import 'challenge_question_tile.dart';
import 'challenge_stats_row.dart';
import 'game/challenge_game_sections.dart';
import 'motion/challenge_fade_in.dart';

class ChallengeHubBody extends StatelessWidget {
  const ChallengeHubBody({super.key});

  void _open(BuildContext context, DailyChallengeQuestion question) {
    final answer = question.answer;
    pushDailyChallenge(
      context,
      answer == null
          ? DailyChallengeQuestionScreen(question: question)
          : DailyChallengeResultScreen(question: question, answer: answer),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyChallengeProvider>();
    final today = provider.today;

    if (today == null) {
      return ListView(children: [
        if (provider.loading)
          const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
        else
          ChallengeMessageView(
            icon: Icons.cloud_off_outlined,
            title: context.tr('No pudimos cargar el reto'),
            message: provider.error,
            onRetry: provider.load,
          ),
      ]);
    }
    if (!today.enabled) {
      return ListView(children: [
        ChallengeMessageView(
          icon: Icons.event_busy_outlined,
          title: context.tr('El reto diario no está disponible en tu iglesia.'),
        ),
      ]);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: staggered([
        Text(ChallengeLabels.date(context, today.date), style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        // The game first (streak, missions, league, cell, badges), then the
        // points, and today's questions at the end.
        const ChallengeGameSections(),
        ChallengeStatsRow(stats: provider.stats, showRank: today.settings.rankingVisible),
        const SizedBox(height: 16),
        if (today.questions.isEmpty)
          ChallengeMessageView(
            icon: Icons.wb_sunny_outlined,
            title: context.tr('Hoy no hay preguntas'),
            message: context.tr('Vuelve mañana para un nuevo reto.'),
          )
        else ...[
          ChallengeProgressHeader(today: today),
          const SizedBox(height: 14),
          if (today.completed) ...[
            const ChallengeCompletedBanner(),
            const SizedBox(height: 12),
          ],
          for (final question in today.questions) ...[
            if (question.isCurrent)
              ChallengeCurrentCard(question: question, onAnswer: () => _open(context, question))
            else
              ChallengeQuestionTile(question: question, onTap: () => _open(context, question)),
            const SizedBox(height: 12),
          ],
        ],
      ]),
    );
  }
}

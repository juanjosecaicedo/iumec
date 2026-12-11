import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../../../providers/daily_challenge_competition_provider.dart';
import '../../../widgets/daily_challenge/competition/competition_answer_feedback.dart';
import '../../../widgets/daily_challenge/competition/competition_choice_view.dart';
import '../../../widgets/daily_challenge/competition/competition_passage_view.dart';
import '../../../widgets/daily_challenge/competition/competition_round_done.dart';
import '../../../widgets/daily_challenge/competition/competition_round_header.dart';
import '../daily_challenge_routes.dart';
import 'daily_challenge_competition_standings_screen.dart';
import '../../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';

/// Today's round for a representative: one question at a time, then its answer.
class DailyChallengeCompetitionRoundScreen extends StatefulWidget {
  const DailyChallengeCompetitionRoundScreen({super.key});

  @override
  State<DailyChallengeCompetitionRoundScreen> createState() => _RoundScreenState();
}

class _RoundScreenState extends State<DailyChallengeCompetitionRoundScreen> {
  DailyChallengeQuestion? _answered;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<DailyChallengeCompetitionProvider>().loadRound());
  }

  Future<void> _answer(DailyChallengeQuestion q, {int? option, List<String>? words}) async {
    final provider = context.read<DailyChallengeCompetitionProvider>();
    final result = await provider.answer(q, optionIndex: option, words: words);
    if (!mounted) return;
    if (result?.answer == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr(provider.actionError ?? ''))));
      return;
    }
    result!.answer!.isCorrect ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();
    setState(() => _answered = result);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyChallengeCompetitionProvider>();
    final round = provider.round.value;
    final detail = provider.detail.value;
    final s = round?.summary;
    final next = round?.next;
    final title = detail == null || s == null
        ? context.tr('Ronda de hoy')
        : '${detail.competition.name} · ${context.tr('Ronda {r} de {t}').replaceAll('{r}', '${s.number}').replaceAll('{t}', '${s.rounds}')}';

    Widget body;
    if (round == null) {
      body = provider.round.loading
          ? const Center(child: CircularProgressIndicator())
          : Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(context.tr(provider.round.error ?? ''), textAlign: TextAlign.center)));
    } else if (_answered != null) {
      body = CompetitionAnswerFeedback(question: _answered!, last: next == null, onNext: () => setState(() => _answered = null));
    } else if (next == null) {
      body = CompetitionRoundDone(
        summary: round.summary,
        onStandings: () => replaceDailyChallenge(context, const DailyChallengeCompetitionStandingsScreen()),
      );
    } else {
      final header = CompetitionRoundHeader(summary: round.summary, unitName: detail?.myUnit.name ?? '');
      body = next.type == 'passage' && next.passage != null
          ? CompetitionPassageView(key: ValueKey(next.id), question: next, header: header, busy: provider.busy, onAnswer: (w) => _answer(next, words: w))
          : CompetitionChoiceView(
              key: ValueKey(next.id),
              question: next,
              reference: round.references[next.id],
              header: header,
              busy: provider.busy,
              onAnswer: (o) => _answer(next, option: o),
            );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title, overflow: TextOverflow.ellipsis),
        bottom: s == null || next == null
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(20),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('${context.tr('Pregunta {n} de {t}').replaceAll('{n}', '${next.number}').replaceAll('{t}', '${s.total}')} · +${s.pointsToday} ${context.tr('hoy')}'),
                ),
              ),
      ),
      body: ChallengeReadable(child: body),
    );
  }
}

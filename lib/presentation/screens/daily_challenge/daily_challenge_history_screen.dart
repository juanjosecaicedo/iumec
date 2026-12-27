import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge.dart';
import '../../providers/daily_challenge_extras_provider.dart';
import '../../widgets/daily_challenge/history/history_panel.dart';
import '../../widgets/daily_challenge/history/history_scene.dart';
import '../../widgets/daily_challenge/history/history_summary.dart';
import '../../widgets/daily_challenge/history/history_sun.dart';
import '../../widgets/games/game_sound_button.dart';
import '../../widgets/games/stage/game_stage_bar.dart';
import '../../widgets/games/stage/game_stage_layout.dart';
import 'daily_challenge_play.dart';
import 'daily_challenge_result_screen.dart';
import 'daily_challenge_routes.dart';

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
    final pending = HistorySummary.pendingIn(days);
    final dawn = LuminaFaithDesignSystem.dawn(context);

    return Scaffold(
      body: GameStageLayout(
        color: dawn.sky,
        height: 246,
        fromTop: true,
        onRefresh: () => provider.loadHistory(reset: true),
        bar: GameStageBar(title: 'Retos anteriores', color: dawn.ink, actions: [GameSoundButton(color: dawn.ink)]),
        backdrop: const HistorySun(),
        scene: (wide) => days.isEmpty
            ? const SizedBox.shrink()
            : HistoryScene(pending: pending.length, wide: wide, onPractice: () => _open(pending.first)),
        panel: HistoryPanel(history: provider, onOpen: _open),
      ),
    );
  }
}

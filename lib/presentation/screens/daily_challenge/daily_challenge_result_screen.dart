import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/game_audio/game_sound.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../widgets/daily_challenge/review/review_bar.dart';
import '../../widgets/daily_challenge/review/review_outcome.dart';
import '../../widgets/daily_challenge/review/review_panel.dart';
import '../../widgets/daily_challenge/review/review_scene.dart';
import '../../widgets/daily_challenge/review/review_sun.dart';
import '../../widgets/games/game_feel.dart';
import '../../widgets/games/stage/game_stage_layout.dart';

/// A question already answered, looked at again from the hub or the earlier
/// days. It opens in silence; touching the verdict plays it with its sound.
class DailyChallengeResultScreen extends StatefulWidget {
  final DailyChallengeQuestion question;
  final DailyChallengeAnswer answer;

  const DailyChallengeResultScreen({super.key, required this.question, required this.answer});

  @override
  State<DailyChallengeResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<DailyChallengeResultScreen> {
  int _plays = 0;

  void _replay(ReviewOutcome outcome) {
    GameFeel.solo(outcome.good ? GameSound.correct : GameSound.wrong);
    outcome.good ? GameFeel.strong() : GameFeel.light();
    setState(() => _plays++);
  }

  @override
  void dispose() {
    GameFeel.hush();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyChallengeProvider>();
    final outcome = ReviewOutcome(widget.answer);

    return Scaffold(
      body: GameStageLayout(
        color: LuminaFaithDesignSystem.dawn(context).sky,
        height: 296,
        bar: ReviewBar(question: widget.question),
        backdrop: ReviewSun(drop: outcome.sunDrop, playId: _plays),
        scene: (wide) => ReviewScene(outcome: outcome, wide: wide, playId: _plays, onReplay: () => _replay(outcome)),
        panel: ReviewPanel(
          question: widget.question,
          answer: widget.answer,
          stats: provider.stats,
          ranking: provider.today?.settings.rankingVisible ?? false,
          playId: _plays,
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/daily_challenge_game_details_provider.dart';
import '../../widgets/daily_challenge/badges/badges_grid.dart';
import '../../widgets/daily_challenge/badges/badges_scene.dart';
import '../../widgets/games/game_sound_button.dart';
import '../../widgets/games/stage/game_stage_bar.dart';
import '../../widgets/games/stage/game_stage_layout.dart';
import '../../widgets/games/stage/game_stage_pending.dart';

/// Every badge with the member's level and progress, earned ones first.
class DailyChallengeBadgesScreen extends StatefulWidget {
  const DailyChallengeBadgesScreen({super.key});

  @override
  State<DailyChallengeBadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<DailyChallengeBadgesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailyChallengeGameDetailsProvider>().loadBadges();
    });
  }

  @override
  Widget build(BuildContext context) {
    final details = context.watch<DailyChallengeGameDetailsProvider>();
    final badges = details.badges.value;
    if (badges == null) return GameStagePending(title: 'Insignias', data: details.badges, onRetry: details.loadBadges);

    final won = badges.fold(0, (sum, b) => sum + b.level);
    final all = badges.fold(0, (sum, b) => sum + b.maxLevel);
    final sorted = [...badges.where((b) => b.earned), ...badges.where((b) => !b.earned)];
    return Scaffold(
      body: GameStageLayout(
        color: GamePalette.blue,
        height: 270,
        onRefresh: details.loadBadges,
        bar: GameStageBar(title: 'Insignias', actions: [
          Text(
            context.tr('{done} de {total}').replaceAll('{done}', '$won').replaceAll('{total}', '$all'),
            style: GamePalette.text(15, weight: FontWeight.w700, color: Colors.white),
          ),
          const GameSoundButton(color: Colors.white),
        ]),
        scene: (_) => BadgesScene(badges: badges),
        panel: BadgesGrid(badges: sorted),
      ),
    );
  }
}

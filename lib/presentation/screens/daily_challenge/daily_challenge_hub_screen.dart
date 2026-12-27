import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/daily_challenge_game_provider.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_sections.dart';
import '../../widgets/daily_challenge/challenge_hub_body.dart';
import '../../widgets/daily_challenge/challenge_labels.dart';
import '../../widgets/daily_challenge/game/challenge_hub_welcome.dart';
import '../../widgets/games/game_sound_button.dart';
import 'daily_challenge_history_screen.dart';
import 'daily_challenge_ranking_screen.dart';
import 'daily_challenge_routes.dart';

/// Today's questions, progress, streak and points.
class DailyChallengeHubScreen extends StatefulWidget {
  const DailyChallengeHubScreen({super.key});

  @override
  State<DailyChallengeHubScreen> createState() => _DailyChallengeHubScreenState();
}

class _DailyChallengeHubScreenState extends State<DailyChallengeHubScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailyChallengeProvider>().load();
      context.read<DailyChallengeGameProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyChallengeProvider>();
    final today = provider.today;
    final settings = today?.settings;
    final enabled = today?.enabled ?? false;
    final c = GamePalette.of(context);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(context.tr('Reto diario'), style: GamePalette.title(24, color: c.ink)),
          if (today != null) Text(ChallengeLabels.today(context, today.date), style: GamePalette.text(13, color: c.muted)),
        ]),
        actions: [
          if (enabled && (settings?.practiceEnabled ?? false))
            IconButton(
              tooltip: context.tr('Retos anteriores'),
              icon: const Icon(Icons.history_rounded),
              onPressed: () => pushDailyChallenge(
                context,
                const DailyChallengeHistoryScreen(),
              ),
            ),
          if (enabled && (settings?.rankingVisible ?? false))
            IconButton(
              tooltip: context.tr('Ranking'),
              icon: const Icon(Icons.emoji_events_outlined),
              onPressed: () {
                if (!ChallengeSectionScope.open(context, ChallengeSection.ranking)) {
                  pushDailyChallenge(context, const DailyChallengeRankingScreen());
                }
              },
            ),
          if (enabled) const GameSoundButton(),
        ],
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () => Future.wait([provider.load(), context.read<DailyChallengeGameProvider>().load()]),
            child: const ChallengeHubBody(),
          ),
          if (enabled) const ChallengeHubWelcome(),
        ],
      ),
    );
  }
}

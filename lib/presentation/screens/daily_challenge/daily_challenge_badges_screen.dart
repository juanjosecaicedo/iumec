import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_challenge_game_details_provider.dart';
import '../../widgets/daily_challenge/game/challenge_async_body.dart';
import '../../widgets/daily_challenge/game/challenge_badge_tile.dart';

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
    final badges = details.badges.value ?? const [];
    final earned = badges.where((b) => b.earned).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Insignias')),
        actions: [
          if (badges.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(child: Text('$earned / ${badges.length}')),
            ),
        ],
      ),
      body: ChallengeAsyncBody(
        data: details.badges,
        onRefresh: details.loadBadges,
        builder: (list) {
          final sorted = [...list]..sort((a, b) => b.level.compareTo(a.level));
          return [
            for (final badge in sorted) ...[
              ChallengeBadgeTile(badge: badge),
              const SizedBox(height: 12),
            ],
          ];
        },
      ),
    );
  }
}

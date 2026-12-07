import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_challenge_game_details_provider.dart';
import '../../widgets/daily_challenge/game/challenge_async_body.dart';
import '../../widgets/daily_challenge/game/challenge_freezes_card.dart';
import '../../widgets/daily_challenge/game/challenge_glyph.dart';
import '../../widgets/daily_challenge/game/challenge_milestone_list.dart';
import '../../widgets/daily_challenge/game/challenge_month_calendar.dart';

/// The member's streak: days in a row, the month calendar, freezes and milestones.
class DailyChallengeStreakScreen extends StatefulWidget {
  const DailyChallengeStreakScreen({super.key});

  @override
  State<DailyChallengeStreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends State<DailyChallengeStreakScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailyChallengeGameDetailsProvider>().loadStreak(month: DateTime.now());
    });
  }

  @override
  Widget build(BuildContext context) {
    final details = context.watch<DailyChallengeGameDetailsProvider>();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Tu racha'))),
      body: ChallengeAsyncBody(
        data: details.streak,
        onRefresh: details.loadStreak,
        builder: (streak) => [
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: streak.current > 0 ? cs.primaryContainer : cs.surfaceContainer,
              child: ChallengeGlyph(
                ChallengeGlyphKind.flame,
                size: 44,
                color: streak.current > 0 ? cs.primary : cs.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr('{n} días').replaceAll('{n}', '${streak.current}'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 40, height: 1.15, fontWeight: FontWeight.w800),
          ),
          Text(
            context.tr('Tu mejor racha: {n} días').replaceAll('{n}', '${streak.best}'),
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          ChallengeMonthCalendar(
            month: details.month,
            days: streak.days,
            onMonthChanged: (month) => details.loadStreak(month: month),
          ),
          if (streak.freezesEnabled) ...[
            const SizedBox(height: 12),
            ChallengeFreezesCard(streak: streak),
          ],
          const SizedBox(height: 16),
          ChallengeMilestoneList(milestones: streak.milestones, current: streak.current),
        ],
      ),
    );
  }
}

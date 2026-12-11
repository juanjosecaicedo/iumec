import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_challenge_game_details_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/daily_challenge/game/challenge_async_body.dart';
import '../../widgets/daily_challenge/game/challenge_freezes_card.dart';
import '../../widgets/daily_challenge/game/challenge_milestone_list.dart';
import '../../widgets/daily_challenge/game/challenge_month_calendar.dart';
import '../../widgets/daily_challenge/game/challenge_streak_hero.dart';

/// The member's streak: days in a row, the month calendar, freezes and
/// milestones; in two columns on tablets and computers.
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

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Tu racha'))),
      body: ChallengeAsyncBody(
        data: details.streak,
        onRefresh: details.loadStreak,
        maxWidth: ChallengeBreakpoints.split,
        builder: (streak) {
          final hero = ChallengeStreakHero(streak: streak);
          final calendar = ChallengeMonthCalendar(
            month: details.month,
            days: streak.days,
            onMonthChanged: (month) => details.loadStreak(month: month),
          );
          final freezes = streak.freezesEnabled ? ChallengeFreezesCard(streak: streak) : null;
          final milestones = ChallengeMilestoneList(milestones: streak.milestones, current: streak.current);

          return [
            LayoutBuilder(builder: (context, constraints) {
              // Tablets and computers: the streak and its month on the left,
              // freezes and milestones beside them.
              if (ChallengeBreakpoints.isWide(constraints.maxWidth)) {
                return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: Column(children: [hero, const SizedBox(height: 16), calendar])),
                  const SizedBox(width: 24),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    if (freezes != null) ...[freezes, const SizedBox(height: 16)],
                    milestones,
                  ])),
                ]);
              }
              return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                hero,
                const SizedBox(height: 16),
                calendar,
                if (freezes != null) ...[const SizedBox(height: 12), freezes],
                const SizedBox(height: 16),
                milestones,
              ]);
            }),
          ];
        },
      ),
    );
  }
}

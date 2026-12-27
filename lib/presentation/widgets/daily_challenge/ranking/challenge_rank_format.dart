import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_ranking.dart';
import '../../../providers/daily_challenge_rank_motion.dart';
import '../../ranking/rank_models.dart';

/// A place of the daily challenge for the shared ranking. Under the name goes
/// the church in the network ranking, the streak in the church's own.
RankEntry challengeRankEntry(BuildContext context, DailyChallengeRankingEntry e) => RankEntry(
      rank: e.rank,
      name: e.displayName,
      initials: e.initials,
      url: e.avatarUrl,
      detail: e.churchName ?? context.tr('Racha {n} días').replaceAll('{n}', '${e.currentStreak}'),
      value: e.points,
      isMe: e.isMe,
    );

RankMove? challengeRankMove(ChallengeRankMotion? m) =>
    m == null ? null : RankMove(from: m.fromRank, to: m.toRank, gained: m.pointsGained, other: m.otherName, behind: m.pointsBehind);

/// When the period on screen starts over, or null for all time.
String? challengeRankResets(BuildContext context, String period) => switch (period) {
      'week' => context.tr('Se reinicia el lunes'),
      'month' => context.tr('Se reinicia el día 1'),
      _ => null,
    };

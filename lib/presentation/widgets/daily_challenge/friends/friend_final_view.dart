import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import '../../../screens/daily_challenge/daily_challenge_routes.dart';
import '../../../screens/daily_challenge/friends/friends_challenge_screen.dart';
import 'friend_final_header.dart';
import 'friend_labels.dart';
import 'friend_pane_scope.dart';
import 'friend_rank_row.dart';

/// The end: the winner, the final table, a rematch and sharing.
class FriendFinalView extends StatelessWidget {
  final FriendChallengeDetail detail;

  const FriendFinalView({super.key, required this.detail});

  Future<void> _rematch(BuildContext context) async {
    final provider = context.read<FriendChallengeProvider>();
    final next = await provider.rematch();
    if (!context.mounted) return;
    if (next == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr(provider.actionError ?? ''))));
      return;
    }
    if (!FriendPaneScope.open(context, next.summary.id)) replaceDailyChallenge(context, FriendsChallengeScreen(challengeId: next.summary.id));
  }

  void _share(BuildContext context) {
    final d = detail;
    final text = d.winnerName == null
        ? FriendLabels.t(context, 'Terminó el reto «{name}» en IUMEC.', {'name': d.summary.name})
        : FriendLabels.t(context, '¡{winner} ganó el reto «{name}» en IUMEC!', {'winner': d.winnerName!, 'name': d.summary.name});
    SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    final d = detail;
    final busy = context.watch<FriendChallengeProvider>().busy;

    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
      FriendFinalHeader(detail: d),
      const SizedBox(height: 18),
      Text(context.tr('Tabla final'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      if (d.summary.isTeams)
        for (final t in d.teams)
          FriendRankRow(
            rank: t.rank,
            dimmed: t.disqualified,
            name: t.isMine ? FriendLabels.t(context, '{team} (tu equipo)', {'team': t.name}) : t.name,
            subtitle: t.disqualified
                ? context.tr('No compite: le faltó gente')
                : FriendLabels.t(context, '{n} personas · {f} días completos', {'n': t.members.length, 'f': t.fullDays}),
            value: FriendLabels.points(t.score),
            valueNote: FriendLabels.t(context, '{avg} + {b} bono', {'avg': FriendLabels.points(t.average), 'b': t.bonus}),
          )
      else
        for (final p in d.players)
          FriendRankRow(
            rank: p.rank ?? 0,
            name: p.isMe ? '${p.name} (${context.tr('tú')})' : p.name,
            subtitle: p.church ?? '',
            value: '${p.points}',
          ),
      if (d.myTeam?.members.where((m) => m.isMe).firstOrNull case final me?)
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 6),
          child: Text(FriendLabels.t(context, 'Tu aporte: {n} puntos.', {'n': me.points}),
              style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ),
      const SizedBox(height: 10),
      if (d.can.rematch)
        FilledButton(
          onPressed: busy ? null : () => _rematch(context),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: Text(context.tr('Revancha con los mismos equipos')),
        ),
      const SizedBox(height: 8),
      OutlinedButton(
        onPressed: () => _share(context),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        child: Text(context.tr('Compartir resultado')),
      ),
    ]);
  }
}

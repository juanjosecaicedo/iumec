import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import '../game/challenge_game_card.dart';
import 'friend_labels.dart';
import 'friend_member_today_row.dart';

/// The member's team today: who answered, the bonus at stake and nudges.
class FriendTeamToday extends StatelessWidget {
  final FriendTeam team;
  final int bonus;
  final bool canNudge;

  const FriendTeamToday({super.key, required this.team, required this.bonus, required this.canNudge});

  Future<void> _nudge(BuildContext context, FriendPlayer member) async {
    final provider = context.read<FriendChallengeProvider>();
    final ok = await provider.nudge(member.memberId);
    if (!context.mounted) return;
    final text = ok ? FriendLabels.t(context, 'Le diste un empujón a {name}.', {'name': member.name}) : context.tr(provider.actionError ?? '');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final busy = context.watch<FriendChallengeProvider>().busy;
    final done = team.members.where((m) => m.answeredToday).length;

    return ChallengeGameCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text(context.tr('Tu equipo hoy'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
          Text(FriendLabels.t(context, '{a} de {n} respondieron', {'a': done, 'n': team.members.length}),
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.primary)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          for (final (i, m) in team.members.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Container(
                height: 6,
                decoration: BoxDecoration(color: m.answeredToday ? cs.primary : cs.outlineVariant, borderRadius: BorderRadius.circular(999)),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 10),
        Text(
          FriendLabels.t(context, 'Si los {n} responden hoy, {team} suma +{b} de bono.', {'n': team.members.length, 'team': team.name, 'b': bonus}),
          style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 6),
        for (final m in team.members)
          FriendMemberTodayRow(member: m, canNudge: canNudge && !busy, onNudge: () => _nudge(context, m)),
        const SizedBox(height: 6),
        Text(context.tr('Un empujón por compañero al día. Le llega un push.'), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
      ]),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import 'friend_invite_search.dart';
import 'friend_labels.dart';
import 'friend_selected_box.dart';

/// Tabs (my team / rival captains), who is in, and the member search.
class FriendInviteBody extends StatefulWidget {
  final FriendChallengeDraft? draft;
  final FriendChallengeDetail? detail;
  final Map<int, String> team;
  final Map<int, String> rivals;
  final VoidCallback onChanged;

  const FriendInviteBody({super.key, this.draft, this.detail, required this.team, required this.rivals, required this.onChanged});

  @override
  State<FriendInviteBody> createState() => _FriendInviteBodyState();
}

class _FriendInviteBodyState extends State<FriendInviteBody> {
  bool _rivalsTab = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = widget.detail;
    final isTeams = widget.draft?.isTeams ?? d?.summary.isTeams ?? true;
    final canTeam = widget.draft != null || (d?.can.inviteTeam ?? false) || (d?.can.invitePlayers ?? false);
    final canRivals = isTeams && (widget.draft != null || (d?.can.inviteCaptains ?? false));
    final rivals = (_rivalsTab && canRivals) || !canTeam;
    final picked = rivals ? widget.rivals : widget.team;
    final mine = d?.myTeam;
    final others = isTeams ? (mine?.members ?? const <FriendPlayer>[]) : (d?.players ?? const <FriendPlayer>[]);
    final inTeam = [context.tr('Tú'), ...others.where((m) => !m.isMe).map((m) => m.name)];
    final limit = isTeams ? (widget.draft?.teamSize ?? d?.teamSize ?? 6) : (widget.draft?.maxParticipants ?? d?.maxParticipants ?? 20);
    final help = rivals
        ? context.tr('Cada capitán que acepte arma su propio equipo. Necesitas al menos 1 equipo rival.')
        : FriendLabels.t(context, isTeams ? 'Busca a quien quieras sumar a tu equipo. Hasta {n} por equipo.' : 'Invita a quienes van a competir. Hasta {n} personas.', {'n': limit});

    return ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
      if (canTeam && canRivals) ...[
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, label: Text(context.tr(isTeams ? 'A mi equipo' : 'Participantes'))),
            ButtonSegment(value: true, label: Text(context.tr('Capitanes rivales'))),
          ],
          selected: {_rivalsTab},
          showSelectedIcon: false,
          onSelectionChanged: (v) => setState(() => _rivalsTab = v.first),
        ),
        const SizedBox(height: 12),
      ],
      Text(help, style: TextStyle(fontSize: 13, height: 1.45, color: cs.onSurfaceVariant)),
      const SizedBox(height: 12),
      FriendSelectedBox(
        title: rivals ? context.tr('Equipos rivales') : (isTeams ? (mine?.name ?? widget.draft?.teamName ?? '') : context.tr('Participantes')),
        count: rivals ? FriendLabels.t(context, '{n} capitanes', {'n': picked.length}) : '${inTeam.length + picked.length} / $limit',
        members: rivals ? [...?d?.teams.where((t) => !t.isMine).map((t) => t.name)] : inTeam,
        pending: picked.values.map((n) => FriendLabels.t(context, '{name} · invitado', {'name': n})).toList(),
        emptyText: context.tr('Aún no retas a nadie'),
      ),
      const SizedBox(height: 14),
      FriendInviteSearch(
        network: widget.draft?.network ?? d?.summary.network ?? false,
        selected: picked.keys.toSet(),
        exclude: (rivals ? widget.team.keys : widget.rivals.keys).toSet(),
        inviteLabel: rivals ? context.tr('Retar') : context.tr('Invitar'),
        onToggle: (c) {
          if (picked.containsKey(c.memberId)) {
            picked.remove(c.memberId);
          } else {
            picked[c.memberId] = c.name;
          }
          widget.onChanged();
        },
      ),
      const SizedBox(height: 10),
      Text(
        context.tr('Solo aparece el nombre, la inicial del apellido y la iglesia. Quien se ocultó del ranking no sale en la búsqueda.'),
        style: TextStyle(fontSize: 12, height: 1.45, color: cs.onSurfaceVariant),
      ),
    ]);
  }
}

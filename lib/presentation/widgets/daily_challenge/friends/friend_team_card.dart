import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/stage/game_note.dart';
import 'friend_labels.dart';
import 'friend_seats.dart';

/// A team while teams are forming: its places, who leads it and whether it
/// is still short of people. The member's is in the color of the challenge.
class FriendTeamCard extends StatelessWidget {
  final FriendTeam team;
  final int size;
  final Color tone;

  const FriendTeamCard({super.key, required this.team, required this.size, required this.tone});

  static List<FriendSeat> seatsOf(FriendTeam t) => [
        for (final m in t.members) (id: m.memberId, name: m.name, isMe: m.isMe, waiting: false),
        for (final p in t.invited) (id: p.memberId, name: p.name, isMe: false, waiting: true),
      ];

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final t = team;
    final ink = t.isMine ? Colors.white : c.ink;
    final leads = t.members.any((m) => m.isMe && m.memberId == t.captainMemberId);
    final captain = FriendLabels.t(context, t.isMine ? 'Capitán: {name} · tu equipo' : 'Capitán: {name}', {'name': leads ? context.tr('Tú') : t.captainName});
    final waiting = t.invited.map((p) => p.name).join(', ');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: t.isMine ? tone : c.soft, borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.name, style: GamePalette.title(18, color: ink)),
              if (t.captainName.isNotEmpty) Text(captain, style: GamePalette.text(13, color: ink)),
            ]),
          ),
          const SizedBox(width: 10),
          Text(
            FriendLabels.t(context, '{done} de {total}', {'done': t.members.length, 'total': size}),
            style: GamePalette.text(15, weight: FontWeight.w700, color: ink),
          ),
        ]),
        const SizedBox(height: 10),
        FriendSeats(seats: seatsOf(t), size: size, ink: ink),
        if (waiting.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(FriendLabels.t(context, 'Por responder: {names}', {'names': waiting}), style: GamePalette.text(13, color: ink)),
        ],
        if (t.short) ...[
          const SizedBox(height: 10),
          GameNote(context.tr('Le falta gente: un equipo necesita al menos 2 personas para competir.')),
        ],
      ]),
    );
  }
}

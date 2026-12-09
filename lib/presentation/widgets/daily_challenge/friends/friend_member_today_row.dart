import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import 'friend_labels.dart';

/// A teammate today: answered or not, their points, and the nudge button.
class FriendMemberTodayRow extends StatelessWidget {
  final FriendPlayer member;
  final bool canNudge;
  final VoidCallback onNudge;

  const FriendMemberTodayRow({super.key, required this.member, required this.canNudge, required this.onNudge});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final m = member;
    final showNudge = !m.answeredToday && !m.isMe;

    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: cs.outlineVariant))),
      child: Row(children: [
        CircleAvatar(
          radius: 19,
          backgroundColor: m.answeredToday ? cs.primaryContainer : cs.surfaceContainer,
          foregroundColor: m.answeredToday ? cs.primary : cs.onSurfaceVariant,
          child: Text(FriendLabels.initials(m.name), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.isMe ? '${context.tr('Tú')} · ${m.name}' : m.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            Text(
              m.answeredToday ? context.tr('Ya respondió hoy') : context.tr('Aún no responde hoy'),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: m.answeredToday ? cs.primary : cs.onSurfaceVariant),
            ),
          ]),
        ),
        if (showNudge) ...[
          m.nudged
              ? Text(context.tr('Enviado'), style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant))
              : OutlinedButton(onPressed: canNudge ? onNudge : null, child: Text(context.tr('Empujón'))),
          const SizedBox(width: 10),
        ],
        Text('${m.points}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}

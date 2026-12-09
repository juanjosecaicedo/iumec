import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import 'friend_labels.dart';

/// A team while teams are forming: captain, who is in, who is invited and
/// whether it is still short of people.
class FriendTeamCard extends StatelessWidget {
  final FriendTeam team;
  final int index;
  final int size;

  const FriendTeamCard({super.key, required this.team, required this.index, required this.size});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tone = LuminaFaithDesignSystem.rankTone(context, (index % 4) + 1)!;
    final t = team;
    final captain = FriendLabels.t(context, t.isMine ? 'Capitán: {name} · tu equipo' : 'Capitán: {name}', {'name': t.captainName});

    Widget chip(String label, {bool me = false, bool pending = false}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: me ? cs.primary : cs.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: me ? cs.primary : (pending ? cs.outline : cs.outlineVariant)),
          ),
          child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: me ? cs.onPrimary : (pending ? cs.onSurfaceVariant : cs.onSurface))),
        );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone.soft,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: tone.line, width: 1.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 14, height: 14, decoration: BoxDecoration(shape: BoxShape.circle, color: tone.ink)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              Text(captain, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ]),
          ),
          Text('${t.members.length} / $size', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final m in t.members) chip(m.isMe ? '${context.tr('Tú')} · ${m.name}' : m.name, me: m.isMe),
          for (final p in t.invited) chip(FriendLabels.t(context, '{name} · invitado', {'name': p.name}), pending: true),
        ]),
        if (t.short) ...[
          const SizedBox(height: 10),
          Text(
            context.tr('Le falta gente: un equipo necesita al menos 2 personas para competir.'),
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.error),
          ),
        ],
      ]),
    );
  }
}

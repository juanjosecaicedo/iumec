import 'package:material_ui/material_ui.dart';
import 'competition_avatar.dart';

/// A row with a place, an optional avatar, a name with a subtitle and a value.
/// [mine] tints it as the member's own row.
class CompetitionRankTile extends StatelessWidget {
  final String rank;
  final String name;
  final String? subtitle;
  final String value;
  final bool mine;
  final bool avatar;

  const CompetitionRankTile({
    super.key,
    required this.rank,
    required this.name,
    this.subtitle,
    required this.value,
    this.mine = false,
    this.avatar = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: mine ? cs.primaryContainer : null,
        borderRadius: BorderRadius.circular(12),
        border: mine ? null : Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(children: [
        SizedBox(width: 30, child: Text(rank, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: mine ? cs.primary : cs.onSurfaceVariant))),
        if (avatar) ...[CompetitionAvatar(name: name, size: 34, highlighted: mine), const SizedBox(width: 10)],
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
            if (subtitle != null) Text(subtitle!, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
          ]),
        ),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: mine ? cs.primary : cs.onSurface)),
      ]),
    );
  }
}

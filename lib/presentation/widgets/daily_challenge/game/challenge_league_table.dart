import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_league.dart';

/// The league group's table with the promotion and demotion lines.
class ChallengeLeagueTable extends StatelessWidget {
  final ChallengeLeague league;

  const ChallengeLeagueTable({super.key, required this.league});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final rows = league.rows;
    final children = <Widget>[];

    for (final (i, row) in rows.indexed) {
      final previousZone = i == 0 ? null : rows[i - 1].zone;
      if (row.zone == 'demote' && previousZone != 'demote') {
        children.add(_line(context, context.tr('Bajan los últimos {n}').replaceAll('{n}', '${league.demote}'), cs.onSurfaceVariant));
      }
      children.add(_row(context, row));
      final nextZone = i + 1 < rows.length ? rows[i + 1].zone : null;
      if (row.zone == 'promote' && nextZone != 'promote' && i + 1 < rows.length) {
        children.add(_line(context, context.tr('Suben los primeros {n}').replaceAll('{n}', '${league.promote}'), cs.primary));
      }
    }

    return Column(children: children);
  }

  Widget _line(BuildContext context, String label, Color color) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Expanded(child: Divider(color: color)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
          ),
          Expanded(child: Divider(color: color)),
        ]),
      );

  Widget _row(BuildContext context, ChallengeLeagueRow row) {
    final cs = Theme.of(context).colorScheme;
    final name = row.isMe ? context.tr('Tú') : row.displayName;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: row.isMe ? cs.primaryContainer : null,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          SizedBox(width: 28, child: Text('${row.rank}', style: const TextStyle(fontWeight: FontWeight.w700))),
          CircleAvatar(
            radius: 18,
            backgroundColor: cs.surfaceContainer,
            child: Text(name.isEmpty ? '?' : name.characters.first.toUpperCase(), style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, color: row.isMe ? cs.primary : cs.onSurface)),
                if (row.churchName != null)
                  Text(row.churchName!, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
          Text('${row.points} pts', style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

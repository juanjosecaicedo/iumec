import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge_ranking.dart';

/// One member in the ranking. The member's own row is highlighted.
class ChallengeRankingRow extends StatelessWidget {
  final DailyChallengeRankingEntry entry;

  const ChallengeRankingRow({super.key, required this.entry});

  String get _initials {
    final parts = entry.displayName.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final name = entry.isMe ? '${entry.displayName} (${context.tr('tú')})' : entry.displayName;

    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: entry.isMe ? cs.primaryContainer : null,
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '${entry.rank}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: entry.rank <= 3 ? cs.onSurface : cs.onSurfaceVariant,
              ),
            ),
          ),
          CircleAvatar(
            radius: 18,
            backgroundColor: cs.surfaceContainer,
            foregroundColor: cs.onSurfaceVariant,
            child: Text(_initials, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                Text(
                  '${context.tr('Racha')} ${entry.currentStreak} ${context.tr('días')}',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Text(
            '${entry.points}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: entry.isMe ? cs.primary : cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

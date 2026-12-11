import 'package:material_ui/material_ui.dart';
import 'challenge_game_card.dart';

/// A small tile of the hub: a label, a big value and a hint, with an optional tag.
class ChallengeGameTile extends StatelessWidget {
  final String label;
  final String value;
  final String? valueSuffix;
  final String? tag;
  final bool tagActive;
  final String? hint;
  final VoidCallback onTap;

  /// A picture in the top corner (the league's emblem).
  final Widget? trailing;

  const ChallengeGameTile({
    super.key,
    required this.label,
    required this.value,
    this.valueSuffix,
    this.tag,
    this.tagActive = false,
    this.hint,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ChallengeGameCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
            ),
            ?trailing,
          ]),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(children: [
              TextSpan(text: value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              if (valueSuffix != null)
                TextSpan(text: ' $valueSuffix', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
            ]),
          ),
          if (tag != null) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: tagActive ? cs.primaryContainer : cs.surfaceContainer,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(tag!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tagActive ? cs.primary : cs.onSurface)),
            ),
          ],
          if (hint != null) ...[
            const SizedBox(height: 6),
            Text(hint!, maxLines: 2, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }
}

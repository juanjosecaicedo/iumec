import 'package:material_ui/material_ui.dart';
import '../league/challenge_league_emblem.dart';

/// A division in last week's result: its emblem with the name under it (the
/// new one larger), or, without the division's position, its name in a
/// rounded tile, outlined for the new one and lit when the member moved up.
class ChallengeLeagueBadge extends StatelessWidget {
  final String name;
  final int? level;
  final bool target;
  final bool up;

  const ChallengeLeagueBadge({super.key, required this.name, this.level, this.target = false, this.up = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lit = target && up;

    if (level != null) {
      return Column(mainAxisSize: MainAxisSize.min, children: [
        ChallengeLeagueEmblem(level: level!, size: target ? 120 : 64, name: name),
        const SizedBox(height: 8),
        Text(name, style: TextStyle(fontSize: target ? 17 : 14, fontWeight: FontWeight.w800, color: lit ? cs.primary : cs.onSurface)),
      ]);
    }

    return Container(
      constraints: const BoxConstraints(minWidth: 96),
      height: 96,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: lit ? cs.primaryContainer : cs.surfaceContainer,
        border: target ? Border.all(color: up ? cs.primary : cs.outline, width: 2) : null,
      ),
      child: Text(name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: lit ? cs.primary : cs.onSurface)),
    );
  }
}

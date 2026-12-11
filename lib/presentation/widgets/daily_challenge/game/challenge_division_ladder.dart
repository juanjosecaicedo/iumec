import 'package:material_ui/material_ui.dart';
import '../league/challenge_league_emblem.dart';

/// The six divisions, lowest first, each with its emblem; the member's one
/// framed, the ones still ahead in grey.
class ChallengeDivisionLadder extends StatelessWidget {
  final List<String> divisions;
  final int current;

  const ChallengeDivisionLadder({super.key, required this.divisions, required this.current});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      children: [
        for (final (i, name) in divisions.indexed)
          Expanded(
            child: Semantics(
              selected: i + 1 == current,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: i + 1 == current ? cs.primaryContainer : null,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: i + 1 == current ? cs.primary : Colors.transparent, width: 2),
                ),
                child: Column(
                  children: [
                    ChallengeLeagueEmblem(level: i + 1, state: ChallengeLeagueEmblem.stateFor(i + 1, current), name: name),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: i + 1 == current ? FontWeight.w800 : FontWeight.w600,
                        color: i + 1 == current ? cs.primary : (i + 1 < current ? cs.onSurface : cs.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

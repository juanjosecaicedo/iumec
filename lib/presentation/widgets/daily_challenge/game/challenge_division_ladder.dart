import 'package:material_ui/material_ui.dart';

/// The six divisions, lowest first, with the member's one highlighted.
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
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: i + 1 == current
                          ? cs.primaryContainer
                          : i + 1 < current
                              ? cs.surfaceContainer
                              : null,
                      border: Border.all(
                        color: i + 1 == current ? cs.primary : cs.outlineVariant,
                        width: i + 1 == current ? 2 : 1,
                      ),
                    ),
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: i + 1 == current ? cs.primary : (i + 1 < current ? cs.onSurface : cs.onSurfaceVariant),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: i + 1 == current ? cs.primary : cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

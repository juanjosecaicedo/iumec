import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'rank_skin.dart';

/// The member's streak or stars, at the top of a ranking.
class RankPill extends StatelessWidget {
  final RankSkin skin;
  final Widget icon;
  final String value;
  final String label;

  const RankPill({super.key, required this.skin, required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
        excludeSemantics: true,
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: skin.chrome(context), borderRadius: BorderRadius.circular(99)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            icon,
            const SizedBox(width: 6),
            Text(value, style: GamePalette.text(14, weight: FontWeight.w800, color: skin.ink(context))),
          ]),
        ),
      );
}

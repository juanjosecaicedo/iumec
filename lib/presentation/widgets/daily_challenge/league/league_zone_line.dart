import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

/// Where the places that go up end, or those that go down begin.
class LeagueZoneLine extends StatelessWidget {
  final String label;
  final bool up;

  const LeagueZoneLine({super.key, required this.label, required this.up});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final color = up ? c.accent : c.muted;
    Widget line() => Expanded(child: Container(height: 2, color: up ? c.right : c.line));
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 4, 2, 9),
      child: Row(children: [
        line(),
        const SizedBox(width: 10),
        RotatedBox(quarterTurns: up ? 2 : 0, child: Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: color)),
        const SizedBox(width: 4),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 230), child: Text(label, textAlign: TextAlign.center, style: GamePalette.text(13, weight: FontWeight.w700, color: color))),
        const SizedBox(width: 10),
        line(),
      ]),
    );
  }
}

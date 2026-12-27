import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

/// A line to notice inside a panel: pale gold, or [good] in green.
class GameNote extends StatelessWidget {
  final String text;
  final String? detail;
  final bool good;

  const GameNote(this.text, {super.key, this.detail, this.good = false});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final ink = good ? c.ink : c.onTag;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(color: good ? c.rightSoft : c.tag, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(text, style: GamePalette.text(14, weight: detail == null && !good ? FontWeight.w600 : FontWeight.w700, height: 20 / 14, color: ink)),
        if (detail != null) Text(detail!, style: GamePalette.text(14, weight: FontWeight.w600, height: 20 / 14, color: ink)),
      ]),
    );
  }
}

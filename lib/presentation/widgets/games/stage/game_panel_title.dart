import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

/// The title of a part of a games' panel, with a note at its right.
class GamePanelTitle extends StatelessWidget {
  final String title;
  final String? note;
  final bool strongNote;

  /// A size smaller, over a list that starts right below it.
  final bool small;

  const GamePanelTitle(this.title, {super.key, this.note, this.strongNote = false, this.small = false});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    return Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
      Expanded(
        child: Semantics(header: true, child: Text(title, style: GamePalette.text(small ? 16 : 17, weight: small ? FontWeight.w700 : FontWeight.w800, color: c.ink))),
      ),
      if (note != null) Text(note!, style: GamePalette.text(small ? 12 : 13, weight: strongNote ? FontWeight.w700 : FontWeight.w400, color: c.muted)),
    ]);
  }
}

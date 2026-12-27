import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

/// A place in a table of the games: who, a line below and what they have.
/// With [mine] it is filled with that color and its texts are white.
class GameListRow extends StatelessWidget {
  final String place;
  final String title;
  final String? detail;
  final String value;
  final String? note;
  final Color? mine;

  /// Behind the others; soft by default.
  final Color? fill;
  final Widget? leading;

  /// Between the name and the figure.
  final Widget? action;
  final bool dimmed;

  const GameListRow({super.key, required this.place, required this.title, this.detail, required this.value, this.note, this.mine, this.fill, this.leading, this.action, this.dimmed = false});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final ink = mine != null ? Colors.white : (dimmed ? c.muted : c.ink);
    final soft = mine != null ? Colors.white : c.muted;
    // With a button inside, it stays its own thing for screen readers.
    return Semantics(
      container: true,
      explicitChildNodes: action != null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 5),
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
        decoration: BoxDecoration(color: mine ?? fill ?? c.soft, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          SizedBox(
            width: 30,
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(place, style: GamePalette.text(15, weight: FontWeight.w700, color: ink))),
          ),
          const SizedBox(width: 10),
          if (leading != null) ...[leading!, const SizedBox(width: 10)],
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: GamePalette.text(15, weight: FontWeight.w700, color: ink)),
              if (detail?.isNotEmpty ?? false) Text(detail!, maxLines: 2, overflow: TextOverflow.ellipsis, style: GamePalette.text(13, color: soft)),
            ]),
          ),
          const SizedBox(width: 8),
          if (action != null) ...[action!, const SizedBox(width: 10)],
          Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(value, style: GamePalette.text(16, weight: FontWeight.w700, color: ink).copyWith(fontFeatures: GamePalette.tabular)),
            if (note?.isNotEmpty ?? false) Text(note!, style: GamePalette.text(12, color: soft)),
          ]),
        ]),
      ),
    );
  }
}

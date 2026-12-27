import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

/// A number with its name below, on a color.
typedef GameFigure = ({Color color, String value, String label});

/// Two or three figures side by side.
class GameFigures extends StatelessWidget {
  final List<GameFigure> figures;

  const GameFigures(this.figures, {super.key});

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (i, f) in figures.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: MergeSemantics(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 11),
                  decoration: BoxDecoration(color: f.color, borderRadius: BorderRadius.circular(18)),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    FittedBox(fit: BoxFit.scaleDown, child: Text(f.value, style: GamePalette.title(24, color: Colors.white))),
                    Text(f.label, textAlign: TextAlign.center, style: GamePalette.text(13, weight: FontWeight.w600, color: Colors.white)),
                  ]),
                ),
              ),
            ),
          ],
        ]),
      );
}

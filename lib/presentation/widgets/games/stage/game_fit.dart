import 'package:material_ui/material_ui.dart';

/// Keeps what stands on a stage inside it: laid out at the stage's width (or
/// [width]), and made smaller when large text would not fit.
class GameFit extends StatelessWidget {
  final Widget child;
  final double? width;
  final Alignment alignment;

  const GameFit({super.key, required this.child, this.width, this.alignment = Alignment.center});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) => Align(
          alignment: alignment,
          child: FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: SizedBox(width: width ?? box.maxWidth, child: child)),
        ),
      );
}

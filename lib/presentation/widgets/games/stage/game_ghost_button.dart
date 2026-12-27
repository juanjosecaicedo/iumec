import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

/// The second button of a games' panel, only with a border.
class GameGhostButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const GameGhostButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: c.ink,
        side: BorderSide(color: c.line, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: GamePalette.text(16, weight: FontWeight.w700),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

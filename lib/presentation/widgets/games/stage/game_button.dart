import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

/// The main button of a games' screen, in the color of its scene.
class GameButton extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback? onPressed;
  final double height;
  final double radius;
  final double fontSize;
  final FontWeight weight;
  final IconData? icon;

  const GameButton({
    super.key,
    required this.label,
    required this.color,
    required this.textColor,
    required this.onPressed,
    this.height = 54,
    this.radius = 16,
    this.fontSize = 16,
    this.weight = FontWeight.w700,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            minimumSize: Size.fromHeight(height),
            backgroundColor: color,
            foregroundColor: textColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
            textStyle: GamePalette.text(fontSize, weight: weight),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[Icon(icon, size: 26), const SizedBox(width: 8)],
            Flexible(child: Text(label, textAlign: TextAlign.center)),
          ]),
        ),
      );
}

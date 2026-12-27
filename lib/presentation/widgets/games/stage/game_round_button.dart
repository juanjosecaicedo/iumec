import 'package:material_ui/material_ui.dart';

/// A round 44 px button of the games' top bars.
class GameRoundButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final Color background;
  final VoidCallback? onPressed;

  const GameRoundButton({super.key, required this.icon, required this.tooltip, required this.color, this.background = Colors.transparent, required this.onPressed});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: tooltip,
        icon: Icon(icon, size: 22, color: color),
        style: IconButton.styleFrom(
          backgroundColor: background,
          fixedSize: const Size.square(44),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: onPressed,
      );
}

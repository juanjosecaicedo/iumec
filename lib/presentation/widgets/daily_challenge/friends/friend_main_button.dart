import 'package:material_ui/material_ui.dart';
import '../../games/stage/game_button.dart';

/// The main button of a friend challenge, in the color of its cover.
class FriendMainButton extends StatelessWidget {
  final String label;
  final Color tone;
  final VoidCallback? onPressed;

  const FriendMainButton({super.key, required this.label, required this.tone, required this.onPressed});

  @override
  Widget build(BuildContext context) => GameButton(
        label: label,
        color: tone,
        textColor: Colors.white,
        height: 56,
        radius: 18,
        fontSize: 17,
        weight: FontWeight.w800,
        onPressed: onPressed,
      );
}

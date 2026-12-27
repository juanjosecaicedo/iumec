import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

/// The title of a part of the form.
class FriendLabel extends StatelessWidget {
  final String text;

  const FriendLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 12),
        child: Semantics(header: true, child: Text(text, style: GamePalette.text(16, weight: FontWeight.w700, color: GamePalette.of(context).ink))),
      );
}

/// How the text fields of the friend challenges look.
InputDecoration friendInput(BuildContext context, String hint, {Widget? icon, Color? focus, bool filled = true}) {
  final c = GamePalette.of(context);
  OutlineInputBorder border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: 2),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: GamePalette.text(16, color: c.muted),
    counterStyle: GamePalette.text(12, color: c.muted),
    prefixIcon: icon,
    filled: filled,
    fillColor: c.soft,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    border: border(c.line),
    enabledBorder: border(c.line),
    focusedBorder: border(focus ?? c.accent),
    errorBorder: border(c.wrong),
    focusedErrorBorder: border(c.wrong),
    errorStyle: GamePalette.text(13, color: c.wrong),
  );
}

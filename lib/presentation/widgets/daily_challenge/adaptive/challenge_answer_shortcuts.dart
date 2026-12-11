import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Keyboard shortcuts for a question on a computer: 1–4 (or A–D) pick an
/// option and Enter confirms.
class ChallengeAnswerShortcuts extends StatelessWidget {
  final int count;
  final ValueChanged<int>? onPick;
  final VoidCallback? onSubmit;
  final Widget child;

  const ChallengeAnswerShortcuts({super.key, required this.count, required this.onPick, required this.onSubmit, required this.child});

  static const _digits = [LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3, LogicalKeyboardKey.digit4];
  static const _letters = [LogicalKeyboardKey.keyA, LogicalKeyboardKey.keyB, LogicalKeyboardKey.keyC, LogicalKeyboardKey.keyD];

  @override
  Widget build(BuildContext context) {
    final bindings = <ShortcutActivator, VoidCallback>{
      for (var i = 0; i < count && i < _digits.length; i++) ...{
        SingleActivator(_digits[i]): () => onPick?.call(i),
        SingleActivator(_letters[i]): () => onPick?.call(i),
      },
      const SingleActivator(LogicalKeyboardKey.enter): () => onSubmit?.call(),
      const SingleActivator(LogicalKeyboardKey.numpadEnter): () => onSubmit?.call(),
    };

    return CallbackShortcuts(bindings: bindings, child: Focus(autofocus: true, child: child));
  }
}

import 'package:material_ui/material_ui.dart';
import 'motion/challenge_motion.dart';

/// The big confirm button of a question or passage, with a spinner while it
/// sends.
class ChallengeSubmitButton extends StatelessWidget {
  final String label;
  final bool busy;
  final VoidCallback? onPressed;

  const ChallengeSubmitButton({super.key, required this.label, required this.busy, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56), textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      child: AnimatedSwitcher(
        duration: ChallengeMotion.of(context, ChallengeMotion.quick),
        child: busy
            ? const SizedBox.square(key: ValueKey('busy'), dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
            : Text(label, key: ValueKey(label)),
      ),
    );
  }
}

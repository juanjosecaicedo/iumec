import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'challenge_breakpoints.dart';

/// "Teclado: 1–4 eligen · Enter confirma", only on computers.
class ChallengeKeyboardHint extends StatelessWidget {
  const ChallengeKeyboardHint({super.key});

  @override
  Widget build(BuildContext context) {
    if (ChallengeBreakpoints.of(MediaQuery.sizeOf(context).width) != ChallengeWindow.large) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        context.tr('Teclado: 1–4 eligen · Enter confirma'),
        style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}

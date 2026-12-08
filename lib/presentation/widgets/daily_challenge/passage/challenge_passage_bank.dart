import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'passage_answer_controller.dart';

/// The word bank: tapping a word puts it in the next empty blank.
class ChallengePassageBank extends StatelessWidget {
  final PassageAnswerController controller;
  final bool enabled;

  const ChallengePassageBank({super.key, required this.controller, required this.enabled});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bank = controller.passage.bank;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('Toca una palabra para ponerla en el siguiente espacio. Toca un espacio para quitarla.'),
          style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < bank.length; i++)
              OutlinedButton(
                onPressed: !enabled || controller.isUsed(i) ? null : () => controller.pick(i),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                child: Text(bank[i]),
              ),
          ],
        ),
      ],
    );
  }
}

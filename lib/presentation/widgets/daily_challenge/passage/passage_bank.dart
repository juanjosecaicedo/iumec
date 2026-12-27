import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import 'passage_answer_controller.dart';
import 'passage_flights.dart';
import 'passage_tones.dart';

/// The words to choose from, each in its own color. The place of a word
/// already used stays empty.
class PassageBank extends StatelessWidget {
  final PassageAnswerController answer;
  final PassageFlightsState flights;
  final bool enabled;

  const PassageBank({super.key, required this.answer, required this.flights, required this.enabled});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    return Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
      for (final (i, word) in answer.passage.bank.indexed)
        _word(i, word, answer.isUsed(i), c.soft),
    ]);
  }

  Widget _word(int i, String word, bool used, Color empty) => Semantics(
        key: flights.bankKey(i),
        button: true,
        enabled: enabled && !used,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(color: used ? empty : passageTone(i), borderRadius: BorderRadius.circular(14)),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: enabled && !used ? () => flights.pick(i) : null,
              child: Container(
                constraints: const BoxConstraints(minHeight: 46, minWidth: 48),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(word, style: GamePalette.text(16, weight: FontWeight.w700, color: used ? Colors.transparent : Colors.white)),
                ),
              ),
            ),
          ),
        ),
      );
}

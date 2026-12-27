import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';
import 'history_question_dot.dart';

/// A question of an earlier day: how it went, its reference and its points,
/// or a call to practice it.
class HistoryQuestionRow extends StatelessWidget {
  final DailyChallengeQuestion question;
  final int index;
  final VoidCallback onTap;

  const HistoryQuestionRow({super.key, required this.question, required this.index, required this.onTap});

  String _detail(BuildContext context) {
    final a = question.answer;
    if (a == null) return context.tr('Sin responder');
    if (a.isPractice) return context.tr(a.isCorrect ? 'Práctica · Acertaste' : 'Práctica · Fallaste');
    final reference = a.reference?.trim() ?? '';
    // The check already says it was right.
    if (a.isCorrect && reference.isNotEmpty) return reference;
    return [context.tr(a.isCorrect ? 'Acertaste' : 'Fallaste'), if (reference.isNotEmpty) reference].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 14),
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
          child: Row(children: [
            HistoryQuestionDot(answer: question.answer, index: index),
            const SizedBox(width: 12),
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(question.title, style: GamePalette.text(15, weight: FontWeight.w600, height: 20 / 15, color: c.ink)),
                const SizedBox(height: 1),
                Text(_detail(context), style: GamePalette.text(13, height: 18 / 13, color: c.muted)),
              ]),
            ),
            const SizedBox(width: 12),
            _end(context, c),
          ]),
        ),
      ),
    );
  }

  Widget _end(BuildContext context, GameColors c) {
    final a = question.answer;
    if (a == null) {
      final dawn = LuminaFaithDesignSystem.dawn(context);
      return Container(
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: dawn.action, borderRadius: BorderRadius.circular(99)),
        child: Text(context.tr('Practicar'), style: GamePalette.text(14, weight: FontWeight.w700, color: dawn.onAction)),
      );
    }
    if (a.isPractice) return Icon(Icons.chevron_right_rounded, size: 22, color: c.ink);
    return Text('+${a.pointsAwarded}', style: GamePalette.text(15, weight: FontWeight.w700, color: a.isCorrect ? c.ink : c.muted));
  }
}

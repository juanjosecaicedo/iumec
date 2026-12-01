import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/course_assessment.dart';

/// Shared texts for course evaluations.
class AssessmentLabels {
  const AssessmentLabels._();

  static String _fill(String text, Map<String, Object> values) =>
      values.entries.fold<String>(text, (t, e) => t.replaceAll('{${e.key}}', '${e.value}'));

  static String kind(BuildContext context, AssessmentSummary a) =>
      a.isFinal ? context.tr('Evaluación final') : context.tr('Evaluación de la lección');

  static String questions(BuildContext context, int n) =>
      _fill(context.tr(n == 1 ? '{n} pregunta' : '{n} preguntas'), {'n': n});

  static String passWith(BuildContext context, int score) =>
      _fill(context.tr('Apruebas con {p}%'), {'p': score});

  static String minutes(BuildContext context, int minutes) => _fill(context.tr('{n} min'), {'n': minutes});

  static String attemptsLeft(BuildContext context, int n) =>
      _fill(context.tr(n == 1 ? 'Te queda 1 intento' : 'Te quedan {n} intentos'), {'n': n});

  static String questionOf(BuildContext context, int n, int total) =>
      _fill(context.tr('Pregunta {n} de {total}'), {'n': n, 'total': total});

  static String correctOf(BuildContext context, int n, int total) =>
      _fill(context.tr('{n} de {total} correctas'), {'n': n, 'total': total});

  static String bestScore(BuildContext context, double score) =>
      _fill(context.tr('Mejor nota: {p}%'), {'p': percent(score)});

  static String percent(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toStringAsFixed(1);

  static String clock(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  /// Why the evaluation cannot start, in the member's words.
  static String? blocked(BuildContext context, String? reason) => switch (reason) {
        'lesson_pending' => context.tr('Completa la lección para desbloquear la evaluación.'),
        'lessons_pending' => context.tr('Completa todas las lecciones para presentar la evaluación final.'),
        'no_attempts_left' => context.tr('Usaste todos tus intentos. Habla con tu tutor si necesitas otro.'),
        'no_questions' => context.tr('La evaluación aún no tiene preguntas.'),
        _ => null,
      };
}

import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Shared labels for the daily challenge screens.
class ChallengeLabels {
  const ChallengeLabels._();

  static String difficulty(BuildContext context, String value) => switch (value) {
        'medium' => context.tr('Medio'),
        'hard' => context.tr('Difícil'),
        _ => context.tr('Fácil'),
      };

  static String difficultyWithPoints(
    BuildContext context,
    String value,
    int points,
  ) =>
      '${difficulty(context, value)} · +$points pts';

  static String questionOf(BuildContext context, int number, int total) =>
      context
          .tr('Pregunta {n} de {total}')
          .replaceAll('{n}', '$number')
          .replaceAll('{total}', '$total');

  static String date(BuildContext context, DateTime date) =>
      MaterialLocalizations.of(context).formatFullDate(date);
}

import 'package:intl/intl.dart';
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

  /// "Domingo 27 de diciembre", for the title of the hub.
  static String today(BuildContext context, DateTime date) {
    final language = Localizations.localeOf(context).languageCode;
    final text = DateFormat(language == 'es' ? "EEEE d 'de' MMMM" : 'EEEE, MMMM d', language).format(date);
    return text[0].toUpperCase() + text.substring(1);
  }

  static String date(BuildContext context, DateTime date) =>
      MaterialLocalizations.of(context).formatFullDate(date);
}

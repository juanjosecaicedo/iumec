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

  /// The same for an earlier day, with the year when it is not this one.
  static String day(BuildContext context, DateTime date) {
    if (date.year == DateTime.now().year) return today(context, date);
    return '${today(context, date)}${_spanish(context) ? ' de' : ','} ${date.year}';
  }

  static bool _spanish(BuildContext context) => Localizations.localeOf(context).languageCode == 'es';

  /// "30 de diciembre".
  static String monthDay(BuildContext context, DateTime date) {
    final spanish = _spanish(context);
    return DateFormat(spanish ? "d 'de' MMMM" : 'MMMM d', spanish ? 'es' : 'en').format(date);
  }

  /// "Del 14 al 20 de diciembre", or both months when they differ.
  static String span(BuildContext context, DateTime from, DateTime to) {
    if (!_spanish(context)) return '${monthDay(context, from)} – ${monthDay(context, to)}';
    final start = from.month == to.month ? '${from.day}' : monthDay(context, from);
    return 'Del $start al ${monthDay(context, to)}';
  }

  static String date(BuildContext context, DateTime date) =>
      MaterialLocalizations.of(context).formatFullDate(date);
}

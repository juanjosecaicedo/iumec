import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Money, dates and amounts of the event store as the member reads them.
abstract final class StoreFormat {
  static String money(double value) => '\$ ${NumberFormat('#,##0', 'es_CO').format(value)}';

  /// "domingo 17 de enero"
  static String day(BuildContext context, DateTime date) => AppStrings.of(context).isEnglish
      ? DateFormat('EEEE, MMMM d', 'en').format(date)
      : DateFormat("EEEE d 'de' MMMM", 'es_CO').format(date);

  static String left(BuildContext context, int count) =>
      count == 1 ? context.tr('Queda 1') : context.tr('Quedan {n}').replaceAll('{n}', '$count');

  static String shipping(BuildContext context, double cost) =>
      cost > 0 ? context.tr('Envío: {valor}').replaceAll('{valor}', money(cost)) : context.tr('Envío gratis');
}

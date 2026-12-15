import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/appointment.dart';

/// Dates and times of appointments in the app's language.
abstract final class AppointmentLabels {
  static String _lang(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'es';

  static String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  /// "JUL"
  static String month(BuildContext context, DateTime d) =>
      DateFormat.MMM(_lang(context)).format(d).replaceAll('.', '').toUpperCase();

  /// "12:00 PM"
  static String time(BuildContext context, DateTime d) =>
      DateFormat('h:mm a', _lang(context)).format(d).toUpperCase().replaceAll('.', '');

  /// "Viernes, 17 de julio"
  static String longDate(BuildContext context, DateTime d) =>
      _cap(DateFormat.MMMMEEEEd(_lang(context)).format(d));

  /// "Jue 17 dic"
  static String shortDate(BuildContext context, DateTime d) =>
      _cap(DateFormat('EEE d MMM', _lang(context)).format(d).replaceAll('.', ''));

  /// "Consejería", or the type when it has no category.
  static String title(Appointment a) => a.category?.name ?? a.typeLabel;

  /// Pending or confirmed and not yet past (one hour of grace).
  static bool isUpcoming(Appointment a, DateTime now) =>
      a.isCancellable && a.scheduledAt.toLocal().isAfter(now.subtract(const Duration(hours: 1)));
}

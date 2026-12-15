import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../domain/entities/church.dart';
import '../../../domain/entities/church_service.dart';
import '../../../domain/entities/next_church_service.dart';

/// Short texts the churches screens share.
abstract final class ChurchLabels {
  /// "850 m", "2,4 km", "48 km".
  static String distance(BuildContext context, double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    final locale = Localizations.localeOf(context).toString();
    final pattern = km < 10 ? '0.#' : '0';
    return '${NumberFormat(pattern, locale).format(km)} km';
  }

  /// "Hoy · 6:00 PM", "Mañana · 6:00 PM", "Domingo · 9:00 AM".
  static String next(BuildContext context, NextChurchService next) {
    final when = next.isToday
        ? context.tr('Hoy')
        : next.isTomorrow
            ? context.tr('Mañana')
            : context.tr(next.service.dayName);
    return '$when · ${formatServiceTime(next.service.startTime)}';
  }

  /// "Mar 6:00 PM · Jue 5:30 PM · Dom 9:00 AM", at most [max] services.
  static String week(BuildContext context, List<ChurchService> services, {int max = 3}) {
    final sorted = [...services]
      ..sort((a, b) {
        final byDay = a.day.compareTo(b.day);
        return byDay != 0 ? byDay : a.startTime.compareTo(b.startTime);
      });
    final parts = sorted.take(max).map((s) {
      final day = context.tr(s.dayName);
      final short = day.length > 3 ? day.substring(0, 3) : day;
      return '$short ${formatServiceTime(s.startTime)}';
    }).toList();
    if (sorted.length > max) parts.add('+${sorted.length - max}');
    return parts.join(' · ');
  }

  /// "Cl 8 #8-45, Guachené", falling back to the state or the church type.
  static String address(BuildContext context, Church church) {
    final line = [church.address, church.city]
        .where((s) => s != null && s.trim().isNotEmpty)
        .join(', ');
    if (line.isNotEmpty) return line;
    return church.state ?? context.tr(church.typeLabel);
  }
}

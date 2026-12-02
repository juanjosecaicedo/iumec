import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'unavailability_day.dart';
import 'unavailability_month_header.dart';

/// Simple month grid (Monday first): marks unavailable days and services.
class UnavailabilityCalendar extends StatefulWidget {
  final bool Function(DateTime day) isUnavailable;
  final List<DateTime> serviceDates;

  const UnavailabilityCalendar({
    super.key,
    required this.isUnavailable,
    this.serviceDates = const [],
  });

  @override
  State<UnavailabilityCalendar> createState() => _UnavailabilityCalendarState();
}

class _UnavailabilityCalendarState extends State<UnavailabilityCalendar> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _move(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  bool _hasService(DateTime d) => widget.serviceDates.any(
    (s) => s.year == d.year && s.month == d.month && s.day == d.day,
  );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final lead = (_month.weekday + 6) % 7;
    final count = DateUtils.getDaysInMonth(_month.year, _month.month);
    final cells = List<DateTime?>.generate(
      ((lead + count + 6) ~/ 7) * 7,
      (i) => i < lead || i >= lead + count
          ? null
          : DateTime(_month.year, _month.month, i - lead + 1),
    );
    final monday = DateTime(2024, 1, 1);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          UnavailabilityMonthHeader(month: _month, onMove: _move),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Center(
                    child: Text(
                      DateFormat.E(
                        locale,
                      ).format(monday.add(Duration(days: i)))[0].toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (var w = 0; w < cells.length; w += 7)
            Row(
              children: [
                for (final d in cells.sublist(w, w + 7))
                  Expanded(
                    child: d == null
                        ? const SizedBox(height: 44)
                        : UnavailabilityDay(
                            d,
                            widget.isUnavailable(d),
                            _hasService(d),
                          ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

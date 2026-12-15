import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// What the calendar's marks mean.
class AttendanceCalendarLegend extends StatelessWidget {
  const AttendanceCalendarLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Widget item(Widget mark, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
          mark,
          const SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        ]);

    Widget circle(double size, {Color? fill, Color? ring}) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: ring == null ? null : Border.all(color: ring, width: 1.5),
          ),
        );

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 6,
      children: [
        item(circle(10, fill: cs.primary), context.tr('Asististe')),
        item(circle(6, fill: cs.onSurfaceVariant), context.tr('Culto sin registro')),
        item(circle(10, ring: cs.onSurface), context.tr('Hoy')),
      ],
    );
  }
}

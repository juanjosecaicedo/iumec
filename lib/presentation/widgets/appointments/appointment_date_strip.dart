import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// The next 60 days in a row to scroll sideways, with the month on top.
class AppointmentDateStrip extends StatelessWidget {
  final DateTime? selected;
  final ValueChanged<DateTime> onChanged;

  const AppointmentDateStrip({super.key, required this.selected, required this.onChanged});

  static const days = 60;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'es';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final shown = selected ?? today;
    final month = DateFormat('MMMM y', lang).format(shown);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(
        selected == null ? context.tr('Elige un día') : month[0].toUpperCase() + month.substring(1),
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant),
      ),
      const SizedBox(height: 8),
      SizedBox(
        height: 70,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: days,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final d = today.add(Duration(days: i));
            final on = selected != null && DateUtils.isSameDay(d, selected);
            final wd = DateFormat.E(lang).format(d).replaceAll('.', '').toUpperCase();
            return Semantics(
              button: true,
              selected: on,
              label: DateFormat.MMMMEEEEd(lang).format(d),
              excludeSemantics: true,
              child: InkWell(
                onTap: () => onChanged(d),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 54,
                  decoration: BoxDecoration(
                    color: on ? cs.inverseSurface : cs.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: on ? null : Border.all(color: cs.outlineVariant),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(wd, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                        color: on ? cs.onInverseSurface.withValues(alpha: 0.75) : cs.onSurfaceVariant)),
                    Text('${d.day}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700,
                        color: on ? cs.onInverseSurface : cs.onSurface)),
                  ]),
                ),
              ),
            );
          },
        ),
      ),
    ]);
  }
}

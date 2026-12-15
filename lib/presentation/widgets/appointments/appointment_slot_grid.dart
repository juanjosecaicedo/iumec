import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/booked_slot.dart';

/// Half-hour times from 7:00 to 19:30 for the chosen day. Reserved times
/// and those already past are struck through and can't be picked.
class AppointmentSlotGrid extends StatelessWidget {
  final DateTime? date;
  final TimeOfDay? selected;
  final AvailableSlotsResult? slots;
  final bool loading;
  final ValueChanged<TimeOfDay> onChanged;

  const AppointmentSlotGrid({
    super.key,
    required this.date,
    required this.selected,
    required this.slots,
    required this.loading,
    required this.onChanged,
  });

  static final times = [
    for (var h = 7; h < 20; h++) ...[TimeOfDay(hour: h, minute: 0), TimeOfDay(hour: h, minute: 30)],
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = date;
    if (d == null) {
      return Text(context.tr('Elige un día para ver las horas libres.'), style: TextStyle(color: cs.onSurfaceVariant));
    }
    if (loading) return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
    final now = DateTime.now();

    return LayoutBuilder(builder: (context, c) {
      final columns = (c.maxWidth / 104).floor().clamp(3, 6);
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: times.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns, mainAxisSpacing: 8, crossAxisSpacing: 8, mainAxisExtent: 44),
        itemBuilder: (context, i) {
          final t = times[i];
          final at = DateTime(d.year, d.month, d.day, t.hour, t.minute);
          final off = at.isBefore(now) || (slots?.isSlotBooked(at) ?? false);
          final on = !off && selected == t;
          return Semantics(
            button: true,
            enabled: !off,
            selected: on,
            child: InkWell(
              onTap: off ? null : () => onChanged(t),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? cs.primaryContainer : (off ? cs.surfaceContainer : cs.surface),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: on ? cs.primary : cs.outlineVariant, width: on ? 2 : 1),
                ),
                child: Text(
                  t.format(context),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: on ? cs.primary : (off ? cs.onSurfaceVariant : cs.onSurface),
                    decoration: off ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }
}

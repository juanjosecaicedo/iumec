import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';

/// The appointment categories as selectable cards with their description.
class AppointmentCategoryPicker extends StatelessWidget {
  final List<AppointmentCategory> categories;
  final AppointmentCategory? selected;
  final ValueChanged<AppointmentCategory> onChanged;

  const AppointmentCategoryPicker({super.key, required this.categories, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (categories.isEmpty) {
      return Text(context.tr('No hay categorías disponibles por ahora.'), style: TextStyle(color: cs.onSurfaceVariant));
    }
    final radius = BorderRadius.circular(LuminaFaithDesignSystem.radiusLg);

    return Column(children: [
      for (final c in categories)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Semantics(
            selected: c.id == selected?.id,
            child: Material(
              color: c.id == selected?.id ? cs.primaryContainer : cs.surface,
              shape: RoundedRectangleBorder(
                borderRadius: radius,
                side: BorderSide(
                  color: c.id == selected?.id ? cs.primary : cs.outlineVariant,
                  width: c.id == selected?.id ? 2 : 1,
                ),
              ),
              child: InkWell(
                borderRadius: radius,
                onTap: () => onChanged(c),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    Icon(
                      c.id == selected?.id ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      color: c.id == selected?.id ? cs.primary : cs.onSurfaceVariant,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(c.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
                        if (c.description != null && c.description!.trim().isNotEmpty)
                          Text(c.description!, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
    ]);
  }
}

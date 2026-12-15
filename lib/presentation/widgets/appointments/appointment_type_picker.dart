import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';

/// In person or virtual as two cards, the place field for in person, and a
/// line on what happens next.
class AppointmentTypePicker extends StatelessWidget {
  final AppointmentType type;
  final TextEditingController locationController;
  final ValueChanged<AppointmentType> onChanged;

  const AppointmentTypePicker({super.key, required this.type, required this.locationController, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(LuminaFaithDesignSystem.radiusLg);

    Widget option(AppointmentType t, IconData icon, String label) {
      final on = t == type;
      return Expanded(
        child: Semantics(
          selected: on,
          child: Material(
            color: on ? cs.primaryContainer : cs.surface,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: on ? cs.primary : cs.outlineVariant, width: on ? 2 : 1),
            ),
            child: InkWell(
              borderRadius: radius,
              onTap: () => onChanged(t),
              child: SizedBox(
                height: 72,
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(icon, color: on ? cs.primary : cs.onSurface),
                  const SizedBox(height: 4),
                  Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: on ? cs.primary : cs.onSurface)),
                ]),
              ),
            ),
          ),
        ),
      );
    }

    final inPerson = type == AppointmentType.inPerson;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        option(AppointmentType.inPerson, Icons.location_on_outlined, context.tr('Presencial')),
        const SizedBox(width: 8),
        option(AppointmentType.virtual, Icons.videocam_outlined, context.tr('Virtual')),
      ]),
      const SizedBox(height: 10),
      if (inPerson)
        TextField(
          controller: locationController,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.place_outlined),
            hintText: context.tr('Lugar. Ej: Oficina pastoral'),
          ),
        ),
      if (!inPerson)
        Text(
          context.tr('Recibirás el enlace de la reunión cuando el pastor confirme la cita.'),
          style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant),
        ),
    ]);
  }
}

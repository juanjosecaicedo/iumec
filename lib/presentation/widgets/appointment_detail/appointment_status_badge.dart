import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';

/// An appointment's status as a small pill: pending outlined, confirmed in
/// the active green, completed neutral with a check, cancelled or rejected
/// in the error tint, absent outlined.
class AppointmentStatusBadge extends StatelessWidget {
  final AppointmentStatus status;
  final String label;

  const AppointmentStatusBadge({
    super.key,
    required this.status,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (Color? bg, Color fg, Color? border) = switch (status) {
      AppointmentStatus.pending => (null, cs.onSurfaceVariant, cs.outline),
      AppointmentStatus.confirmed => (cs.primaryContainer, cs.primary, null),
      AppointmentStatus.completed => (cs.surfaceContainer, cs.onSurface, cs.outlineVariant),
      AppointmentStatus.cancelled || AppointmentStatus.rejected => (cs.errorContainer, cs.onErrorContainer, null),
      AppointmentStatus.absent => (null, cs.onSurfaceVariant, cs.outlineVariant),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (status == AppointmentStatus.completed) ...[
          Icon(Icons.check, size: 13, color: fg),
          const SizedBox(width: 4),
        ],
        Text(label, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

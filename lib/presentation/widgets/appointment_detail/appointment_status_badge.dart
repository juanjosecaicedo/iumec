import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';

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
    final (lightBg, lightFg) = _colors(status);
    final bg = LuminaFaithDesignSystem.adaptiveTintedBg(
      context,
      lightFg,
      lightBg: lightBg,
    );
    final fg = LuminaFaithDesignSystem.adaptiveAccent(context, lightFg);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  static (Color, Color) _colors(AppointmentStatus s) => switch (s) {
    AppointmentStatus.pending => (
      const Color(0xFFFEF3C7),
      const Color(0xFF92400E),
    ),
    AppointmentStatus.confirmed => (
      const Color(0xFFDBEAFE),
      const Color(0xFF1E40AF),
    ),
    AppointmentStatus.completed => (
      const Color(0xFFDCFCE7),
      const Color(0xFF166534),
    ),
    AppointmentStatus.cancelled => (
      const Color(0xFFF3F4F6),
      const Color(0xFF6B7280),
    ),
    AppointmentStatus.rejected => (
      const Color(0xFFFEE2E2),
      const Color(0xFF991B1B),
    ),
    AppointmentStatus.absent => (
      const Color(0xFFFED7AA),
      const Color(0xFF9A3412),
    ),
  };
}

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
      LuminaFaithDesignSystem.surfaceMuted,
      LuminaFaithDesignSystem.textPrimary,
    ),
    AppointmentStatus.confirmed => (
      LuminaFaithDesignSystem.surfaceMuted,
      LuminaFaithDesignSystem.textPrimary,
    ),
    AppointmentStatus.completed => (
      LuminaFaithDesignSystem.activeFill,
      LuminaFaithDesignSystem.primary,
    ),
    AppointmentStatus.cancelled => (
      LuminaFaithDesignSystem.surfaceMuted,
      LuminaFaithDesignSystem.textSecondary,
    ),
    AppointmentStatus.rejected => (
      LuminaFaithDesignSystem.errorFill,
      LuminaFaithDesignSystem.error,
    ),
    AppointmentStatus.absent => (
      LuminaFaithDesignSystem.surfaceMuted,
      LuminaFaithDesignSystem.textPrimary,
    ),
  };
}

import 'package:flutter/material.dart';
import '../../design_system.dart';
import '../../domain/entities/appointment.dart';

class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback onTap;

  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: LuminaFaithDesignSystem.spaceXs),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppointmentCard.formatDate(appointment.scheduledAt),
                      style: LuminaFaithDesignSystem.labelMd.copyWith(
                        color: LuminaFaithDesignSystem.onBackground,
                      ),
                    ),
                  ),
                  _StatusChip(
                    status: appointment.status,
                    label: appointment.statusLabel,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (appointment.category != null) ...[
                    _CategoryDot(color: appointment.category!.color),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        appointment.category!.name,
                        style: LuminaFaithDesignSystem.bodySm.copyWith(
                          fontWeight: FontWeight.w600,
                          color: LuminaFaithDesignSystem.onBackground,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ] else
                    const Expanded(child: SizedBox()),
                  const SizedBox(width: 8),
                  _TypeChip(
                    type: appointment.type,
                    label: appointment.typeLabel,
                  ),
                ],
              ),
              if (appointment.assignee != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.person_outline,
                      size: 14,
                      color: LuminaFaithDesignSystem.secondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      appointment.assignee!.fullName,
                      style: LuminaFaithDesignSystem.bodySm.copyWith(
                        color: LuminaFaithDesignSystem.secondary,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static String formatDate(DateTime dt) {
    const weekdays = [
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado',
      'Domingo',
    ];
    const months = [
      'Ene',
      'Feb',
      'Mar',
      'Abr',
      'May',
      'Jun',
      'Jul',
      'Ago',
      'Sep',
      'Oct',
      'Nov',
      'Dic',
    ];
    final wd = weekdays[dt.weekday - 1];
    final mo = months[dt.month - 1];
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mi = dt.minute.toString().padLeft(2, '0');
    final amPm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$wd ${dt.day} $mo · $h:$mi $amPm';
  }
}

class _CategoryDot extends StatelessWidget {
  final String color;
  const _CategoryDot({required this.color});

  @override
  Widget build(BuildContext context) {
    final c = _hexColor(color);
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    );
  }

  static Color _hexColor(String hex) {
    final h = hex.replaceFirst('#', '');
    if (h.length == 6) {
      return Color(int.parse('FF$h', radix: 16));
    }
    return LuminaFaithDesignSystem.primary;
  }
}

class _StatusChip extends StatelessWidget {
  final AppointmentStatus status;
  final String label;
  const _StatusChip({required this.status, required this.label});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600),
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

class _TypeChip extends StatelessWidget {
  final AppointmentType type;
  final String label;
  const _TypeChip({required this.type, required this.label});

  @override
  Widget build(BuildContext context) {
    final icon = type == AppointmentType.inPerson
        ? Icons.location_on_outlined
        : Icons.videocam_outlined;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: LuminaFaithDesignSystem.secondary),
        const SizedBox(width: 3),
        Text(
          label,
          style: LuminaFaithDesignSystem.bodySm.copyWith(
            color: LuminaFaithDesignSystem.secondary,
          ),
        ),
      ],
    );
  }
}

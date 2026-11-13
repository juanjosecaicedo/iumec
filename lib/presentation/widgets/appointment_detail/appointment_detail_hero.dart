import 'package:material_ui/material_ui.dart';
import '../../../core/utils/color_utils.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';
import '../appointment_card.dart';
import 'appointment_detail_hero_badge.dart';

class AppointmentDetailHero extends StatelessWidget {
  final Appointment appointment;
  const AppointmentDetailHero({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final color = parseHexColor(
      appointment.category?.color,
      fallback: LuminaFaithDesignSystem.primary,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, color.withValues(alpha: 0.75)],
        ),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.event_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.category?.name ?? 'Cita',
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppointmentCard.formatDate(appointment.scheduledAt),
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
          AppointmentDetailHeroBadge(label: appointment.statusLabel),
        ],
      ),
    );
  }
}

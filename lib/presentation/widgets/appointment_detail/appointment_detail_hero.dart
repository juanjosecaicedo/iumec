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
      fallback: Theme.of(context).colorScheme.primary,
    );
    final cs = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: cs.outlineVariant),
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
                  color: cs.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.event_outlined,
                  color: cs.onSurface,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      // Category color only as a small dot (monochrome UI).
                      CircleAvatar(radius: 4, backgroundColor: color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          appointment.category?.name ?? 'Cita',
                          style: Theme.of(context).textTheme.headlineSmall!
                              .copyWith(color: cs.onSurface, fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Text(
                      AppointmentCard.formatDate(appointment.scheduledAt),
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: cs.onSurfaceVariant,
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

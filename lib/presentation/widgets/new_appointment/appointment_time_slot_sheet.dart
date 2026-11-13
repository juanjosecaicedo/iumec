import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'appointment_slot_chip.dart';

import '../../../core/l10n/app_strings.dart';
Future<TimeOfDay?> showAppointmentTimeSlotSheet(
  BuildContext context, {
  required DateTime selectedDate,
  required dynamic slotsResult,
}) {
  final times = <TimeOfDay>[
    for (var h = 7; h < 20; h++) ...[
      TimeOfDay(hour: h, minute: 0),
      TimeOfDay(hour: h, minute: 30),
    ],
  ];

  return showModalBottomSheet<TimeOfDay>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(LuminaFaithDesignSystem.radiusXl),
      ),
    ),
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.outlineVariant,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
          child: Text(
            context.tr('Selecciona una hora'),
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Flexible(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: LuminaFaithDesignSystem.spaceSm,
              vertical: LuminaFaithDesignSystem.spaceXs,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 2.2,
            ),
            itemCount: times.length,
            shrinkWrap: true,
            itemBuilder: (ctx, i) {
              final t = times[i];
              final slotDt = DateTime(
                selectedDate.year,
                selectedDate.month,
                selectedDate.day,
                t.hour,
                t.minute,
              );
              final isBooked = slotsResult?.isSlotBooked(slotDt) ?? false;
              return AppointmentSlotChip(
                label: t.format(ctx),
                isBooked: isBooked,
                onTap: isBooked ? null : () => Navigator.pop(ctx, t),
              );
            },
          ),
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
      ],
    ),
  );
}

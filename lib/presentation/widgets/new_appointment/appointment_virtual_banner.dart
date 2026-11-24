import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

import '../../../core/l10n/app_strings.dart';
class AppointmentVirtualBanner extends StatelessWidget {
  const AppointmentVirtualBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
      decoration: BoxDecoration(
        color: LuminaFaithDesignSystem.surfaceMuted,
        borderRadius: BorderRadius.circular(
          LuminaFaithDesignSystem.radiusDefault,
        ),
        border: Border.all(color: LuminaFaithDesignSystem.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: LuminaFaithDesignSystem.surfaceMuted,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.videocam_outlined,
              color: LuminaFaithDesignSystem.textPrimary,
              size: 22,
            ),
          ),
          const SizedBox(width: LuminaFaithDesignSystem.spaceSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Enlace de reunión virtual'),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: LuminaFaithDesignSystem.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('Un usuario administrador asignará y compartirá el enlace para tu cita virtual una vez confirmada la solicitud.'),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: LuminaFaithDesignSystem.textPrimary,
                    fontSize: 12.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

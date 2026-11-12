import 'package:flutter/material.dart';
import '../../../core/utils/home_formatters.dart';
import '../../../design_system.dart';
import '../../../domain/entities/public_event.dart';

class HomeFeaturedEventDetails extends StatelessWidget {
  final PublicEvent event;
  const HomeFeaturedEventDetails({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final churchOrLocation =
        event.church?['name'] as String? ?? event.location ?? 'Sede IUMEC';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: LuminaFaithDesignSystem.primaryContainer.withValues(
                  alpha: 0.15,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                !event.isPaid ? 'Entrada Libre' : 'Inscripción',
                style: LuminaFaithDesignSystem.labelMd.copyWith(
                  color: LuminaFaithDesignSystem.primary,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              formatShortTime(event.startDate),
              style: LuminaFaithDesignSystem.bodySm.copyWith(
                color: LuminaFaithDesignSystem.secondary,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          event.title,
          style: LuminaFaithDesignSystem.bodyLg.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 13.5,
            color: LuminaFaithDesignSystem.onBackground,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          churchOrLocation,
          style: LuminaFaithDesignSystem.bodySm.copyWith(
            color: LuminaFaithDesignSystem.secondary,
            fontSize: 11,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

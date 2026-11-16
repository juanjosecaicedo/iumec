import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/home_formatters.dart';
import '../../../design_system.dart';
import '../../../domain/entities/public_event.dart';

class HomeFeaturedEventDetails extends StatelessWidget {
  final PublicEvent event;
  const HomeFeaturedEventDetails({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final churchOrLocation =
        event.church?['name'] as String? ??
        event.location ??
        context.tr('Sede IUMEC');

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
                context.tr(!event.isPaid ? 'Entrada Libre' : 'Inscripción'),
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  color: LuminaFaithDesignSystem.primary,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              formatShortTime(event.startDate),
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          event.title,
          style: Theme.of(context).textTheme.bodyLarge!.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 13.5,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          churchOrLocation,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 11,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

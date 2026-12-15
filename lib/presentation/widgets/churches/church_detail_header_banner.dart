import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church.dart';
import 'church_card_logo.dart';
import 'church_labels.dart';

/// Logo, name, type, full address and distance at the top of a church.
class ChurchDetailHeaderBanner extends StatelessWidget {
  final Church church;
  final double? distanceKm;

  const ChurchDetailHeaderBanner({super.key, required this.church, this.distanceKm});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final address = [church.address, church.city, church.state]
        .where((s) => s != null && s.trim().isNotEmpty)
        .join(', ');
    final muted = TextStyle(fontSize: 14, height: 1.4, color: cs.onSurfaceVariant);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChurchCardLogo(church: church, size: 60),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                church.name,
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      fontSize: 22,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer,
                  borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
                ),
                child: Text(
                  context.tr(church.typeLabel),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurface),
                ),
              ),
              if (address.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(address, style: muted),
              ],
              if (distanceKm != null)
                Text(
                  '${ChurchLabels.distance(context, distanceKm!)} ${context.tr('de ti')}',
                  style: muted.copyWith(fontSize: 13),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church_directory_entry.dart';
import '../../screens/church/church_detail_screen.dart';
import 'church_card_logo.dart';
import 'church_labels.dart';
import 'church_nearest_card_actions.dart';

/// The church nearest to the member, highlighted above the list on the
/// theme's inverse surface.
class ChurchNearestCard extends StatelessWidget {
  final ChurchDirectoryEntry entry;
  const ChurchNearestCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ink = cs.onInverseSurface;
    final muted = ink.withValues(alpha: 0.72);
    final church = entry.church;
    final next = entry.next;
    final radius = BorderRadius.circular(LuminaFaithDesignSystem.radiusXl - 4);
    final place = [
      ChurchLabels.address(context, church),
      if (entry.distanceKm != null) ChurchLabels.distance(context, entry.distanceKm!),
    ].join(' · ');

    return Material(
      color: cs.inverseSurface,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: () => ChurchDetailScreen.open(context, entry),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              ChurchCardLogo(church: church, size: 52, onDark: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(church.name,
                      style: TextStyle(fontSize: 17, height: 1.3, fontWeight: FontWeight.w600, color: ink)),
                  const SizedBox(height: 4),
                  Text(place, style: TextStyle(fontSize: 13, color: muted)),
                ]),
              ),
            ]),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: ink.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.tr('Próximo culto'), style: TextStyle(fontSize: 12, color: muted)),
                const SizedBox(height: 2),
                Text(
                  next != null ? ChurchLabels.next(context, next) : context.tr('Horarios por confirmar con la sede'),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: ink),
                ),
                if (church.services.length > 1) ...[
                  const SizedBox(height: 4),
                  Text(ChurchLabels.week(context, church.services), style: TextStyle(fontSize: 12, color: muted)),
                ],
              ]),
            ),
            const SizedBox(height: 16),
            ChurchNearestCardActions(entry: entry, iconColor: ink),
          ]),
        ),
      ),
    );
  }
}

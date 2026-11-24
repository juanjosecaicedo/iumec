import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church.dart';
import '../church_avatar.dart';

class ChurchDetailHeaderBanner extends StatelessWidget {
  final Church church;
  final Color color;

  const ChurchDetailHeaderBanner({super.key, required this.church, required this.color});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final margin = LuminaFaithDesignSystem.getPageMargin(context);
    final cityState = [church.city, church.state].whereType<String>().join(', ');

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(margin),
      color: cs.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ChurchAvatar(
                churchName: church.name,
                logoUrl: church.logoUrl,
                backgroundColor: color,
                radius: 28,
                fontSize: 24,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      church.name,
                      style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildTypeBadge(cs),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (cityState.isNotEmpty) _infoRow(context, Icons.location_city_outlined, cityState),
          if (church.address != null) ...[
            const SizedBox(height: 6),
            _infoRow(context, Icons.location_on_outlined, church.address!),
          ],
          if (church.email != null) ...[
            const SizedBox(height: 6),
            _infoRow(context, Icons.mail_outline, church.email!),
          ],
        ],
      ),
    );
  }

  Widget _buildTypeBadge(ColorScheme cs) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: cs.surfaceContainer,
      borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
      border: Border.all(color: cs.outlineVariant),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(
          church.typeLabel.toUpperCase(),
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: cs.onSurface),
        ),
      ],
    ),
  );

  Widget _infoRow(BuildContext context, IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Theme.of(context).colorScheme.onSurface),
        ),
      ),
    ],
  );
}

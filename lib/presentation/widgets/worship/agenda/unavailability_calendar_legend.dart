import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

class UnavailabilityLegend extends StatelessWidget {
  const UnavailabilityLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final style = TextStyle(fontSize: 12, color: cs.onSurfaceVariant);
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, size: 10, color: cs.onSurface),
            const SizedBox(width: 6),
            Text(context.tr('Servicio programado'), style: style),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: cs.surfaceContainer,
                border: Border.all(color: cs.outline),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 6),
            Text(context.tr('No disponible'), style: style),
          ],
        ),
      ],
    );
  }
}

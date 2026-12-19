import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// "N requests wait for your prayer" card with the "Pray now" button.
class PrayNowBanner extends StatelessWidget {
  final int waiting;
  final int urgent;
  final VoidCallback onStart;

  const PrayNowBanner({super.key, required this.waiting, required this.urgent, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final subtitle = urgent > 0
        ? '$urgent ${context.tr(urgent == 1 ? 'urgente' : 'urgentes')} · ${context.tr('unos minutos bastan')}'
        : context.tr('unos minutos bastan');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: cs.surfaceContainer,
              borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
            ),
            child: Icon(Icons.favorite_border, color: cs.onSurface),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  waiting == 1
                      ? context.tr('1 petición espera tu oración')
                      : '$waiting ${context.tr('peticiones esperan tu oración')}',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonal(
            onPressed: onStart,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            child: Text(context.tr('Orar ahora')),
          ),
        ],
      ),
    );
  }
}

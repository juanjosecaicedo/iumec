import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// The four things identifying unlocks, as small tiles.
class HomeGuestBenefitsGrid extends StatelessWidget {
  final int columns;
  const HomeGuestBenefitsGrid({super.key, this.columns = 2});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = [
      (Icons.emoji_events_outlined, context.tr('Reto diario'), context.tr('Preguntas bíblicas, puntos y racha')),
      (Icons.grid_on_outlined, context.tr('Sopa bíblica'), context.tr('Niveles por mundos y estrellas')),
      (Icons.event_available_outlined, context.tr('Asistencia'), context.tr('Se registra sola al llegar a tu sede')),
      (Icons.chat_bubble_outline, context.tr('Citas'), context.tr('Agenda con un pastor')),
    ];

    Widget tile((IconData, String, String) item) => Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cs.surfaceContainer,
            borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(item.$1, size: 22, color: cs.onSurface),
            const SizedBox(height: 6),
            Text(item.$2, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
            const SizedBox(height: 2),
            Text(item.$3, style: TextStyle(fontSize: 12, height: 1.35, color: cs.onSurfaceVariant)),
          ]),
        );

    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += columns) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 8));
      rows.add(IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var j = i; j < i + columns && j < items.length; j++) ...[
            if (j > i) const SizedBox(width: 8),
            Expanded(child: tile(items[j])),
          ],
        ]),
      ));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }
}

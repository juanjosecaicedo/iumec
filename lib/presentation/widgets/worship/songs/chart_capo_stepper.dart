import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_song_chart.dart';

/// Capo with − / + and the "sounds in A · you play G shapes" legend.
class ChartCapoStepper extends StatelessWidget {
  final WorshipSongChart chart;
  final ValueChanged<int> onChanged;

  const ChartCapoStepper({
    super.key,
    required this.chart,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        OutlinedButton(
          onPressed: chart.capo > 0 ? () => onChanged(chart.capo - 1) : null,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(44, 44),
            padding: EdgeInsets.zero,
          ),
          child: Icon(
            Icons.remove,
            semanticLabel: context.tr('Quitar un traste'),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                '${chart.capo}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${context.tr('Suena en')} ${chart.soundingKey} · '
                '${context.tr('tocas formas de')} ${chart.shapeKey}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
        OutlinedButton(
          onPressed: chart.capo < 11 ? () => onChanged(chart.capo + 1) : null,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(44, 44),
            padding: EdgeInsets.zero,
          ),
          child: Icon(Icons.add, semanticLabel: context.tr('Subir un traste')),
        ),
      ],
    );
  }
}

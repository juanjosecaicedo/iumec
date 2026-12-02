import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_chart_provider.dart';
import 'chart_color_swatches.dart';
import 'chart_compact_switch.dart';
import 'chart_setting_label.dart';

/// Colors of chords and notes, and whether the description and notes show.
class ChartColorSettings extends StatelessWidget {
  final WorshipChartProvider provider;

  const ChartColorSettings({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final c = provider.chart!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        ChartSettingLabel(context.tr('Color de acordes')),
        ChartColorSwatches(
          selected: c.chordColor,
          onSelected: (v) => provider.setReading(chordColor: v),
        ),
        const SizedBox(height: 18),
        ChartSettingLabel(context.tr('Color de notas')),
        ChartColorSwatches(
          selected: c.notesColor,
          onSelected: (v) => provider.setReading(notesColor: v),
        ),
        ChartCompactSwitch(
          value: c.showDetails,
          title: 'Descripción y notas',
          subtitle: 'Muestra la descripción y las notas de cada sección',
          onChanged: (v) => provider.setReading(showDetails: v),
        ),
      ],
    );
  }
}

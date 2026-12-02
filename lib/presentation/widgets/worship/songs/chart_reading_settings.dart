import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_chart_provider.dart';
import 'chart_color_settings.dart';
import 'chart_font_slider.dart';
import 'chart_compact_switch.dart';
import 'chart_setting_label.dart';
import 'worship_segmented.dart';

/// Notation, view, font size and compact view: how the member reads songs.
class ChartReadingSettings extends StatelessWidget {
  final WorshipChartProvider provider;

  const ChartReadingSettings({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final p = provider;
    final c = p.chart!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChartSettingLabel(context.tr('Cifrado')),
        WorshipSegmented(
          selected: c.notation,
          options: const {
            'american': 'A B C',
            'numbers': '1 2 3',
            'numerals': 'I II III',
          },
          onChanged: (v) => p.setReading(notation: v),
        ),
        const SizedBox(height: 18),
        ChartSettingLabel(context.tr('Vista')),
        WorshipSegmented(
          selected: c.view,
          options: {
            'both': context.tr('Ambos'),
            'chords': context.tr('Acordes'),
            'lyrics': context.tr('Letra'),
          },
          onChanged: (v) => p.setReading(view: v),
        ),
        const SizedBox(height: 18),
        ChartSettingLabel(
          context.tr('Tamaño de letra'),
          hint: '${c.fontSize} px',
        ),
        ChartFontSlider(
          value: c.fontSize,
          onChanged: (v) => p.setReading(fontSize: v),
        ),
        ChartCompactSwitch(
          value: c.compactView,
          onChanged: (v) => p.setReading(compact: v),
        ),
        ChartColorSettings(provider: p),
      ],
    );
  }
}

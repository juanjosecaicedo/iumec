import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_submit_provider.dart';
import 'contrast_badge.dart';
import 'hex_color_field.dart';
import 'option_segments.dart';

/// Solid or gradient background, its colours and the text colour.
class ThemeColorsSection extends StatelessWidget {
  const ThemeColorsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DailyVerseSubmitProvider>();
    final d = p.draft;
    final fields = [
      HexColorField(label: 'Color de fondo', value: d.backgroundColor, onChanged: (v) => p.update(p.draft.copyWith(backgroundColor: v))),
      if (d.gradient)
        HexColorField(label: 'Fin del degradado', value: d.gradientEnd ?? '#1D4ED8', onChanged: (v) => p.update(p.draft.copyWith(gradientEnd: v))),
      HexColorField(label: 'Color de letra', value: d.textColor, onChanged: (v) => p.update(p.draft.copyWith(textColor: v))),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(context.tr('Fondo'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      OptionSegments<bool>(
        options: [SegmentOption(false, context.tr('Color sólido')), SegmentOption(true, context.tr('Degradado'))],
        selected: d.gradient,
        onChanged: (g) => p.update(p.draft.copyWith(gradient: g, gradientEnd: g ? (d.gradientEnd ?? '#1D4ED8') : null)),
      ),
      const SizedBox(height: 12),
      LayoutBuilder(builder: (context, c) {
        final perRow = c.maxWidth >= 520 ? fields.length : 2;
        final w = (c.maxWidth - 10 * (perRow - 1)) / perRow;
        return Wrap(spacing: 10, runSpacing: 12, children: [for (final f in fields) SizedBox(width: w, child: f)]);
      }),
      const SizedBox(height: 12),
      const ContrastBadge(),
    ]);
  }
}

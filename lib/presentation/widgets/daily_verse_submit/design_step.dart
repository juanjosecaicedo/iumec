import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_submit_provider.dart';
import '../daily_verse/daily_verse_theme_helper.dart';
import 'design_preview_switch.dart';
import 'option_segments.dart';
import 'palette_picker.dart';
import 'theme_colors_section.dart';

const _fontNames = {'sans': 'Sans', 'serif': 'Serif', 'display': 'Display', 'mono': 'Mono'};

/// Step 2 · The verse's design, with the preview on top (on phones; on wide
/// screens the preview has its own pane).
class DesignStep extends StatelessWidget {
  final bool showPreview;

  const DesignStep({super.key, this.showPreview = true});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DailyVerseSubmitProvider>();
    final d = p.draft;
    Widget title(String t) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(context.tr(t), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (showPreview) ...[const DesignPreviewSwitch(), const SizedBox(height: 20)],
      const PalettePicker(),
      const SizedBox(height: 20),
      const ThemeColorsSection(),
      const SizedBox(height: 20),
      title('Tipografía'),
      OptionSegments<String>(
        options: [
          for (final f in p.config.allowedFonts)
            SegmentOption(
              f,
              _fontNames[f] ?? f,
              style: DailyVerseThemeHelper.resolveVerseTextStyle(
                  fontKey: f, color: Theme.of(context).colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.w400),
            ),
        ],
        selected: d.font,
        onChanged: (f) => p.update(p.draft.copyWith(font: f)),
      ),
      const SizedBox(height: 20),
      title('Alineación'),
      OptionSegments<String>(
        options: [
          SegmentOption('left', context.tr('Izquierda'), icon: Icons.format_align_left),
          SegmentOption('center', context.tr('Centro'), icon: Icons.format_align_center),
          SegmentOption('right', context.tr('Derecha'), icon: Icons.format_align_right),
        ],
        selected: d.alignment,
        onChanged: (a) => p.update(p.draft.copyWith(alignment: a)),
      ),
    ]);
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_submit_provider.dart';
import '../daily_verse/daily_verse_theme_helper.dart';

/// The palettes the system allows; one tap sets background and text colours.
class PalettePicker extends StatelessWidget {
  const PalettePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = context.watch<DailyVerseSubmitProvider>();
    final presets = p.config.colorPresets;
    if (presets.isEmpty) return const SizedBox.shrink();
    final d = p.draft;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.tr('Paletas'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Wrap(spacing: 10, runSpacing: 10, children: [
        for (final preset in presets)
          Builder(builder: (context) {
            final active = d.backgroundColor.toUpperCase() == preset.background.toUpperCase() &&
                d.textColor.toUpperCase() == preset.text.toUpperCase();
            return Tooltip(
              message: preset.name,
              child: Semantics(
                button: true,
                selected: active,
                label: preset.name,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => p.update(d.copyWith(
                    gradient: preset.isGradient,
                    backgroundColor: preset.background,
                    gradientEnd: preset.gradientEnd,
                    textColor: preset.text,
                  )),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: DailyVerseThemeHelper.themeDecoration(
                      gradient: preset.isGradient,
                      background: preset.background,
                      gradientEnd: preset.gradientEnd,
                      borderRadius: BorderRadius.circular(22),
                    ).copyWith(border: Border.all(color: active ? cs.primary : cs.outlineVariant, width: active ? 3 : 1)),
                  ),
                ),
              ),
            );
          }),
      ]),
      const SizedBox(height: 6),
      Text(context.tr('Las paletas vienen de la configuración del sistema.'),
          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
    ]);
  }
}

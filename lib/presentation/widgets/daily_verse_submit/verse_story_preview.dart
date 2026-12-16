import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_verse_draft.dart';
import '../daily_verse/daily_verse_theme_helper.dart';

/// The first story (the verse) inside a phone frame.
class VerseStoryPreview extends StatelessWidget {
  final DailyVerseDraft draft;
  final String reference;
  final String byline;
  final double width;

  const VerseStoryPreview({super.key, required this.draft, required this.reference, required this.byline, this.width = 220});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = DailyVerseThemeHelper.parseHexColor(draft.textColor);
    final text = draft.verseText.trim().isEmpty ? context.tr('Aquí se mostrará el texto del versículo...') : draft.verseText;
    final align = DailyVerseThemeHelper.resolveTextAlign(draft.alignment);
    return Center(
      child: Semantics(
        label: context.tr('Vista previa de la historia'),
        child: Container(
          width: width,
          height: width * 16 / 9,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: cs.onSurface, width: 6),
          ),
          decoration: DailyVerseThemeHelper.themeDecoration(
            gradient: draft.gradient,
            background: draft.backgroundColor,
            gradientEnd: draft.gradientEnd,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            crossAxisAlignment: DailyVerseThemeHelper.resolveCrossAxisAlignment(draft.alignment),
            children: [
              Row(children: [
                Expanded(child: Container(height: 3, color: color)),
                const SizedBox(width: 4),
                Expanded(child: Container(height: 3, color: color.withValues(alpha: 0.35))),
              ]),
              const Spacer(),
              Text(text, maxLines: 7, overflow: TextOverflow.ellipsis, textAlign: align,
                  style: DailyVerseThemeHelper.resolveVerseTextStyle(fontKey: draft.font, color: color, fontSize: 16)),
              const SizedBox(height: 10),
              Text(reference, textAlign: align, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
              if (byline.isNotEmpty)
                Text(byline, textAlign: align, style: TextStyle(fontSize: 11, color: color.withValues(alpha: 0.85))),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

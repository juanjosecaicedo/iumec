import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_verse_draft.dart';
import '../daily_verse/daily_verse_theme_helper.dart';

/// The home card as the members will see it, with the chosen design.
class VerseCardPreview extends StatelessWidget {
  final DailyVerseDraft draft;
  final String reference;
  final String byline;

  const VerseCardPreview({super.key, required this.draft, required this.reference, required this.byline});

  @override
  Widget build(BuildContext context) {
    final color = DailyVerseThemeHelper.parseHexColor(draft.textColor);
    final text = draft.verseText.trim().isEmpty ? context.tr('Aquí se mostrará el texto del versículo...') : draft.verseText;
    return Semantics(
      label: context.tr('Vista previa de la tarjeta'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: DailyVerseThemeHelper.themeDecoration(
          gradient: draft.gradient,
          background: draft.backgroundColor,
          gradientEnd: draft.gradientEnd,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: DailyVerseThemeHelper.resolveCrossAxisAlignment(draft.alignment),
          children: [
            Row(children: [
              Expanded(
                child: Text(context.tr('VERSÍCULO DEL DÍA'),
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: color)),
              ),
              Text(context.tr('Ver historia y video'), style: TextStyle(fontSize: 11, color: color)),
            ]),
            const SizedBox(height: 10),
            Text(
              text,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              textAlign: DailyVerseThemeHelper.resolveTextAlign(draft.alignment),
              style: DailyVerseThemeHelper.resolveVerseTextStyle(fontKey: draft.font, color: color, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Text(reference, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
            if (byline.isNotEmpty)
              Text(byline, style: TextStyle(fontSize: 12, color: color.withValues(alpha: 0.85))),
          ],
        ),
      ),
    );
  }
}

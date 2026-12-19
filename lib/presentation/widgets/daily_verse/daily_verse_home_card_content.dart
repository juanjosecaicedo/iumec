import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_verse.dart';
import '../../../domain/entities/daily_verse_engagement.dart';
import 'daily_verse_home_card_footer.dart';
import 'daily_verse_home_card_header.dart';
import 'daily_verse_home_metrics_bar.dart';
import 'daily_verse_theme_helper.dart';

class DailyVerseHomeCardContent extends StatelessWidget {
  final DailyVerseToday state;
  final DailyVerse verse;
  final ValueChanged<DailyVerseToday> onOpenStory;

  const DailyVerseHomeCardContent({
    super.key,
    required this.state,
    required this.verse,
    required this.onOpenStory,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final align = DailyVerseThemeHelper.resolveTextAlign(verse.themeAlignment);
    final crossAlign = DailyVerseThemeHelper.resolveCrossAxisAlignment(verse.themeAlignment);
    final verseStyle = DailyVerseThemeHelper.resolveVerseTextStyle(
      fontKey: verse.themeFont,
      color: cs.onSurface,
      fontSize: 16.5,
      fontWeight: FontWeight.w600,
      height: 1.4,
    );
    final showMetrics = state.engagement != null || state.supportsEngagement;

    return InkWell(
      onTap: () => onOpenStory(state),
      borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
          border: Border.all(color: cs.outlineVariant),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: crossAlign,
          children: [
            DailyVerseHomeCardHeader(state: state, verse: verse),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: Text(
                '“${verse.verseText}”',
                textAlign: align,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: verseStyle,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: Text(
                verse.displayReference,
                textAlign: align,
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 14),
            DailyVerseHomeCardFooter(verse: verse),
            if (showMetrics)
              DailyVerseHomeMetricsBar(
                summary: state.engagement ?? const DailyVerseEngagementSummary(),
              ),
          ],
        ),
      ),
    );
  }
}

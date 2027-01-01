import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_verse.dart';
import 'daily_verse_home_actions.dart';
import 'daily_verse_home_card_footer.dart';
import 'daily_verse_home_card_header.dart';
import 'daily_verse_live.dart';
import 'daily_verse_theme_helper.dart';

class DailyVerseHomeCardContent extends StatelessWidget {
  final DailyVerseToday state;
  final DailyVerse verse;
  final ValueChanged<DailyVerseToday> onOpenStory;

  const DailyVerseHomeCardContent({super.key, required this.state, required this.verse, required this.onOpenStory});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasActions = state.engagement != null || state.supportsEngagement;
    void open() => onOpenStory(state);

    return Material(
      color: cs.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: InkWell(
        onTap: open,
        child: Padding(
          padding: EdgeInsets.fromLTRB(18, 18, 18, hasActions ? 6 : 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DailyVerseHomeCardHeader(state: state, verse: verse),
              const SizedBox(height: 14),
              // As its author set it up: their font and their alignment.
              SizedBox(
                width: double.infinity,
                child: Text(
                  verse.verseText,
                  textAlign: DailyVerseThemeHelper.resolveTextAlign(verse.themeAlignment),
                  maxLines: 7,
                  overflow: TextOverflow.ellipsis,
                  style: DailyVerseThemeHelper.resolveVerseTextStyle(
                    fontKey: verse.themeFont,
                    color: cs.onSurface,
                    fontSize: 22,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DailyVerseHomeCardFooter(verse: verse, onOpen: open),
              if (hasActions)
                DailyVerseLive(
                  key: ValueKey(verse.id),
                  today: state,
                  child: DailyVerseHomeActions(today: state),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

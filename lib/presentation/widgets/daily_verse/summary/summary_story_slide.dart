import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_verse.dart';
import '../daily_verse_theme_helper.dart';
import 'summary_html_view.dart';

/// Third story: the author's optional reflection, on the verse theme.
class SummaryStorySlide extends StatelessWidget {
  final DailyVerse verse;
  final double bottomInset;
  final bool dimmed;

  const SummaryStorySlide({
    super.key,
    required this.verse,
    this.bottomInset = 0,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = DailyVerseThemeHelper.parseHexColor(
      verse.themeTextColor,
      fallback: Colors.white,
    );
    return Container(
      decoration: DailyVerseThemeHelper.buildBackgroundDecoration(verse),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 92, 24, 24 + bottomInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: textColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.bookOpen, size: 14, color: textColor),
                    const SizedBox(width: 6),
                    Text(
                      context.tr('REFLEXIÓN'),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: SummaryHtmlView(html: verse.summaryHtml ?? '', color: textColor),
                ),
              ),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: dimmed ? 0 : 0.8,
                child: Text(
                  verse.displayReference,
                  style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

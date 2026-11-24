import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../../../domain/entities/daily_verse.dart';
import '../daily_verse/daily_verse_theme_helper.dart';

/// Neutral month/day badge; the verse theme only appears as a small dot.
class VerseDateBadge extends StatelessWidget {
  final DailyVerse verse;

  const VerseDateBadge({super.key, required this.verse});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final date = DateTime.tryParse(verse.verseDate ?? '');
    final locale = Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'es_CO';
    final month = date == null ? '' : DateFormat.MMM(locale).format(date).replaceAll('.', '').toUpperCase();
    final themeDot = DailyVerseThemeHelper.parseHexColor(
      verse.themeBackgroundColor,
      fallback: cs.onSurfaceVariant,
    );
    return Container(
      width: 48,
      height: 60,
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(month, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                Text(
                  date == null ? '—' : '${date.day}'.padLeft(2, '0'),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: cs.onSurface),
                ),
              ],
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: themeDot, shape: BoxShape.circle),
            ),
          ),
        ],
      ),
    );
  }
}

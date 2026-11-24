import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/daily_verse_formatters.dart';
import '../../../../domain/entities/daily_verse_engagement.dart';

/// Floating row of reactions shown above the story bar.
/// Rendered over the story (black scrim + white), so it keeps story colors.
class ReactionPicker extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelected;

  const ReactionPicker({super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final type in dailyVerseReactionTypes)
            Tooltip(
              message: context.tr(dailyVerseReactionLabel[type] ?? type),
              child: Semantics(
                button: true,
                selected: selected == type,
                label: context.tr(dailyVerseReactionLabel[type] ?? type),
                child: InkResponse(
                  onTap: () => onSelected(type),
                  radius: 28,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected == type
                          ? Colors.white.withValues(alpha: 0.22)
                          : Colors.transparent,
                    ),
                    child: Text(
                      dailyVerseReactionEmoji[type] ?? '',
                      style: TextStyle(fontSize: selected == type ? 28 : 25),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/lesson_comment.dart';
import 'discussion_labels.dart';

/// All / Questions / Comments / Suggestions.
class DiscussionFilterChips extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onSelected;

  const DiscussionFilterChips({super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    const values = <String?>[null, ...LessonCommentType.all];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          for (final value in values) ...[
            ChoiceChip(
              label: Text(DiscussionLabels.filter(context, value)),
              selected: selected == value,
              onSelected: (_) => onSelected(value),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

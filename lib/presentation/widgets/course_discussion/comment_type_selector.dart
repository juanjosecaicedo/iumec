import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/lesson_comment.dart';
import 'discussion_labels.dart';

/// What the member is about to post: a question, a comment or a suggestion,
/// as a full-width segmented control above the text field.
class CommentTypeSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const CommentTypeSelector({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: SegmentedButton<String>(
        showSelectedIcon: false,
        style: const ButtonStyle(visualDensity: VisualDensity.compact),
        segments: [
          for (final type in LessonCommentType.all)
            ButtonSegment(
              value: type,
              icon: Icon(DiscussionLabels.typeIcon(type), size: 16),
              label: Text(DiscussionLabels.type(context, type)),
            ),
        ],
        selected: {value},
        onSelectionChanged: (s) => onChanged(s.first),
        ),
      );
}

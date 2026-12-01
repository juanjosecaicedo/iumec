import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/lesson_discussion_provider.dart';
import '../../widgets/course_discussion/comment_composer.dart';
import '../../widgets/course_discussion/discussion_filter_chips.dart';
import '../../widgets/course_discussion/discussion_list.dart';

/// Questions, comments and suggestions of a lesson, answered by tutors and classmates.
class LessonDiscussionScreen extends StatelessWidget {
  final String lessonName;

  const LessonDiscussionScreen({super.key, required this.lessonName});

  static Future<void> open(
    BuildContext context, {
    required int lessonId,
    required String lessonName,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ChangeNotifierProvider<LessonDiscussionProvider>(
        create: (_) => sl<LessonDiscussionProvider>()..open(lessonId),
        child: LessonDiscussionScreen(lessonName: lessonName),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = context.watch<LessonDiscussionProvider>();
    final cs = Theme.of(context).colorScheme;
    final open = p.questionsOpen;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Preguntas y comentarios')),
            Text(
              lessonName,
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DiscussionFilterChips(selected: p.filter, onSelected: p.setFilter),
          if (open > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                context
                    .tr(
                      open == 1
                          ? '1 pregunta sin resolver'
                          : '{n} preguntas sin resolver',
                    )
                    .replaceAll('{n}', '$open'),
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
            ),
          const Expanded(child: DiscussionList()),
          const Divider(height: 1),
          const CommentComposer(),
        ],
      ),
    );
  }
}

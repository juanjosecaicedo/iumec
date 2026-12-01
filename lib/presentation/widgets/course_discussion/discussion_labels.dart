import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/lesson_comment.dart';

/// Shared texts for the lesson discussion.
class DiscussionLabels {
  const DiscussionLabels._();

  static String type(BuildContext context, String type) => switch (type) {
        LessonCommentType.question => context.tr('Pregunta'),
        LessonCommentType.suggestion => context.tr('Sugerencia'),
        _ => context.tr('Comentario'),
      };

  static String filter(BuildContext context, String? type) => switch (type) {
        LessonCommentType.question => context.tr('Preguntas'),
        LessonCommentType.comment => context.tr('Comentarios'),
        LessonCommentType.suggestion => context.tr('Sugerencias'),
        _ => context.tr('Todo'),
      };

  static IconData typeIcon(String type) => switch (type) {
        LessonCommentType.question => Icons.help_outline_rounded,
        LessonCommentType.suggestion => Icons.lightbulb_outline_rounded,
        _ => Icons.chat_bubble_outline_rounded,
      };

  static String hint(BuildContext context, String type, bool replying) {
    if (replying) return context.tr('Escribe tu respuesta…');
    return switch (type) {
      LessonCommentType.question => context.tr('¿Qué duda tienes sobre esta lección?'),
      LessonCommentType.suggestion => context.tr('¿Qué mejorarías de esta lección?'),
      _ => context.tr('Comparte lo que aprendiste…'),
    };
  }

  /// "now", "5 min", "3 h", "2 d" or the date.
  static String timeAgo(BuildContext context, DateTime? date) {
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return context.tr('ahora');
    if (diff.inHours < 1) return '${diff.inMinutes} min';
    if (diff.inDays < 1) return '${diff.inHours} h';
    if (diff.inDays < 7) return '${diff.inDays} d';
    return MaterialLocalizations.of(context).formatShortDate(date);
  }
}

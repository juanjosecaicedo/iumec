import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// Lesson detail link to its questions and comments.
class DiscussionEntryTile extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const DiscussionEntryTile({super.key, required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final subtitle = count == 0
        ? context.tr('Sé el primero en preguntar o comentar.')
        : context.tr('{n} publicaciones · pregunta tus dudas al tutor').replaceAll('{n}', '$count');
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: cs.surfaceContainer,
          foregroundColor: cs.onSurface,
          child: const Icon(Icons.forum_outlined),
        ),
        title: Text(context.tr('Preguntas y comentarios'), style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle, style: TextStyle(color: cs.onSurfaceVariant)),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

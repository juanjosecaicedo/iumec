import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/url_launcher_util.dart';
import '../../../domain/entities/course.dart';

class CourseLessonResourcesSection extends StatelessWidget {
  final List<CourseLessonResourceFile> resources;

  const CourseLessonResourcesSection({
    super.key,
    required this.resources,
  });

  String _formatSize(int bytes) {
    if (bytes <= 0) return '';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    if (resources.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${context.tr('Recursos y Documentos')} (${resources.length})',
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        for (final res in resources)
          Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
            ),
            child: ListTile(
              dense: true,
              leading: CircleAvatar(
                radius: 18,
                backgroundColor: cs.primaryContainer,
                foregroundColor: cs.primary,
                child: const Icon(Icons.description_outlined, size: 18),
              ),
              title: Text(
                res.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              subtitle: Text(
                [res.fileExtension.toUpperCase(), _formatSize(res.size)]
                    .where((s) => s.isNotEmpty)
                    .join(' • '),
                style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.open_in_new, size: 18),
                onPressed: () => openExternalUrl(res.url),
              ),
              onTap: () => openExternalUrl(res.url),
            ),
          ),
      ],
    );
  }
}

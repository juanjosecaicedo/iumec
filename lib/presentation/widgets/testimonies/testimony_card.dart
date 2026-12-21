import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/testimony.dart';
import 'testimony_church_label.dart';

class TestimonyCard extends StatelessWidget {
  final Testimony testimony;
  final VoidCallback onEncourage;

  const TestimonyCard({
    super.key,
    required this.testimony,
    required this.onEncourage,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final author = testimony.isAnonymous
        ? context.tr('Anónimo')
        : (testimony.authorName ?? context.tr('Miembro de la iglesia'));

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  testimony.isAnonymous
                      ? Icons.visibility_off_outlined
                      : Icons.person_outline,
                  size: 16,
                  color: cs.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(author,
                      style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                ),
                if (testimony.status != 'approved')
                  Text(
                    context.tr('En revisión'),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
              ],
            ),
            if (testimony.churchName != null) TestimonyChurchLabel(name: testimony.churchName!),
            const SizedBox(height: 8),
            Text(
              testimony.title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(testimony.content, style: const TextStyle(fontSize: 13.5)),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: onEncourage,
              style: OutlinedButton.styleFrom(
                foregroundColor: testimony.hasEncouraged
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurface,
                backgroundColor: testimony.hasEncouraged
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Colors.transparent,
              ),
              icon: Icon(
                  testimony.hasEncouraged ? Icons.favorite : Icons.favorite_border,
                  size: 16),
              label: Text(
                  '${context.tr('Gloria a Dios')} (${testimony.encouragementsCount})'),
            ),
          ],
        ),
      ),
    );
  }
}

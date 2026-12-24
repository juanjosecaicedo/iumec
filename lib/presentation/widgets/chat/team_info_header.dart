import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import 'chat_subject_icon.dart';

/// The team's name, what just happened and the leaders' main action.
class TeamInfoHeader extends StatelessWidget {
  final String name;
  final String? churchName;
  final int count;
  final String? notice;

  /// Null for whoever does not lead the team.
  final VoidCallback? onAdd;

  /// The group's photo (or icon); the icon when null.
  final Widget? photo;

  const TeamInfoHeader({
    super.key,
    required this.name,
    required this.churchName,
    required this.count,
    required this.notice,
    required this.onAdd,
    this.photo,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final people =
        '$count ${context.tr(count == 1 ? 'integrante' : 'integrantes')}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            photo ?? const ChatSubjectIcon(Icons.groups_outlined, size: 60),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 2),
                  Text(
                    [?churchName, people].join(' · '),
                    style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (notice != null)
          Semantics(
            liveRegion: true,
            child: Container(
              margin: const EdgeInsets.only(top: 18),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: cs.surfaceContainer,
                borderRadius: BorderRadius.circular(
                  LuminaFaithDesignSystem.radiusMd,
                ),
              ),
              child: Text(notice!, style: const TextStyle(fontSize: 14)),
            ),
          ),
        if (onAdd != null) ...[
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.person_add_alt_outlined),
            label: Text(context.tr('Agregar personas')),
          ),
        ],
      ],
    );
  }
}

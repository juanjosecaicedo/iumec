import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/l10n/app_strings.dart';

/// Shown instead of the composer when only members may comment.
class CommentsLockedFooter extends StatelessWidget {
  final VoidCallback onIdentify;

  const CommentsLockedFooter({super.key, required this.onIdentify});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: cs.surfaceContainer,
              child: Icon(LucideIcons.lock, size: 18, color: cs.onSurface),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('Solo miembros pueden comentar.'),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    context.tr('Identifícate con tu documento para participar.'),
                    style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: onIdentify,
          child: Text(context.tr('Identificarme')),
        ),
      ],
    );
  }
}

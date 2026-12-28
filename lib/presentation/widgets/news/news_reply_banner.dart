import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// "Respondiendo a Marta" above the text field, with a way out.
class NewsReplyBanner extends StatelessWidget {
  final String name;
  final VoidCallback onCancel;

  const NewsReplyBanner({super.key, required this.name, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ColoredBox(
      color: cs.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                context.tr('Respondiendo a {name}').replaceAll('{name}', name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LuminaFaithDesignSystem.interText(13, color: cs.onSurfaceVariant),
              ),
            ),
            IconButton(
              tooltip: context.tr('Cancelar'),
              onPressed: onCancel,
              color: cs.onSurfaceVariant,
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

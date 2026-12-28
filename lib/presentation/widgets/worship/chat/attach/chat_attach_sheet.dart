import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';

/// One choice of the attach sheet. [highlight] marks the new one (polls).
typedef ChatAttachChoice = ({IconData icon, String label, Object value, bool highlight});

/// The attach sheet: a row of square tiles with the icon over its name.
/// Returns the [ChatAttachChoice.value] picked.
Future<Object?> showChatAttachSheet(BuildContext context, List<ChatAttachChoice> choices) {
  return showModalBottomSheet<Object>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.9,
          physics: const NeverScrollableScrollPhysics(),
          children: [for (final c in choices) _ChatAttachTile(choice: c)],
        ),
      ),
    ),
  );
}

class _ChatAttachTile extends StatelessWidget {
  final ChatAttachChoice choice;

  const _ChatAttachTile({required this.choice});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hi = choice.highlight;
    return Material(
      color: hi ? cs.primaryContainer.withValues(alpha: 0.45) : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.of(context).pop(choice.value),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: hi ? cs.primaryContainer : cs.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(choice.icon, color: hi ? cs.primary : cs.onSurface),
            ),
            const SizedBox(height: 6),
            Text(
              context.tr(choice.label),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, fontWeight: hi ? FontWeight.w700 : FontWeight.w500, color: cs.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}

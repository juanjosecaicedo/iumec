import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_setlist_editor_provider.dart';

const _roots = [
  'C',
  'C#',
  'D',
  'Eb',
  'E',
  'F',
  'F#',
  'G',
  'Ab',
  'A',
  'Bb',
  'B',
];

/// Keys in the same mode as [current]: the API refuses major to minor.
List<String> keysSameMode(String current) => [
  for (final r in _roots) current.endsWith('m') ? '${r}m' : r,
];

Future<void> showPickKeySheet(
  BuildContext context,
  WorshipSetlistEditorProvider editor,
  int index,
) {
  final current = editor.items[index].key ?? 'C';
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('Tono para este servicio'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              context.tr(
                'Solo cambia este servicio; la canción en la biblioteca sigue igual.',
              ),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in keysSameMode(current))
                  ChoiceChip(
                    label: Text(k),
                    selected: k == current,
                    onSelected: (_) {
                      editor.setKey(index, k);
                      Navigator.of(sheet).pop();
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

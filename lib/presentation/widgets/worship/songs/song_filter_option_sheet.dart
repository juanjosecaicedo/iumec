import 'package:material_ui/material_ui.dart';
import 'song_filter_sheet_header.dart';

/// Bottom sheet with one option per row; [onSelected] gets the chosen value,
/// or null for "Quitar filtro". [options] maps value to (translated) label.
Future<void> showSongFilterOptionSheet(
  BuildContext context, {
  required String title,
  required Map<String, String> options,
  required String? selected,
  required ValueChanged<String?> onSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) {
      void pick(String? v) {
        Navigator.of(sheet).pop();
        onSelected(v);
      }

      final cs = Theme.of(sheet).colorScheme;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheet).height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
                child: SongFilterSheetHeader(
                  title: title,
                  onClear: selected == null ? null : () => pick(null),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final e in options.entries)
                      ListTile(
                        title: Text(e.value),
                        selected: e.key == selected,
                        selectedColor: cs.onPrimaryContainer,
                        trailing: e.key == selected
                            ? const Icon(Icons.check)
                            : null,
                        onTap: () => pick(e.key),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

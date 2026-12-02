import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/worship_song.dart';
import '../song_form_controller.dart';
import 'song_part_tile.dart';
import 'song_structure_available.dart';

/// The order the song is played in. A repeated part uses ×2 instead of a
/// second copy; drag to reorder, swipe to remove.
class SongStructureTab extends StatefulWidget {
  final SongFormController form;
  final VoidCallback onChanged;

  const SongStructureTab({
    super.key,
    required this.form,
    required this.onChanged,
  });

  @override
  State<SongStructureTab> createState() => _SongStructureTabState();
}

class _SongStructureTabState extends State<SongStructureTab> {
  List<WorshipSongPart> get _parts => widget.form.parts;

  void _update(VoidCallback change) {
    setState(change);
    widget.onChanged();
  }

  void _reorder(int from, int to) => _update(() {
    final part = _parts.removeAt(from);
    _parts.insert(to > from ? to - 1 : to, part);
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            context.tr(
              'Arrastra para reordenar. Usa ×2 en vez de repetir la parte. Desliza para quitar.',
            ),
            style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
          ),
        ),
        Expanded(
          child: _parts.isEmpty
              ? Center(
                  child: Text(
                    context.tr('Añade partes desde las secciones disponibles.'),
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _parts.length,
                  buildDefaultDragHandles: false,
                  onReorder: _reorder,
                  itemBuilder: (_, i) => SongPartTile(
                    key: ObjectKey(_parts[i]),
                    index: i,
                    part: _parts[i],
                    onRepeat: (v) =>
                        _update(() => _parts[i] = _parts[i].withRepeat(v)),
                    onRemove: () => _update(() => _parts.removeAt(i)),
                  ),
                ),
        ),
        SongStructureAvailable(
          names: widget.form.sectionNames,
          onAdd: (name) =>
              _update(() => _parts.add(WorshipSongPart(name: name))),
        ),
      ],
    );
  }
}

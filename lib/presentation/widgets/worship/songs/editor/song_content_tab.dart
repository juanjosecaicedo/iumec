import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../song_form_controller.dart';
import 'song_chord_bar.dart';
import 'song_section_card.dart';
import 'song_section_fields.dart';

/// One box per section; the chord bar inserts chords where the cursor is.
class SongContentTab extends StatefulWidget {
  final SongFormController form;
  final VoidCallback onChanged;

  const SongContentTab({
    super.key,
    required this.form,
    required this.onChanged,
  });

  @override
  State<SongContentTab> createState() => _SongContentTabState();
}

class _SongContentTabState extends State<SongContentTab> {
  TextEditingController? _active;

  void _insert(String chord) {
    final c = _active ?? widget.form.sections.last.body;
    final text = c.text;
    final sel = c.selection.isValid
        ? c.selection
        : TextSelection.collapsed(offset: text.length);
    final next = text.replaceRange(sel.start, sel.end, '[$chord]');
    c.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: sel.start + chord.length + 2),
    );
  }

  void _add() {
    setState(() => widget.form.sections.add(SongSectionFields()));
    widget.onChanged();
  }

  void _remove(SongSectionFields s) {
    if (_active == s.body) _active = null;
    setState(() => widget.form.sections.remove(s));
    s.dispose();
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final sections = widget.form.sections;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Text(
                context.tr(
                  'Escribe la letra y pon cada acorde entre [ ] justo antes de la sílaba.',
                ),
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              for (final s in sections)
                SongSectionCard(
                  key: ObjectKey(s),
                  fields: s,
                  onFocus: () => _active = s.body,
                  onRemove: sections.length > 1 ? () => _remove(s) : null,
                ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _add,
                icon: const Icon(Icons.add),
                label: Text(context.tr('Añadir sección')),
              ),
            ],
          ),
        ),
        SongChordBar(songKey: widget.form.songKey, onInsert: _insert),
      ],
    );
  }
}

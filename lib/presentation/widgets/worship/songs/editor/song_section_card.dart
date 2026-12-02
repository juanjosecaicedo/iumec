import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../design_system.dart';
import 'song_section_fields.dart';

/// A section of the editor: its name, the team's note and the lyrics with
/// chords in brackets.
class SongSectionCard extends StatelessWidget {
  final SongSectionFields fields;
  final VoidCallback onFocus;
  final VoidCallback? onRemove;

  /// Another section has the same name: outline it in red.
  final bool duplicate;

  const SongSectionCard({
    super.key,
    required this.fields,
    required this.onFocus,
    this.onRemove,
    this.duplicate = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
      decoration: BoxDecoration(
        color: cs.surface,
        border: duplicate
            ? Border.all(color: cs.error, width: 1.5)
            : Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: fields.name,
                  maxLength: 50,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    hintText: context.tr('Nombre (ej. Verso 1)'),
                    errorText: duplicate
                        ? context.tr('Ya hay otra sección con este nombre.')
                        : null,
                    border: InputBorder.none,
                    counterText: '',
                  ),
                ),
              ),
              if (onRemove != null)
                IconButton(
                  tooltip: context.tr('Quitar sección'),
                  onPressed: onRemove,
                  icon: Icon(Icons.delete_outline, color: cs.error),
                ),
            ],
          ),
          TextField(
            controller: fields.note,
            maxLength: 500,
            style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.edit_note, size: 18),
              hintText: context.tr('Nota para el equipo (opcional)'),
              counterText: '',
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextField(
              controller: fields.body,
              minLines: 3,
              maxLines: null,
              onTap: onFocus,
              style: const TextStyle(fontFamily: 'monospace', height: 1.6),
              decoration: InputDecoration(
                hintText: '[G]Sublime [C]gracia [G]del Señor',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

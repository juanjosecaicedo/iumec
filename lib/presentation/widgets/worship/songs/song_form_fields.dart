import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'song_form_controller.dart';
import 'song_form_more_fields.dart';

const songFormKeys = [
  'C',
  'C#',
  'Db',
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

/// Title, artist and key of the song form (the rest is in the next widget).
class SongFormFields extends StatelessWidget {
  final SongFormController form;
  final VoidCallback onChanged;

  const SongFormFields({
    super.key,
    required this.form,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: form.title,
          decoration: InputDecoration(labelText: context.tr('Título')),
          validator: (v) =>
              (v ?? '').trim().isEmpty ? context.tr('Escribe el título') : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: form.artist,
          decoration: InputDecoration(labelText: context.tr('Artista')),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: form.key,
                decoration: InputDecoration(labelText: context.tr('Tonalidad')),
                items: [
                  for (final k in {...songFormKeys, form.key})
                    DropdownMenuItem(value: k, child: Text(k)),
                ],
                onChanged: (v) {
                  form.key = v ?? form.key;
                  onChanged();
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('Tono menor')),
                value: form.minor,
                onChanged: (v) {
                  form.minor = v;
                  onChanged();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SongFormMoreFields(form: form, onChanged: onChanged),
      ],
    );
  }
}

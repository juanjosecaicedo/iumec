import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'song_form_controller.dart';

/// Tempo, time signature, themes, description and visibility.
class SongFormMoreFields extends StatelessWidget {
  final SongFormController form;
  final VoidCallback onChanged;

  const SongFormMoreFields({
    super.key,
    required this.form,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: form.tempo,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: context.tr('Tempo (bpm)'),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: form.meter,
                decoration: InputDecoration(
                  labelText: context.tr('Compás'),
                  hintText: '4/4',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: form.themes,
          decoration: InputDecoration(
            labelText: context.tr('Temas'),
            helperText: context.tr('Separados por coma, máximo 4'),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: form.description,
          minLines: 2,
          maxLines: 6,
          maxLength: 5000,
          decoration: InputDecoration(
            labelText: context.tr('Descripción'),
            helperText: context.tr(
              'La ve todo el equipo encima de la primera sección',
            ),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.tr('Compartir con otras iglesias')),
          value: form.shared,
          onChanged: (v) {
            form.shared = v;
            onChanged();
          },
        ),
      ],
    );
  }
}

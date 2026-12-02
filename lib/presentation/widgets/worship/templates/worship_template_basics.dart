import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Name, default plan title and notes of a template.
class WorshipTemplateBasics extends StatelessWidget {
  final TextEditingController name;
  final TextEditingController title;
  final TextEditingController notes;
  final String? nameError;

  const WorshipTemplateBasics({
    super.key,
    required this.name,
    required this.title,
    required this.notes,
    this.nameError,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: name,
          maxLength: 100,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: context.tr('Nombre'),
            errorText: nameError == null ? null : context.tr(nameError!),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: title,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: context.tr('Título por defecto'),
            helperText: context.tr('Título de las programaciones creadas.'),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: notes,
          minLines: 2,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: context.tr('Notas')),
        ),
      ],
    );
  }
}

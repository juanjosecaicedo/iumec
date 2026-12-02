import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_template.dart';
import '../../../providers/worship_template_form_provider.dart';
import '../organize/worship_sheet_frame.dart';
import 'worship_sheet_submit.dart';

/// Adds a moment, or edits the one at [index].
Future<void> editWorshipMoment(BuildContext context, {int? index}) {
  final p = context.read<WorshipTemplateFormProvider>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _Form(
      moment: index == null ? null : p.moments[index],
      onSave: (m) => p.saveMoment(index, m),
    ),
  );
}

class _Form extends StatefulWidget {
  final WorshipTemplateMoment? moment;
  final void Function(WorshipTemplateMoment) onSave;
  const _Form({this.moment, required this.onSave});

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final _title = TextEditingController(text: widget.moment?.title);
  late final _desc = TextEditingController(text: widget.moment?.description);
  late final _min = TextEditingController(
    text: widget.moment?.durationMinutes?.toString(),
  );
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _min.dispose();
    super.dispose();
  }

  void _save() {
    final minutes = int.tryParse(_min.text.trim());
    if (_title.text.trim().isEmpty) {
      return setState(() => _error = 'Escribe el título del momento.');
    }
    if (_min.text.trim().isNotEmpty &&
        (minutes == null || minutes < 1 || minutes > 600)) {
      return setState(() => _error = 'Los minutos van de 1 a 600.');
    }
    widget.onSave(
      WorshipTemplateMoment(
        title: _title.text.trim(),
        description: _desc.text.trim().isEmpty ? null : _desc.text.trim(),
        durationMinutes: minutes,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => WorshipSheetFrame(
    title: widget.moment == null ? 'Nuevo momento' : 'Editar momento',
    child: SingleChildScrollView(
      child: Column(
        children: [
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: context.tr('Título')),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _desc,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: context.tr('Descripción')),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _min,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: context.tr('Minutos')),
          ),
          WorshipSheetSubmit(label: 'Guardar', error: _error, onPressed: _save),
        ],
      ),
    ),
  );
}

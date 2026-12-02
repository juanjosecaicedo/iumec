import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_position.dart';
import 'worship_form_error.dart';
import 'worship_section_field.dart';
import 'worship_sheet_frame.dart';

/// Create or edit a position. [onSave] returns an error text, or null when saved.
Future<void> showWorshipPositionForm(
  BuildContext context, {
  WorshipPosition? position,
  List<String> sections = const [],
  required Future<String?> Function(String name, bool leads, String? section)
  onSave,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _Form(position: position, sections: sections, onSave: onSave),
);

class _Form extends StatefulWidget {
  final WorshipPosition? position;
  final List<String> sections;
  final Future<String?> Function(String, bool, String?) onSave;
  const _Form({this.position, this.sections = const [], required this.onSave});

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final _name = TextEditingController(text: widget.position?.name);
  late final _section = TextEditingController(text: widget.position?.groupName);
  late bool _leads = widget.position?.leadsWorship ?? false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _section.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      return setState(() => _error = 'Escribe el nombre de la posición.');
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.onSave(
      name,
      _leads,
      _section.text.trim().isEmpty ? null : _section.text.trim(),
    );
    if (!mounted) return;
    if (error == null) return Navigator.pop(context);
    setState(() {
      _saving = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return WorshipSheetFrame(
      title: widget.position == null ? 'Nueva posición' : 'Editar posición',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: context.tr('Nombre')),
            ),
            WorshipSectionField(
              controller: _section,
              sections: widget.sections,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _leads,
              onChanged: (v) => setState(() => _leads = v),
              title: Text(context.tr('Dirige la alabanza')),
            ),
            if (_error != null) WorshipFormError(_error!),
            WorshipFormSaveButton(onPressed: _saving ? null : _save),
          ],
        ),
      ),
    );
  }
}

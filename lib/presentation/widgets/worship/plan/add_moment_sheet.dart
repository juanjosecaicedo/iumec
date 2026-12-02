import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_setlist_editor_provider.dart';
import 'moment_fields.dart';

/// "Agregar momento"; with [editIndex] it edits that moment, pre-filled.
Future<void> showAddMomentSheet(
  BuildContext context,
  WorshipSetlistEditorProvider editor, {
  int? editIndex,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) => _MomentForm(editor: editor, editIndex: editIndex),
);

class _MomentForm extends StatefulWidget {
  final WorshipSetlistEditorProvider editor;
  final int? editIndex;
  const _MomentForm({required this.editor, this.editIndex});

  @override
  State<_MomentForm> createState() => _MomentFormState();
}

class _MomentFormState extends State<_MomentForm> {
  late final _item = widget.editIndex == null
      ? null
      : widget.editor.items[widget.editIndex!];
  late final _title = TextEditingController(text: _item?.title);
  late final _description = TextEditingController(text: _item?.description);
  late final _minutes = TextEditingController(
    text: _item?.durationMinutes?.toString(),
  );
  late int? _lead = _item?.leadMemberId;
  bool _missingTitle = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _minutes.dispose();
    super.dispose();
  }

  void _save() {
    if (_title.text.trim().isEmpty) {
      setState(() => _missingTitle = true);
      return;
    }
    widget.editor.saveMoment(
      widget.editIndex,
      _title.text,
      description: _description.text,
      minutes: int.tryParse(_minutes.text.trim()),
      leadMemberId: _lead,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      16,
      16,
      16,
      16 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr(_item == null ? 'Agregar momento' : 'Editar momento'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          MomentFields(
            title: _title,
            description: _description,
            minutes: _minutes,
            missingTitle: _missingTitle,
            people: widget.editor.leadChoices,
            lead: _lead,
            onLead: (v) => setState(() => _lead = v),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _save,
            child: Text(context.tr(_item == null ? 'Agregar' : 'Guardar')),
          ),
        ],
      ),
    ),
  );
}

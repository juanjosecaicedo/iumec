import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_position.dart';
import '../../../../domain/entities/worship_template.dart';
import '../../../providers/worship_template_form_provider.dart';
import '../organize/worship_sheet_frame.dart';
import 'worship_sheet_submit.dart';

Future<void> addWorshipSlot(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _Form(provider: context.read<WorshipTemplateFormProvider>()),
);

class _Form extends StatefulWidget {
  final WorshipTemplateFormProvider provider;
  const _Form({required this.provider});

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  WorshipPosition? _position;
  int? _person;

  List<(String, WorshipTemplateSlot)> _people(WorshipPosition p) => [
    for (final g in widget.provider.groups)
      for (final m in g.members)
        (
          '${m.fullName} · ${g.name}',
          WorshipTemplateSlot(
            positionId: p.id,
            positionName: p.name,
            memberId: m.memberId,
            fullName: m.fullName,
            teamId: g.id,
          ),
        ),
  ];

  void _save() {
    final p = _position;
    if (p == null) return;
    final slot = _person == null
        ? WorshipTemplateSlot(positionId: p.id, positionName: p.name)
        : _people(p)[_person!].$2;
    widget.provider.addSlot(slot);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = _position;
    return WorshipSheetFrame(
      title: 'Nuevo puesto',
      child: SingleChildScrollView(
        child: Column(
          children: [
            DropdownButtonFormField<WorshipPosition>(
              initialValue: p,
              decoration: InputDecoration(labelText: context.tr('Posición')),
              items: [
                for (final item in widget.provider.positions)
                  DropdownMenuItem(value: item, child: Text(item.name)),
              ],
              onChanged: (v) => setState(() {
                _position = v;
                _person = null;
              }),
            ),
            const SizedBox(height: 12),
            if (p != null)
              DropdownButtonFormField<int?>(
                key: ValueKey(p.id),
                initialValue: _person,
                isExpanded: true,
                decoration: InputDecoration(labelText: context.tr('Persona')),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(context.tr('Sin persona')),
                  ),
                  for (final (i, s) in _people(p).indexed)
                    DropdownMenuItem(value: i, child: Text(s.$1)),
                ],
                onChanged: (v) => setState(() => _person = v),
              ),
            WorshipSheetSubmit(
              label: 'Agregar',
              onPressed: p == null ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}

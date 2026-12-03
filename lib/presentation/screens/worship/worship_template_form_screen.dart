import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/worship_template.dart';
import '../../providers/worship_template_form_provider.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/common/worship_section_label.dart';
import '../../widgets/worship/organize/worship_confirm_dialog.dart';
import '../../widgets/worship/templates/worship_template_basics.dart';
import '../../widgets/worship/templates/worship_template_moments_editor.dart';
import '../../widgets/worship/templates/worship_template_slots_editor.dart';

/// Creates a template, or edits [template].
class WorshipTemplateFormScreen extends StatefulWidget {
  final WorshipTemplate? template;
  const WorshipTemplateFormScreen({super.key, this.template});

  @override
  State<WorshipTemplateFormScreen> createState() => _State();
}

class _State extends State<WorshipTemplateFormScreen> {
  late final _name = TextEditingController(text: widget.template?.name);
  late final _title = TextEditingController(text: widget.template?.planTitle);
  late final _notes = TextEditingController(text: widget.template?.notes);

  @override
  void initState() {
    super.initState();
    final p = context.read<WorshipTemplateFormProvider>()
      ..start(widget.template);
    p.loadOptions();
  }

  @override
  void dispose() {
    _name.dispose();
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final p = context.read<WorshipTemplateFormProvider>();
    final saved = await p.save(
      name: _name.text,
      planTitle: _title.text,
      notes: _notes.text,
    );
    if (!mounted) return;
    if (saved != null) return Navigator.pop(context, true);
    showWorshipMessage(context, p.error);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipTemplateFormProvider>();
    final isNew = widget.template == null;
    return WorshipScaffold(
      maxWidth: WorshipWidths.form,
      appBar: AppBar(
        title: Text(context.tr(isNew ? 'Nueva plantilla' : 'Editar plantilla')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WorshipTemplateBasics(
            name: _name,
            title: _title,
            notes: _notes,
            nameError: p.nameError,
          ),
          const WorshipSectionLabel('Momentos'),
          const WorshipTemplateMomentsEditor(),
          const WorshipSectionLabel('Puestos'),
          const WorshipTemplateSlotsEditor(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: p.saving ? null : _save,
              child: Text(context.tr('Guardar')),
            ),
          ),
        ),
      ),
    );
  }
}

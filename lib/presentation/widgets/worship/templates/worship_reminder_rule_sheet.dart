import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/worship_reminder_rule.dart';
import '../../../../domain/entities/worship_template.dart';
import '../organize/worship_sheet_frame.dart';
import 'worship_reminder_rule_fields.dart';
import 'worship_sheet_submit.dart';

/// Create or edit a rule. [onSave] returns an error text, or null when saved.
Future<void> showWorshipReminderRuleSheet(
  BuildContext context, {
  WorshipReminderRule? rule,
  required List<WorshipTemplate> templates,
  required Future<String?> Function(WorshipReminderRule) onSave,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _Form(rule: rule, templates: templates, onSave: onSave),
);

class _Form extends StatefulWidget {
  final WorshipReminderRule? rule;
  final List<WorshipTemplate> templates;
  final Future<String?> Function(WorshipReminderRule) onSave;
  const _Form({this.rule, required this.templates, required this.onSave});

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late int _days = widget.rule?.daysBefore ?? 1;
  late TimeOfDay _time = TimeOfDay(
    hour: widget.rule?.hour ?? 18,
    minute: widget.rule?.minute ?? 0,
  );
  late var _audience = widget.rule?.audience ?? WorshipReminderAudience.pending;
  late int? _templateId =
      widget.templates.any((t) => t.id == widget.rule?.templateId)
      ? widget.rule?.templateId
      : null;
  bool _saving = false;
  String? _error;

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _time);
    if (t != null) setState(() => _time = t);
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.onSave(
      WorshipReminderRule(
        id: widget.rule?.id ?? 0,
        templateId: _templateId,
        daysBefore: _days,
        hour: _time.hour,
        minute: _time.minute,
        audience: _audience,
      ),
    );
    if (!mounted) return;
    if (error == null) return Navigator.pop(context);
    setState(() {
      _saving = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) => WorshipSheetFrame(
    title: widget.rule == null ? 'Nueva regla' : 'Editar regla',
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WorshipReminderRuleFields(
            days: _days,
            time: _time,
            audience: _audience,
            templateId: _templateId,
            templates: widget.templates,
            onDaysChanged: (d) => setState(() => _days = d),
            onPickTime: _pickTime,
            onAudienceChanged: (a) => setState(() => _audience = a),
            onTemplateChanged: (v) => setState(() => _templateId = v),
          ),
          WorshipSheetSubmit(
            label: 'Guardar',
            error: _error,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    ),
  );
}

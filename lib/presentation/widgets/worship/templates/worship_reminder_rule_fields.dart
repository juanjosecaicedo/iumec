import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_reminder_rule.dart';
import '../../../../domain/entities/worship_template.dart';
import 'worship_reminder_days_stepper.dart';
import 'worship_template_text.dart';

/// Form inputs of the reminder rule bottom sheet.
class WorshipReminderRuleFields extends StatelessWidget {
  final int days;
  final TimeOfDay time;
  final WorshipReminderAudience audience;
  final int? templateId;
  final List<WorshipTemplate> templates;
  final ValueChanged<int> onDaysChanged;
  final VoidCallback onPickTime;
  final ValueChanged<WorshipReminderAudience> onAudienceChanged;
  final ValueChanged<int?> onTemplateChanged;

  const WorshipReminderRuleFields({
    super.key,
    required this.days,
    required this.time,
    required this.audience,
    required this.templateId,
    required this.templates,
    required this.onDaysChanged,
    required this.onPickTime,
    required this.onAudienceChanged,
    required this.onTemplateChanged,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      WorshipReminderDaysStepper(days: days, onChanged: onDaysChanged),
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(context.tr('Hora')),
        trailing: Text(time.format(context)),
        onTap: onPickTime,
      ),
      SegmentedButton<WorshipReminderAudience>(
        segments: [
          for (final a in WorshipReminderAudience.values)
            ButtonSegment(
              value: a,
              label: Text(
                worshipReminderAudience(context, a),
                textAlign: TextAlign.center,
              ),
            ),
        ],
        selected: {audience},
        showSelectedIcon: false,
        onSelectionChanged: (s) => onAudienceChanged(s.first),
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<int?>(
        initialValue: templateId,
        isExpanded: true,
        decoration: InputDecoration(labelText: context.tr('Plantilla')),
        items: [
          DropdownMenuItem(
            value: null,
            child: Text(context.tr('Todas las programaciones')),
          ),
          for (final t in templates)
            DropdownMenuItem(value: t.id, child: Text(t.name)),
        ],
        onChanged: onTemplateChanged,
      ),
    ],
  );
}

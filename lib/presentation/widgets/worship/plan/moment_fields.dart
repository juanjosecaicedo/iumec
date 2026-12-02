import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_plan_assignment.dart';
import 'moment_lead_field.dart';

/// The inputs of the moment sheet: title, notes, minutes and who takes it.
class MomentFields extends StatelessWidget {
  final TextEditingController title;
  final TextEditingController description;
  final TextEditingController minutes;
  final bool missingTitle;
  final List<WorshipPlanAssignment> people;
  final int? lead;
  final ValueChanged<int?> onLead;

  const MomentFields({
    super.key,
    required this.title,
    required this.description,
    required this.minutes,
    required this.missingTitle,
    required this.people,
    required this.lead,
    required this.onLead,
  });

  @override
  Widget build(BuildContext context) => Column(
    children: [
      TextField(
        controller: title,
        decoration: InputDecoration(
          labelText: context.tr('Título'),
          errorText: missingTitle
              ? context.tr('El título es obligatorio')
              : null,
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: description,
        decoration: InputDecoration(
          labelText: context.tr('Descripción (opcional)'),
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: minutes,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: context.tr('Minutos (opcional)'),
        ),
      ),
      const SizedBox(height: 12),
      MomentLeadField(people: people, value: lead, onChanged: onLead),
    ],
  );
}

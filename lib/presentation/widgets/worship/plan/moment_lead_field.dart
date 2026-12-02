import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_plan_assignment.dart';

/// Who takes the moment, among the people scheduled who have not declined.
class MomentLeadField extends StatelessWidget {
  final List<WorshipPlanAssignment> people;
  final int? value;
  final ValueChanged<int?> onChanged;

  const MomentLeadField({
    super.key,
    required this.people,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<int?>(
    initialValue: people.any((p) => p.memberId == value) ? value : null,
    isExpanded: true,
    decoration: InputDecoration(labelText: context.tr('Quién lo lleva')),
    items: [
      DropdownMenuItem<int?>(
        value: null,
        child: Text(context.tr('Nadie en particular')),
      ),
      for (final p in people)
        DropdownMenuItem<int?>(
          value: p.memberId,
          child: Text(p.fullName, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: onChanged,
  );
}

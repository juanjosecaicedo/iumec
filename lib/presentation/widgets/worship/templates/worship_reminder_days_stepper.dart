import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'worship_template_text.dart';

/// Days before the service, from 0 to 30.
class WorshipReminderDaysStepper extends StatelessWidget {
  final int days;
  final ValueChanged<int> onChanged;

  const WorshipReminderDaysStepper({
    super.key,
    required this.days,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          worshipReminderDays(context, days),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      IconButton.outlined(
        tooltip: context.tr('Un día menos'),
        icon: const Icon(Icons.remove),
        onPressed: days > 0 ? () => onChanged(days - 1) : null,
      ),
      IconButton.outlined(
        tooltip: context.tr('Un día más'),
        icon: const Icon(Icons.add),
        onPressed: days < 30 ? () => onChanged(days + 1) : null,
      ),
    ],
  );
}

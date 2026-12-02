import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/worship_chat_time.dart';

class WorshipChatDaySeparator extends StatelessWidget {
  final DateTime day;
  const WorshipChatDaySeparator(this.day, {super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = worshipChatDayLabel(
      day,
      DateTime.now(),
      Localizations.localeOf(context).toString(),
      today: context.tr('Hoy'),
      yesterday: context.tr('Ayer'),
    );
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: cs.surfaceContainer,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
        ),
      ),
    );
  }
}

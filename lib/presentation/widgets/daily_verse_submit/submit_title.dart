import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/daily_verse_dates.dart';
import '../../providers/daily_verse_submit_provider.dart';

/// "Subir versículo" and, below it, the date and the deadline.
class SubmitTitle extends StatelessWidget {
  const SubmitTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.read<DailyVerseSubmitProvider>();
    final day = DailyVerseDates.day(p.assignment.assignedDate, english: AppStrings.of(context).isEnglish);
    final english = AppStrings.of(context).isEnglish;
    final deadline = DailyVerseDates.deadline(p.assignment.uploadDeadlineAt, english: english);
    // The deadline matters more than the church, and there is room for one.
    final detail = deadline.isEmpty ? p.assignment.churchName : '${context.tr('Súbelo antes del')} $deadline';
    final line = [day, detail].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.tr('Subir versículo'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      Text(line, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
    ]);
  }
}

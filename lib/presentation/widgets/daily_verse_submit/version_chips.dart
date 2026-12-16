import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_submit_provider.dart';
import 'field_issue_text.dart';

/// The Bible versions the system allows, one selected.
class VersionChips extends StatelessWidget {
  const VersionChips({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DailyVerseSubmitProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('Versión de la Biblia'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final v in p.config.bibleVersions)
              ChoiceChip(
                label: Text(v),
                selected: p.draft.version == v,
                showCheckmark: false,
                onSelected: (_) => p.update(p.draft.copyWith(version: v)),
              ),
          ],
        ),
        FieldIssueText(issue: p.issues['bible_version']),
      ],
    );
  }
}

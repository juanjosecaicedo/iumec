import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_submit_provider.dart';
import 'field_issue_text.dart';
import 'section_card.dart';

/// The recording guidelines from the settings and the confirmation the
/// server requires.
class GuidelinesCard extends StatelessWidget {
  const GuidelinesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = context.watch<DailyVerseSubmitProvider>();
    return SectionCard(
      title: context.tr('Pautas para tu grabación'),
      children: [
        for (final line in p.config.guidelines)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.only(top: 8, right: 10),
                child: Container(width: 5, height: 5, decoration: BoxDecoration(color: cs.onSurfaceVariant, shape: BoxShape.circle)),
              ),
              Expanded(child: Text(line, style: TextStyle(fontSize: 14, height: 1.45, color: cs.onSurfaceVariant))),
            ]),
          ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: p.draft.guidelinesConfirmed,
          onChanged: (v) => p.update(p.draft.copyWith(guidelinesConfirmed: v ?? false)),
          title: Text(context.tr('Confirmo que leí y cumplo las pautas'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        ),
        FieldIssueText(issue: p.issues['guidelines_confirmed']),
      ],
    );
  }
}

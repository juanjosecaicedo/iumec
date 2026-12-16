import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/daily_verse_submit_provider.dart';
import '../daily_verse/submit/summary_editor_section.dart';
import 'field_issue_text.dart';
import 'guidelines_card.dart';
import 'send_summary_card.dart';

/// Step 3 · Optional reflection, guidelines and what will be sent.
class SendStep extends StatelessWidget {
  const SendStep({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = context.watch<DailyVerseSubmitProvider>();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SummaryEditorSection(controller: p.summary, maxLength: p.config.summaryMaxLength),
          FieldIssueText(issue: p.issues['summary_html']),
        ]),
      ),
      const SizedBox(height: 16),
      const GuidelinesCard(),
      const SizedBox(height: 16),
      const SendSummaryCard(),
      if (p.error != null) ...[
        const SizedBox(height: 12),
        Text(p.error!, style: TextStyle(color: cs.error)),
      ],
    ]);
  }
}

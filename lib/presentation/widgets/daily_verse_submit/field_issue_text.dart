import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/daily_verse_draft_validator.dart';

/// Translates a form error and fills in the values it mentions.
String issueText(BuildContext context, DailyVerseIssue issue) {
  var text = context.tr(issue.message);
  issue.params.forEach((k, v) => text = text.replaceAll('{$k}', v));
  return text;
}

/// A form error under its field, read out by screen readers.
class FieldIssueText extends StatelessWidget {
  final DailyVerseIssue? issue;
  final TextAlign align;

  const FieldIssueText({super.key, required this.issue, this.align = TextAlign.start});

  @override
  Widget build(BuildContext context) {
    if (issue == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          issueText(context, issue!),
          textAlign: align,
          style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.error),
        ),
      ),
    );
  }
}

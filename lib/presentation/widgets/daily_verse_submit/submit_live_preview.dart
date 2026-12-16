import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/daily_verse_submit_provider.dart';
import 'submit_texts.dart';
import 'verse_card_preview.dart';
import 'verse_story_preview.dart';

/// The card and the story, kept up to date while the member types.
class SubmitLivePreview extends StatelessWidget {
  const SubmitLivePreview({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DailyVerseSubmitProvider>();
    final reference = submitReference(p);
    final byline = submitByline(p);
    return Column(children: [
      VerseCardPreview(draft: p.draft, reference: reference, byline: byline),
      const SizedBox(height: 16),
      VerseStoryPreview(draft: p.draft, reference: reference, byline: byline, width: 210),
    ]);
  }
}

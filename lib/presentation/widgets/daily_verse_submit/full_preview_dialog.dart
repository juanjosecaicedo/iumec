import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_submit_provider.dart';
import 'submit_texts.dart';
import 'verse_card_preview.dart';
import 'verse_story_preview.dart';

/// The card and the story together, as the members will see them.
Future<void> showFullPreviewDialog(BuildContext context, DailyVerseSubmitProvider p) {
  return showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(context.tr('Vista previa')),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            VerseCardPreview(draft: p.draft, reference: submitReference(p), byline: submitByline(p)),
            const SizedBox(height: 16),
            VerseStoryPreview(draft: p.draft, reference: submitReference(p), byline: submitByline(p), width: 200),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialog).pop(), child: Text(context.tr('Cerrar'))),
      ],
    ),
  );
}

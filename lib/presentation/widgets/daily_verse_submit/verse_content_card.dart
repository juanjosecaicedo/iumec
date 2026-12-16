import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_submit_provider.dart';
import 'book_picker_field.dart';
import 'field_issue_text.dart';
import 'section_card.dart';
import 'version_chips.dart';

/// Step 1 · The verse's text and reference.
class VerseContentCard extends StatefulWidget {
  const VerseContentCard({super.key});

  @override
  State<VerseContentCard> createState() => _VerseContentCardState();
}

class _VerseContentCardState extends State<VerseContentCard> {
  late final DailyVerseSubmitProvider _p = context.read<DailyVerseSubmitProvider>();
  late final _text = TextEditingController(text: _p.draft.verseText);
  late final _chapter = TextEditingController(text: _p.draft.chapter);
  late final _verses = TextEditingController(text: _p.draft.verses);

  @override
  void dispose() {
    _text.dispose();
    _chapter.dispose();
    _verses.dispose();
    super.dispose();
  }

  InputDecoration _field(BuildContext context, String label, String key, {String? hint}) => InputDecoration(
        labelText: context.tr(label),
        hintText: hint,
        errorText: _p.issues[key] == null ? null : issueText(context, _p.issues[key]!),
      );

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DailyVerseSubmitProvider>();
    return SectionCard(
      title: context.tr('Contenido del versículo'),
      children: [
        TextField(
          controller: _text,
          minLines: 3,
          maxLines: 6,
          maxLength: p.config.maxLength,
          maxLengthEnforcement: MaxLengthEnforcement.none,
          textCapitalization: TextCapitalization.sentences,
          decoration: _field(context, 'Texto del versículo', 'verse_text'),
          onChanged: (v) => p.update(p.draft.copyWith(verseText: v)),
        ),
        const SizedBox(height: 10),
        const BookPickerField(),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: TextField(
              controller: _chapter,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
              decoration: _field(context, 'Capítulo', 'reference_chapter'),
              onChanged: (v) => p.update(p.draft.copyWith(chapter: v)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _verses,
              inputFormatters: [LengthLimitingTextInputFormatter(50)],
              decoration: _field(context, 'Versículos', 'reference_verses', hint: '1-3'),
              onChanged: (v) => p.update(p.draft.copyWith(verses: v)),
            ),
          ),
        ]),
        const SizedBox(height: 14),
        const VersionChips(),
      ],
    );
  }
}

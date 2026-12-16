import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_submit_provider.dart';
import 'book_picker_sheet.dart';
import 'field_issue_text.dart';

/// The Bible book, chosen from the books the system offers.
class BookPickerField extends StatelessWidget {
  const BookPickerField({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DailyVerseSubmitProvider>();
    final books = p.config.bibleBooks;
    final label = books.where((b) => b.value == p.draft.book).map((b) => b.label).firstOrNull ?? p.draft.book;
    final issue = p.issues['reference_book'];
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final picked = await showBookPickerSheet(context, books, selected: p.draft.book);
        if (picked != null) p.update(p.draft.copyWith(book: picked));
      },
      child: InputDecorator(
        isEmpty: label.isEmpty,
        decoration: InputDecoration(
          labelText: context.tr('Libro'),
          errorText: issue == null ? null : issueText(context, issue),
          suffixIcon: const Icon(Icons.expand_more),
        ),
        child: Text(label),
      ),
    );
  }
}

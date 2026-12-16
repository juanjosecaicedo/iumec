import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_verse_my_assignment.dart';

/// A searchable list of the Bible's books. Returns the chosen book's value.
Future<String?> showBookPickerSheet(BuildContext context, List<BibleBookOption> books, {String? selected}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => FractionallySizedBox(heightFactor: 0.85, child: _BookList(books: books, selected: selected)),
  );
}

class _BookList extends StatefulWidget {
  final List<BibleBookOption> books;
  final String? selected;

  const _BookList({required this.books, this.selected});

  @override
  State<_BookList> createState() => _BookListState();
}

class _BookListState extends State<_BookList> {
  String _query = '';

  String _plain(String s) => s.toLowerCase().replaceAll(RegExp('[áä]'), 'a').replaceAll(RegExp('[éë]'), 'e')
      .replaceAll(RegExp('[íï]'), 'i').replaceAll(RegExp('[óö]'), 'o').replaceAll(RegExp('[úü]'), 'u');

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final shown = widget.books.where((b) => _plain(b.label).contains(_plain(_query))).toList();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: context.tr('Buscar libro')),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: shown.length,
              itemBuilder: (_, i) {
                final book = shown[i];
                final active = book.value == widget.selected;
                return ListTile(
                  title: Text(book.label, style: TextStyle(fontWeight: active ? FontWeight.w600 : null, color: active ? cs.primary : null)),
                  trailing: active ? Icon(Icons.check, color: cs.primary) : null,
                  onTap: () => Navigator.of(context).pop(book.value),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}

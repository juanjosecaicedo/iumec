import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Title of the feed, which turns into a search box.
class NewsListAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String? memberName;
  final ValueChanged<String> onSearch;

  const NewsListAppBar({super.key, this.memberName, required this.onSearch});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<NewsListAppBar> createState() => _NewsListAppBarState();
}

class _NewsListAppBarState extends State<NewsListAppBar> {
  final _controller = TextEditingController();
  bool _searching = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    if (_searching) {
      _controller.clear();
      widget.onSearch('');
    }
    setState(() => _searching = !_searching);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final name = widget.memberName;
    return AppBar(
      title: _searching
          ? TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(hintText: context.tr('Buscar noticias...'), border: InputBorder.none),
              onSubmitted: widget.onSearch,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('Noticias')),
                if (name != null)
                  Text(
                    name,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                  ),
              ],
            ),
      actions: [
        IconButton(
          tooltip: context.tr(_searching ? 'Cerrar búsqueda' : 'Buscar'),
          onPressed: _toggleSearch,
          icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// Title of the feed, which turns into a search box.
class NewsListAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String? memberName;
  final ValueChanged<String> onSearch;

  const NewsListAppBar({super.key, this.memberName, required this.onSearch});

  @override
  Size get preferredSize => const Size.fromHeight(60);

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
      toolbarHeight: 60,
      titleSpacing: Navigator.canPop(context) ? 0 : 16,
      shape: Border(bottom: BorderSide(color: cs.outlineVariant)),
      title: _searching
          ? TextField(
              controller: _controller,
              autofocus: true,
              style: LuminaFaithDesignSystem.interText(16),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: context.tr('Buscar noticias'),
                hintStyle: LuminaFaithDesignSystem.interText(16, color: cs.onSurfaceVariant),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              onSubmitted: widget.onSearch,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('Noticias'), style: LuminaFaithDesignSystem.titleText(20, height: 1.25, color: cs.onSurface)),
                if (name != null)
                  Text(
                    name,
                    overflow: TextOverflow.ellipsis,
                    style: LuminaFaithDesignSystem.interText(13, height: 1.3, color: cs.onSurfaceVariant),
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

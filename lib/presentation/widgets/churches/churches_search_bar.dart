import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// The churches search box. Its look comes from the theme's input style.
class ChurchesSearchBar extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  const ChurchesSearchBar({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: searchController,
      builder: (context, value, _) => TextField(
        controller: searchController,
        onChanged: onSearchChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: context.tr('Ciudad, barrio o nombre'),
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: context.tr('Borrar búsqueda'),
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () {
                    searchController.clear();
                    onSearchChanged('');
                  },
                ),
        ),
      ),
    );
  }
}

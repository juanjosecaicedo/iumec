import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';

/// Title, the save action (reachable from every tab) and the three tabs.
class SongFormAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool canSave;
  final VoidCallback onSave;

  const SongFormAppBar({
    super.key,
    required this.title,
    required this.canSave,
    required this.onSave,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 48);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(context.tr(title)),
      actions: [
        TextButton(
          onPressed: canSave ? onSave : null,
          child: Text(context.tr('Guardar')),
        ),
      ],
      bottom: TabBar(
        tabs: [
          Tab(text: context.tr('Detalles')),
          Tab(text: context.tr('Contenido')),
          Tab(text: context.tr('Estructura')),
        ],
      ),
    );
  }
}

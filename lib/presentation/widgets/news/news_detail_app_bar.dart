import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

class NewsDetailAppBar extends StatelessWidget implements PreferredSizeWidget {
  const NewsDetailAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppBar(
      toolbarHeight: 60,
      titleSpacing: Navigator.canPop(context) ? 0 : 16,
      shape: Border(bottom: BorderSide(color: cs.outlineVariant)),
      title: Text(
        context.tr('Noticia'),
        style: LuminaFaithDesignSystem.titleText(20, height: 1.25, color: cs.onSurface),
      ),
    );
  }
}

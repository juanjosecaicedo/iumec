import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// "Cancelar · Ajustar foto · Guardar" in white over the black crop screen.
/// [onSave] returns the save action, or null while it can't run.
class AvatarCropAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Listenable listenable;
  final VoidCallback? Function() onSave;

  const AvatarCropAppBar({super.key, required this.listenable, required this.onSave});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      centerTitle: true,
      automaticallyImplyLeading: false,
      leadingWidth: 104,
      leading: TextButton(
        style: TextButton.styleFrom(foregroundColor: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.tr('Cancelar')),
      ),
      titleTextStyle: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
      title: Text(context.tr('Ajustar foto')),
      actions: [
        ListenableBuilder(
          listenable: listenable,
          builder: (context, _) => TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.primaryContainer,
              disabledForegroundColor: Colors.white.withValues(alpha: 0.4),
            ),
            onPressed: onSave(),
            child: Text(context.tr('Guardar')),
          ),
        ),
      ],
    );
  }
}

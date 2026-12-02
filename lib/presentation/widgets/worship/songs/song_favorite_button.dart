import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// The heart of a song row: filled (green, the active state) when saved.
class SongFavoriteButton extends StatelessWidget {
  final bool favorite;
  final VoidCallback? onPressed;

  const SongFavoriteButton({super.key, required this.favorite, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: context.tr(favorite ? 'Quitar de guardadas' : 'Guardar canción'),
      isSelected: favorite,
      onPressed: onPressed,
      icon: Icon(Icons.favorite_border, color: cs.onSurfaceVariant),
      selectedIcon: Icon(Icons.favorite, color: cs.primary),
    );
  }
}

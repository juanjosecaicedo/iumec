import 'package:material_ui/material_ui.dart';

/// A row of the folders sheet: icon, name, song count, check when chosen.
class SongFolderTile extends StatelessWidget {
  final String name;
  final IconData icon;
  final int? count;
  final bool selected;
  final VoidCallback onTap;
  final Widget? actions;

  const SongFolderTile({
    super.key,
    required this.name,
    required this.selected,
    required this.onTap,
    this.icon = Icons.folder_outlined,
    this.count,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = selected ? cs.onPrimaryContainer : cs.onSurface;
    return ListTile(
      selected: selected,
      selectedTileColor: cs.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: Icon(icon, color: fg),
      title: Text(name, style: TextStyle(color: fg)),
      onTap: onTap,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (count != null)
            Text('$count', style: TextStyle(color: cs.onSurfaceVariant)),
          if (selected) Icon(Icons.check, color: fg),
          ?actions,
        ],
      ),
    );
  }
}

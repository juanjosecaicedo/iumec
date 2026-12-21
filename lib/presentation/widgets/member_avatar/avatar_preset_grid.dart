import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/member_avatar.dart';
import 'avatar_preset_tile.dart';

/// The avatar pack, grouped as the API sends it. The chosen one gets the
/// green ring and check, the only color on the sheet.
class AvatarPresetGrid extends StatelessWidget {
  final List<AvatarPreset> presets;
  final String? selected;
  final ValueChanged<AvatarPreset> onSelected;

  const AvatarPresetGrid({
    super.key,
    required this.presets,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<AvatarPreset>>{};
    for (final p in presets) {
      groups.putIfAbsent(p.groupLabel, () => []).add(p);
    }
    final label = Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        );
    return LayoutBuilder(
      builder: (context, c) {
        final columns = (c.maxWidth / 68).floor().clamp(4, 8);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final entry in groups.entries) ...[
              Text(entry.key.toUpperCase(), style: label),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: [
                  for (final p in entry.value)
                    AvatarPresetTile(preset: p, selected: p.key == selected, onTap: () => onSelected(p)),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ],
        );
      },
    );
  }
}

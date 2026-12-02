import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_position.dart';
import '../common/worship_section_label.dart';
import 'worship_position_tile.dart';

/// Positions grouped by section with a small heading each; the ones without a
/// section go last under "Otras" (or alone, with no heading, when none has one).
List<Widget> worshipPositionRows(
  BuildContext context,
  List<WorshipPosition> positions, {
  required void Function(WorshipPosition) onEdit,
  required void Function(WorshipPosition) onDelete,
}) {
  final bySection = <String, List<WorshipPosition>>{};
  for (final p in positions) {
    bySection.putIfAbsent(p.groupName ?? '', () => []).add(p);
  }
  final names = [
    ...bySection.keys.where((k) => k.isNotEmpty),
    if (bySection.containsKey('')) '',
  ];
  final titled = bySection.keys.any((k) => k.isNotEmpty);
  return [
    for (final name in names) ...[
      if (titled)
        WorshipSectionLabel(
          name.isEmpty ? context.tr('Otras') : name,
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 4),
        ),
      for (final pos in bySection[name]!)
        WorshipPositionTile(
          position: pos,
          onEdit: () => onEdit(pos),
          onDelete: () => onDelete(pos),
        ),
    ],
  ];
}

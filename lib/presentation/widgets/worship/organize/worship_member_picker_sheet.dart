import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_group.dart';
import '../common/worship_avatar.dart';
import 'worship_sheet_frame.dart';

/// Chooses one person among the members of the worship groups. Returns their id.
Future<int?> showWorshipMemberPicker(
  BuildContext context,
  List<WorshipGroup> groups, {
  Set<int> excluded = const {},
}) {
  final seen = <int>{};
  final people = [
    for (final g in groups)
      for (final m in g.members)
        if (!excluded.contains(m.memberId) && seen.add(m.memberId)) (m, g.name),
  ];
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => WorshipSheetFrame(
      title: 'Elegir persona',
      subtitle: 'Solo personas de los grupos de alabanza.',
      child: people.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(context.tr('No hay personas para elegir.')),
              ),
            )
          : ListView(
              shrinkWrap: true,
              children: [
                for (final (m, group) in people)
                  ListTile(
                    minTileHeight: 60,
                    contentPadding: EdgeInsets.zero,
                    leading: WorshipAvatar(m.fullName),
                    title: Text(
                      m.fullName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(group),
                    onTap: () => Navigator.pop(context, m.memberId),
                  ),
              ],
            ),
    ),
  );
}

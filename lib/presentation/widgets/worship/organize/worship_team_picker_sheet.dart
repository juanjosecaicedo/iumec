import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_group.dart';
import 'worship_sheet_frame.dart';

/// Chooses a church team that is not a worship group yet. Returns its id.
Future<int?> showWorshipTeamPicker(
  BuildContext context,
  List<WorshipAvailableTeam> teams,
) => showModalBottomSheet<int>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => WorshipSheetFrame(
    title: 'Agregar grupo de alabanza',
    subtitle: 'Equipos de la iglesia que aún no sirven en alabanza.',
    child: teams.isEmpty
        ? Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(context.tr('No hay equipos disponibles.')),
            ),
          )
        : ListView(
            shrinkWrap: true,
            children: [
              for (final t in teams)
                ListTile(
                  minTileHeight: 56,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.groups_outlined),
                  title: Text(
                    t.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () => Navigator.pop(context, t.id),
                ),
            ],
          ),
  ),
);

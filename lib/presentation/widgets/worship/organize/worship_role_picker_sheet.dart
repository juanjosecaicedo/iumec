import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/worship_organizer.dart';
import 'worship_role_text.dart';
import '../../../../core/l10n/app_strings.dart';
import 'worship_sheet_frame.dart';

Future<WorshipOrganizerRole?> showWorshipRolePicker(BuildContext context) =>
    showModalBottomSheet<WorshipOrganizerRole>(
      context: context,
      showDragHandle: true,
      builder: (_) => WorshipSheetFrame(
        title: 'Elegir rol',
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final r in WorshipOrganizerRole.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  context.tr(worshipRoleLabel(r)),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(context.tr(worshipRoleDescription(r))),
                onTap: () => Navigator.pop(context, r),
              ),
          ],
        ),
      ),
    );

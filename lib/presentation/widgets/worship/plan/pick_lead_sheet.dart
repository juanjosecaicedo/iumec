import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_setlist_editor_provider.dart';
import '../common/worship_avatar.dart';

/// Chooses who sings among the people scheduled who have not declined.
Future<void> showPickLeadSheet(
  BuildContext context,
  WorshipSetlistEditorProvider editor,
  int index,
) {
  final selected = editor.items[index].leadMemberId;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ListTile(
            title: Text(context.tr('Nadie en particular')),
            trailing: selected == null ? const Icon(Icons.check) : null,
            onTap: () {
              editor.setLead(index, null);
              Navigator.of(sheet).pop();
            },
          ),
          for (final p in editor.leadChoices)
            ListTile(
              leading: WorshipAvatar(p.fullName, size: 36),
              title: Text(p.fullName),
              subtitle: Text(p.positionName),
              trailing: p.memberId == selected ? const Icon(Icons.check) : null,
              onTap: () {
                editor.setLead(index, p);
                Navigator.of(sheet).pop();
              },
            ),
        ],
      ),
    ),
  );
}

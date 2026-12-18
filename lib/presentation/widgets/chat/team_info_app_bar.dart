import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/team_people_provider.dart';
import 'channel_menu_button.dart';

/// "Equipo" or "Canal"; a channel adds its menu (rename, delete, leave).
AppBar teamInfoAppBar(
  BuildContext context, {
  required bool isChannel,
  required TeamPeopleProvider provider,
  required int conversationId,
  required String name,
  required bool canLeave,
  required ValueChanged<String> onRenamed,
}) => AppBar(
  title: Text(context.tr(isChannel ? 'Canal' : 'Equipo')),
  actions: [
    if (isChannel)
      ListenableBuilder(
        listenable: provider,
        builder: (context, _) => ChannelMenuButton(
          conversationId: conversationId,
          name: name,
          canManage: provider.people?.canManage ?? false,
          canLeave: canLeave,
          memberId: context.read<MemberSessionProvider>().profile?.id ?? 0,
          onRenamed: onRenamed,
        ),
      ),
  ],
);

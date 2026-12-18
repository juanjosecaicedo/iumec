import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/chat_people_target.dart';
import '../../../domain/usecases/delete_member_channel_usecase.dart';
import '../../../domain/usecases/remove_team_member_usecase.dart';
import 'channel_dialogs.dart';

enum _Action { rename, delete, leave }

/// Rename or delete a channel one manages, or leave one.
class ChannelMenuButton extends StatelessWidget {
  final int conversationId;
  final String name;
  final bool canManage;

  /// A team's channel is left by leaving the team.
  final bool canLeave;
  final int memberId;
  final ValueChanged<String> onRenamed;

  const ChannelMenuButton({
    super.key,
    required this.conversationId,
    required this.name,
    required this.canManage,
    required this.canLeave,
    required this.memberId,
    required this.onRenamed,
  });

  Future<void> _run(BuildContext context, _Action action) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      switch (action) {
        case _Action.rename:
          final renamed = await renameChannel(context, conversationId, name);
          if (renamed != null) onRenamed(renamed);
          return;
        case _Action.delete:
          if (!await confirmChannelAction(context, leaving: false)) return;
          await sl<DeleteMemberChannelUseCase>()(conversationId);
        case _Action.leave:
          if (!await confirmChannelAction(context, leaving: true)) return;
          await sl<RemoveTeamMemberUseCase>()(
            ChatPeopleTarget.channel(conversationId),
            memberId,
          );
      }
      // Out of the info screen and the chat, back to the list.
      navigator.popUntil((route) => route.isFirst);
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(context.tr('No se pudo completar. Intenta de nuevo.'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      if (canManage) (_Action.rename, 'Cambiar nombre'),
      if (canManage) (_Action.delete, 'Eliminar canal'),
      if (!canManage && canLeave) (_Action.leave, 'Salir del canal'),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return PopupMenuButton<_Action>(
      tooltip: context.tr('Opciones del canal'),
      onSelected: (action) => _run(context, action),
      itemBuilder: (_) => [
        for (final (action, label) in items)
          PopupMenuItem(value: action, child: Text(context.tr(label))),
      ],
    );
  }
}

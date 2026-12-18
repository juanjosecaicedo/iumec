import 'package:material_ui/material_ui.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/member_chat_settings.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../../../../domain/usecases/get_member_chat_settings_usecase.dart';
import '../../../providers/worship_chats_provider.dart';
import '../../chat/new_chat_button.dart';
import 'worship_chat_list.dart';

/// What the system lets members start; null where it cannot be read.
Future<MemberChatSettings?> loadMemberChatSettings() async {
  if (!sl.isRegistered<GetMemberChatSettingsUseCase>()) return null;
  try {
    return await sl<GetMemberChatSettingsUseCase>()();
  } catch (_) {
    return null;
  }
}

/// The chats list with its title and, where allowed, the "Nuevo" button.
class WorshipChatsPane extends StatelessWidget {
  final WorshipChatsProvider provider;
  final MemberChatSettings? settings;
  final int? selectedId;
  final ValueChanged<WorshipChatConversation> onOpen;

  const WorshipChatsPane({
    super.key,
    required this.provider,
    required this.settings,
    required this.selectedId,
    required this.onOpen,
  });

  /// Teams the member leads, for a channel of the whole team.
  List<(int, String)> get _ledTeams => [
    for (final c in provider.items)
      if (c.isTeam && c.viewerLabel == 'Líder' && c.subject != null)
        (c.subject!.id, c.name ?? ''),
  ];

  @override
  Widget build(BuildContext context) {
    final settings = this.settings;
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(context.tr('Chats')),
      ),
      floatingActionButton: settings != null && settings.canStartChats
          ? NewChatButton(
              settings: settings,
              ledTeams: _ledTeams,
              onCreated: (chat) {
                provider.load(silent: true);
                onOpen(chat);
              },
            )
          : null,
      body: WorshipChatList(
        provider: provider,
        selectedId: selectedId,
        onOpen: onOpen,
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../../../providers/worship_chats_provider.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';
import 'select/chat_selection.dart';
import 'worship_chat_sections.dart';
import 'worship_chats_live.dart';

/// The member's chats with loading, error and empty states and pull to refresh.
class WorshipChatList extends StatelessWidget {
  final WorshipChatsProvider provider;

  /// The chat open beside the list (wide screens), shown as selected.
  final int? selectedId;
  final ValueChanged<WorshipChatConversation> onOpen;

  /// The chats picked by pressing and holding.
  final ChatSelection? selection;

  const WorshipChatList({
    super.key,
    required this.provider,
    required this.onOpen,
    this.selectedId,
    this.selection,
  });

  @override
  Widget build(BuildContext context) {
    return WorshipChatsLive(
      provider: provider,
      child: ChangeNotifierProvider.value(
        value: provider,
        child: Consumer<WorshipChatsProvider>(
          builder: (context, p, _) {
            if (p.loading && p.items.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (p.error != null && p.items.isEmpty) {
              return PrayerEmptyOrErrorView(
                icon: Icons.error_outline,
                title: context.tr('No se pudieron cargar los chats'),
                subtitle: context.tr(p.error!),
                actionLabel: 'Reintentar',
                onAction: p.load,
              );
            }
            return RefreshIndicator(
              onRefresh: p.load,
              child: p.items.isEmpty
                  ? ListView(
                      children: [
                        SizedBox(
                          height: 420,
                          child: PrayerEmptyOrErrorView(
                            icon: Icons.chat_bubble_outline,
                            title: context.tr('Aún no tienes chats'),
                            subtitle: context.tr(
                              'Aquí verás los canales de tus equipos y los chats de tus programaciones',
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListenableBuilder(
                      listenable: selection ?? p,
                      builder: (context, _) => WorshipChatSections(
                        chats: p.items,
                        selectedId: selectedId,
                        onOpen: onOpen,
                        selection: selection,
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }
}

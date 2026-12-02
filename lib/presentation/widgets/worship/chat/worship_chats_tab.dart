import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../../../providers/worship_chats_provider.dart';
import '../../../screens/worship/worship_chat_screen.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';
import 'worship_chat_tile.dart';

class WorshipChatsTab extends StatefulWidget {
  final WorshipChatsProvider? provider;
  const WorshipChatsTab({super.key, this.provider});

  @override
  State<WorshipChatsTab> createState() => _WorshipChatsTabState();
}

class _WorshipChatsTabState extends State<WorshipChatsTab> {
  late final WorshipChatsProvider _provider =
      widget.provider ?? sl<WorshipChatsProvider>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _provider.load();
    });
  }

  Future<void> _open(WorshipChatConversation chat) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorshipChatScreen(
          conversationId: chat.id,
          title: chat.name,
          subject: chat.subject,
        ),
      ),
    );
    if (mounted) _provider.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(context.tr('Chats')),
      ),
      body: ChangeNotifierProvider.value(
        value: _provider,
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
                              'Se crean al abrir una programación',
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      itemCount: p.items.length,
                      itemBuilder: (_, i) => WorshipChatTile(
                        chat: p.items[i],
                        onTap: () => _open(p.items[i]),
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }
}

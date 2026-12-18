import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/member_session_provider.dart';
import '../../../providers/worship_conversation_provider.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';
import 'worship_chat_composer.dart';
import 'worship_chat_message_actions.dart';
import 'worship_chat_message_list.dart';
import 'worship_chat_poller.dart';

/// A conversation without app bar: used by the full screen and by the plan tab.
class WorshipConversationView extends StatefulWidget {
  final int conversationId;
  final WorshipConversationProvider? provider;

  const WorshipConversationView({
    super.key,
    required this.conversationId,
    this.provider,
  });

  @override
  State<WorshipConversationView> createState() =>
      _WorshipConversationViewState();
}

class _WorshipConversationViewState extends State<WorshipConversationView> {
  static const _empty = 'Aún no hay mensajes. Escribe el primero.';
  late final WorshipConversationProvider _provider =
      widget.provider ?? sl<WorshipConversationProvider>();
  late final WorshipChatPoller _poller = WorshipChatPoller(() {
    if (mounted && TickerMode.of(context)) _provider.poll();
  });

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _provider.open(widget.conversationId);
      _poller.start();
    });
  }

  @override
  void dispose() {
    _poller.dispose();
    if (widget.provider == null) _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.read<MemberSessionProvider>().profile;
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) {
        if (_provider.loading && _provider.messages.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (_provider.error != null && _provider.messages.isEmpty) {
          return PrayerEmptyOrErrorView(
            icon: Icons.error_outline,
            title: context.tr('No se pudo cargar el chat'),
            subtitle: context.tr(_provider.error!),
            actionLabel: 'Reintentar',
            onAction: () => _provider.open(widget.conversationId),
          );
        }
        return Column(
          children: [
            Expanded(
              child: _provider.messages.isEmpty
                  ? Center(child: Text(context.tr(_empty)))
                  : WorshipChatMessageList(
                      messages: _provider.messages,
                      memberId: profile?.id ?? 0,
                      loadingOlder: _provider.loadingOlder,
                      onNearTop: _provider.loadOlder,
                      onRetry: _provider.retry,
                      onActions: (m) =>
                          deleteWorshipChatMessage(context, _provider, m),
                    ),
            ),
            WorshipChatComposer(
              onSend: (t, files) => _provider.send(
                t,
                memberId: profile?.id ?? 0,
                name: profile?.fullName ?? '',
                files: files,
              ),
            ),
          ],
        );
      },
    );
  }
}

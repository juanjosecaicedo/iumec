import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/services/chat_push.dart';
import '../../../../core/utils/typing_signal.dart';
import '../../../../domain/entities/member_profile.dart';
import '../../../providers/member_session_provider.dart';
import '../../../providers/worship_conversation_provider.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';
import 'worship_conversation_body.dart';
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
  late final WorshipConversationProvider _provider =
      widget.provider ?? sl<WorshipConversationProvider>();
  late final WorshipChatPoller _poller = WorshipChatPoller(() {
    if (mounted && TickerMode.of(context)) _provider.poll();
  });
  late final OpenChatWatch _watch;
  MemberProfile? _me; // kept from build: dispose may still say "stopped"
  late final TypingSignal _typing = TypingSignal((on) {
    final me = _me;
    if (me != null) _provider.typing(on, memberId: me.id, name: me.fullName);
  });

  @override
  void initState() {
    super.initState();
    _watch = OpenChatWatch(
      widget.conversationId,
      () => _provider.poll(force: true),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _provider.open(widget.conversationId);
      _poller.start();
    });
  }

  @override
  void dispose() {
    _watch.dispose();
    _typing.dispose();
    _poller.dispose();
    if (widget.provider == null) _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = _me = context.read<MemberSessionProvider>().profile;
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
        return WorshipConversationBody(
          provider: _provider,
          memberId: profile?.id ?? 0,
          name: profile?.fullName ?? '',
          onTextChanged: _typing.changed,
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/worship_chats_provider.dart';
import '../../widgets/worship/chat/worship_chats_tab.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/worship_silent_refresh.dart';
import '../document_lookup_screen.dart';

/// Every chat of the member, from the side menu or from a notification.
class ChatsShellScreen extends StatefulWidget {
  /// The chat to open right away, when a notification brought the member here.
  final int? conversationId;

  const ChatsShellScreen({super.key, this.conversationId});

  @override
  State<ChatsShellScreen> createState() => _ChatsShellScreenState();
}

class _ChatsShellScreenState extends State<ChatsShellScreen> {
  late final _refresh = WorshipSilentRefresh(() async {
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
    if (!context.read<MemberSessionProvider>().isIdentified) return;
    await sl<WorshipChatsProvider>().load(silent: true);
  });

  @override
  void dispose() {
    _refresh.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _refresh.start();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MemberSessionProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<MemberSessionProvider>();
    if (!session.initialized) {
      return const WorshipScaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (!session.isIdentified) {
      return WorshipScaffold(
        maxWidth: WorshipWidths.form,
        body: DocumentLookupScreen(
          session: session,
          title: context.tr('Chats'),
          subtitle: context.tr(
            'Ingresa tu número de documento para ver tus chats.',
          ),
        ),
      );
    }
    return WorshipChatsTab(initialConversationId: widget.conversationId);
  }
}

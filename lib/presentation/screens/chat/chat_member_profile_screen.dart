import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/chat_member_profile.dart';
import '../../../domain/usecases/get_chat_member_profile_usecase.dart';
import '../../widgets/chat/profile/chat_member_profile_body.dart';
import '../../widgets/prayer_requests/prayer_empty_error_view.dart';
import '../../widgets/worship/common/worship_responsive.dart';

/// Opens the profile of someone who writes in a chat.
Future<void> openChatMemberProfile(
  BuildContext context, {
  required int conversationId,
  required int memberId,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => ChatMemberProfileScreen(
      conversationId: conversationId,
      memberId: memberId,
    ),
  ),
);

/// "Información del miembro": photo, church and the teams in common.
class ChatMemberProfileScreen extends StatefulWidget {
  final int conversationId;
  final int memberId;
  final Future<ChatMemberProfile> Function()? load;

  const ChatMemberProfileScreen({
    super.key,
    required this.conversationId,
    required this.memberId,
    this.load,
  });

  @override
  State<ChatMemberProfileScreen> createState() => _ChatMemberProfileScreenState();
}

class _ChatMemberProfileScreenState extends State<ChatMemberProfileScreen> {
  late Future<ChatMemberProfile> _profile = _fetch();

  Future<ChatMemberProfile> _fetch() =>
      widget.load?.call() ??
      sl<GetChatMemberProfileUseCase>()(widget.conversationId, widget.memberId);

  @override
  Widget build(BuildContext context) => WorshipScaffold(
    maxWidth: WorshipWidths.people,
    appBar: AppBar(
      scrolledUnderElevation: 0,
      title: Text(context.tr('Información del miembro')),
    ),
    body: FutureBuilder<ChatMemberProfile>(
      future: _profile,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final profile = snap.data;
        if (profile == null) {
          return PrayerEmptyOrErrorView(
            icon: Icons.error_outline,
            title: context.tr('No se pudo cargar el perfil'),
            subtitle: context.tr('Revisa tu conexión e inténtalo de nuevo.'),
            actionLabel: 'Reintentar',
            onAction: () => setState(() => _profile = _fetch()),
          );
        }
        return ChatMemberProfileBody(profile: profile);
      },
    ),
  );
}

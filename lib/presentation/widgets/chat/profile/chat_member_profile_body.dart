import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/color_utils.dart';
import '../../../../domain/entities/chat_member_profile.dart';
import '../../worship/chat/worship_chat_image_viewer.dart';
import '../../worship/chat/worship_chat_presence_line.dart';
import '../../worship/common/worship_avatar.dart';
import 'chat_member_profile_actions.dart';
import 'chat_member_profile_details.dart';

/// The photo in big (a tap shows it full screen), the name, whether they are
/// online, the actions and what both share.
class ChatMemberProfileBody extends StatelessWidget {
  final ChatMemberProfile profile;

  const ChatMemberProfileBody({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final photo = profile.avatarUrl;
    final color = profile.color;
    final avatar = WorshipAvatar(
      profile.name,
      size: 168,
      color: color == null ? null : parseHexColor(color),
      avatarUrl: photo,
      ring: true,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
      children: [
        Center(
          child: photo == null
              ? avatar
              : Semantics(
                  button: true,
                  label: context.tr('Ver foto de perfil de {name}')
                      .replaceAll('{name}', profile.name),
                  excludeSemantics: true,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => openWorshipChatImage(context, photo, profile.name),
                    child: avatar,
                  ),
                ),
        ),
        const SizedBox(height: 16),
        Text(
          profile.name,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (profile.lastSeenAt != null && !profile.isMe)
          Center(
            child: WorshipChatPresenceLine(
              memberId: profile.id,
              lastSeenAt: profile.lastSeenAt,
            ),
          ),
        ChatMemberProfileActions(profile: profile),
        ChatMemberProfileDetails(profile: profile),
      ],
    );
  }
}

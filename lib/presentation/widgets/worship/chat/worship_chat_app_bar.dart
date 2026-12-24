import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../../../screens/chat/chat_member_profile_screen.dart';
import 'plan_link_button.dart';
import 'worship_chat_bar_avatar.dart';
import 'worship_chat_presence_line.dart';
import 'worship_chat_title.dart';

/// The bar of a chat: its name with the line under it ("en línea" in a one to
/// one chat), its people and, for a service's chat, the way to the service.
PreferredSizeWidget worshipChatAppBar(
  BuildContext context, {
  required String? title,
  required WorshipChatSubject? subject,
  required int? peopleCount,
  required VoidCallback? onPeople,
  required WorshipChatConversation? direct,
  required bool showPlanLink,
  WorshipChatConversation? chat,
}) {
  final other = direct?.otherMemberId;
  return AppBar(
    scrolledUnderElevation: 0,
    // A thin line under the bar, as in the design.
    shape: Border(
      bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    titleSpacing: 0,
    title: WorshipChatTitle(
      title: title,
      leading: WorshipChatBarAvatar(chat: chat, name: title ?? ''),
      meta: subject?.meta?.withPeople(peopleCount),
      onTap: onPeople ??
          (other == null
              ? null
              : () => openChatMemberProfile(
                  context,
                  conversationId: direct!.id,
                  memberId: other,
                )),
      status: other == null
          ? null
          : WorshipChatPresenceLine(
              memberId: other,
              lastSeenAt: direct?.otherLastSeenAt,
              color: Theme.of(context).colorScheme.primary,
            ),
    ),
    actions: [
      if (onPeople != null)
        IconButton(
          tooltip: context.tr('Integrantes'),
          icon: const Icon(Icons.people_outline),
          onPressed: onPeople,
        ),
      if (showPlanLink && subject != null && subject.isPlan)
        PlanLinkButton(subject.id),
    ],
  );
}

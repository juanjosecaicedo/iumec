import '../../../domain/entities/chat_people_target.dart';
import '../../../domain/entities/worship_chat_conversation.dart';

/// Whose people the chat's bar opens: a team's or a channel's; none otherwise.
({ChatPeopleTarget target, String? churchName})? worshipChatPeopleTarget(
  WorshipChatSubject? subject, {
  required bool isChannel,
  required int conversationId,
}) {
  if (subject != null && subject.isTeam) {
    return (
      target: ChatPeopleTarget.team(subject.id),
      churchName: subject.meta?.churchName,
    );
  }
  if (isChannel) {
    return (target: ChatPeopleTarget.channel(conversationId), churchName: null);
  }
  return null;
}

import '../entities/member_chat_settings.dart';
import '../entities/worship_chat_conversation.dart';

abstract class MemberChatRepository {
  Future<MemberChatSettings> getSettings();

  /// Opens, or creates, the one to one chat with another member.
  Future<WorshipChatConversation> startDirect(int memberId);

  /// With [teamId], the channel belongs to that whole team.
  Future<WorshipChatConversation> createChannel(
    String name, {
    int? teamId,
    List<int> memberIds = const [],
  });

  Future<void> renameChannel(int conversationId, String name);

  Future<void> deleteChannel(int conversationId);
}

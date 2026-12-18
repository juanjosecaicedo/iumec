import 'package:injectable/injectable.dart';
import '../../domain/entities/member_chat_settings.dart';
import '../../domain/entities/worship_chat_conversation.dart';
import '../../domain/repositories/member_chat_repository.dart';
import '../sources/remote/member_chat_remote_data_source.dart';

@LazySingleton(as: MemberChatRepository)
class MemberChatRepositoryImpl implements MemberChatRepository {
  final MemberChatRemoteDataSource _remote;
  const MemberChatRepositoryImpl(this._remote);

  @override
  Future<MemberChatSettings> getSettings() => _remote.getSettings();

  @override
  Future<WorshipChatConversation> startDirect(int memberId) =>
      _remote.startDirect(memberId);

  @override
  Future<WorshipChatConversation> createChannel(
    String name, {
    int? teamId,
    List<int> memberIds = const [],
  }) => _remote.createChannel(name, teamId: teamId, memberIds: memberIds);

  @override
  Future<void> renameChannel(int conversationId, String name) =>
      _remote.renameChannel(conversationId, name);

  @override
  Future<void> deleteChannel(int conversationId) =>
      _remote.deleteChannel(conversationId);
}

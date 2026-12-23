import 'package:injectable/injectable.dart';
import '../../domain/entities/chat_member_profile.dart';
import '../../domain/entities/chat_sticker.dart';
import '../../domain/entities/worship_upload.dart';
import '../../domain/repositories/chat_extras_repository.dart';
import '../sources/remote/chat_extras_remote_data_source.dart';

@LazySingleton(as: ChatExtrasRepository)
class ChatExtrasRepositoryImpl implements ChatExtrasRepository {
  final ChatExtrasRemoteDataSource _remote;
  const ChatExtrasRepositoryImpl(this._remote);

  @override
  Future<List<ChatStickerPack>> getStickers() => _remote.getStickers();

  @override
  Future<ChatMemberProfile> getProfile(int conversationId, int memberId) =>
      _remote.getProfile(conversationId, memberId);

  @override
  Future<String?> setPhoto(int conversationId, WorshipUpload photo) =>
      _remote.setPhoto(conversationId, photo);

  @override
  Future<void> removePhoto(int conversationId) =>
      _remote.removePhoto(conversationId);
}

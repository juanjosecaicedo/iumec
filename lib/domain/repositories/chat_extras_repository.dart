import '../entities/chat_member_profile.dart';
import '../entities/chat_sticker.dart';
import '../entities/worship_upload.dart';

/// The church's stickers, the photo of a group and who writes in a chat.
abstract class ChatExtrasRepository {
  Future<List<ChatStickerPack>> getStickers();

  Future<ChatMemberProfile> getProfile(int conversationId, int memberId);

  /// Puts or changes the group's photo; returns where it is now.
  Future<String?> setPhoto(int conversationId, WorshipUpload photo);

  Future<void> removePhoto(int conversationId);
}

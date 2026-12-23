import 'package:injectable/injectable.dart';
import '../../../domain/entities/chat_member_profile.dart';
import '../../../domain/entities/chat_sticker.dart';
import '../../../domain/entities/worship_upload.dart';
import '../../models/chat_extras_models.dart';
import 'worship_api.dart';

@lazySingleton
class ChatExtrasRemoteDataSource {
  final WorshipApi _api;
  const ChatExtrasRemoteDataSource(this._api);

  Future<List<ChatStickerPack>> getStickers() async =>
      ChatExtrasModels.packs(await _api.get('chat/stickers'));

  Future<ChatMemberProfile> getProfile(int conversationId, int memberId) async =>
      ChatExtrasModels.profile(
        await _api.get('chat/conversations/$conversationId/members/$memberId'),
      );

  Future<String?> setPhoto(int conversationId, WorshipUpload photo) async {
    final json = await _api.upload(
      'chat/conversations/$conversationId/photo',
      fields: const {},
      files: [('photo', photo.name, photo.bytes)],
    );
    final data = json['data'];
    return data is Map ? data['photo_url'] as String? : null;
  }

  Future<void> removePhoto(int conversationId) async {
    await _api.delete('chat/conversations/$conversationId/photo');
  }
}

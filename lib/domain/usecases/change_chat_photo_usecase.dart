import 'package:injectable/injectable.dart';
import '../entities/worship_upload.dart';
import '../repositories/chat_extras_repository.dart';

/// Puts the group's photo, or removes it with a null [photo]. Returns its URL.
@lazySingleton
class ChangeChatPhotoUseCase {
  final ChatExtrasRepository _repository;
  const ChangeChatPhotoUseCase(this._repository);

  Future<String?> call(int conversationId, WorshipUpload? photo) async {
    if (photo != null) return _repository.setPhoto(conversationId, photo);
    await _repository.removePhoto(conversationId);
    return null;
  }
}

import 'package:injectable/injectable.dart';
import '../entities/worship_chat_message.dart';
import '../entities/worship_upload.dart';
import '../repositories/worship_chat_repository.dart';

@lazySingleton
class SendWorshipChatMessageUseCase {
  final WorshipChatRepository _repository;
  const SendWorshipChatMessageUseCase(this._repository);

  Future<WorshipChatMessage> call(
    int conversationId,
    String body, {
    List<WorshipUpload> files = const [],
    int? replyToId,
    int? stickerId,
  }) => _repository.sendMessage(
    conversationId,
    body,
    files: files,
    replyToId: replyToId,
    stickerId: stickerId,
  );
}

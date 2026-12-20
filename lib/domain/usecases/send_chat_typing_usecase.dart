import 'package:injectable/injectable.dart';
import '../repositories/chat_realtime_repository.dart';

@lazySingleton
class SendChatTypingUseCase {
  final ChatRealtimeRepository _repository;
  const SendChatTypingUseCase(this._repository);

  void call(
    int conversationId, {
    required int memberId,
    required String name,
    required bool typing,
  }) => _repository.sendTyping(
    conversationId,
    memberId: memberId,
    name: name,
    typing: typing,
  );
}

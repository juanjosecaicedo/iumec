import 'package:injectable/injectable.dart';
import '../entities/chat_realtime.dart';
import '../repositories/chat_realtime_repository.dart';

@lazySingleton
class WatchChatConversationUseCase {
  final ChatRealtimeRepository _repository;
  const WatchChatConversationUseCase(this._repository);

  Stream<ChatLiveEvent> call(int conversationId) =>
      _repository.watchConversation(conversationId);

  bool get isLive => _repository.isLive;
}

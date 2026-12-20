import 'package:injectable/injectable.dart';
import '../repositories/chat_realtime_repository.dart';

@lazySingleton
class WatchChatInboxUseCase {
  final ChatRealtimeRepository _repository;
  const WatchChatInboxUseCase(this._repository);

  Stream<void> call(int memberId) => _repository.watchInbox(memberId);
}

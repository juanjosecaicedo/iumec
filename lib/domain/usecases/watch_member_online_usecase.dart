import 'package:injectable/injectable.dart';
import '../repositories/chat_realtime_repository.dart';

/// "En línea" for the other person of a one to one chat, and the member's own
/// presence while the app is open.
@lazySingleton
class WatchMemberOnlineUseCase {
  final ChatRealtimeRepository _repository;
  const WatchMemberOnlineUseCase(this._repository);

  Stream<bool> call(int memberId) => _repository.watchOnline(memberId);

  Stream<void> stayOnline(int memberId) => _repository.stayOnline(memberId);
}

import 'package:injectable/injectable.dart';
import '../entities/chat_realtime.dart';
import '../entities/daily_verse_live_event.dart';
import '../repositories/daily_verse_live_repository.dart';

@lazySingleton
class WatchDailyVerseUseCase {
  final DailyVerseLiveRepository _repository;
  const WatchDailyVerseUseCase(this._repository);

  Stream<DailyVerseLiveEvent> call(ChatRealtimeConfig? config) => _repository.watch(config);
}

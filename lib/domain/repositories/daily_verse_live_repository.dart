import '../entities/chat_realtime.dart';
import '../entities/daily_verse_live_event.dart';

/// Totals of the daily verse over the WebSocket. Empty when the server has none.
abstract class DailyVerseLiveRepository {
  /// [config] says where the WebSocket is, so visitors can listen too.
  Stream<DailyVerseLiveEvent> watch(ChatRealtimeConfig? config);
}

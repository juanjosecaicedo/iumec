import '../entities/news_live_event.dart';

/// Changes of the news over the WebSocket. Empty when the server has none.
abstract class NewsLiveRepository {
  Stream<NewsLiveEvent> watch();
}

import 'package:injectable/injectable.dart';
import '../../domain/entities/news_live_event.dart';
import '../../domain/repositories/news_live_repository.dart';
import '../models/news_live_event_model.dart';
import '../sources/remote/chat_realtime_remote_data_source.dart';

/// The news share the chat's WebSocket: one connection for the whole app.
@LazySingleton(as: NewsLiveRepository)
class NewsLiveRepositoryImpl implements NewsLiveRepository {
  final ChatRealtimeRemoteDataSource _remote;
  const NewsLiveRepositoryImpl(this._remote);

  @override
  Stream<NewsLiveEvent> watch() => _remote
      .channel('news')
      .map<NewsLiveEvent?>(
        (message) => switch (message.event) {
          'pusher_internal:subscription_succeeded' => const NewsLiveEvent(NewsLiveChange.connected),
          'news.changed' => NewsLiveEventModel.tryParse(message.data),
          _ => null,
        },
      )
      .where((event) => event != null)
      .cast<NewsLiveEvent>();
}

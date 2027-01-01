import 'package:injectable/injectable.dart';
import '../../domain/entities/chat_realtime.dart';
import '../../domain/entities/daily_verse_live_event.dart';
import '../../domain/repositories/daily_verse_live_repository.dart';
import '../models/daily_verse_engagement_model.dart';
import '../sources/remote/chat_realtime_remote_data_source.dart';
import '../sources/remote/pusher_socket.dart';

/// The verse shares the chat's WebSocket: one connection for the whole app.
@LazySingleton(as: DailyVerseLiveRepository)
class DailyVerseLiveRepositoryImpl implements DailyVerseLiveRepository {
  final ChatRealtimeRemoteDataSource _remote;
  const DailyVerseLiveRepositoryImpl(this._remote);

  @override
  Stream<DailyVerseLiveEvent> watch(ChatRealtimeConfig? config) => _remote
      .publicChannel('daily-verse', config)
      .map(_event)
      .where((event) => event != null)
      .cast<DailyVerseLiveEvent>();

  DailyVerseLiveEvent? _event(PusherMessage message) {
    if (message.event == 'pusher_internal:subscription_succeeded') {
      return const DailyVerseLiveConnected();
    }
    final data = message.data;
    if (message.event != 'daily-verse.engagement' || data is! Map<String, dynamic>) return null;
    final id = data['id'];
    return id is int ? DailyVerseTotalsChanged(id, DailyVerseEngagementSummaryModel.fromJson(data)) : null;
  }
}

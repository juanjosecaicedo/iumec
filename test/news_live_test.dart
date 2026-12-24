import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/data/repositories/news_live_repository_impl.dart';
import 'package:iumec/data/sources/remote/chat_realtime_remote_data_source.dart';
import 'package:iumec/data/sources/remote/member_chat_remote_data_source.dart';
import 'package:iumec/data/sources/remote/pusher_socket.dart';
import 'package:iumec/data/sources/remote/worship_api.dart';
import 'package:iumec/domain/entities/news.dart';
import 'package:iumec/domain/entities/news_engagement.dart';
import 'package:iumec/domain/entities/news_live_event.dart';
import 'package:iumec/domain/entities/news_page.dart';
import 'package:iumec/domain/repositories/news_repository.dart';
import 'package:iumec/domain/usecases/get_news_paged_usecase.dart';
import 'package:iumec/presentation/providers/news_provider.dart';
import 'chat/chat_realtime_test.dart' show FakeWs, settle;

News entry(int id, {int likes = 0}) => News(
  id: id,
  title: 'Noticia $id',
  content: '',
  status: 'published',
  statusLabel: 'Publicada',
  engagement: NewsEngagement(likesCount: likes),
);

/// Pages of two entries, newest first.
class _Feed implements NewsRepository {
  List<int> ids = [4, 3, 2, 1];
  bool fails = false;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName != #getNewsPaged) return super.noSuchMethod(invocation);
    if (fails) return Future<NewsPage>.error(Exception('offline'));
    final page = invocation.namedArguments[#page] as int;
    return Future.value(
      NewsPage(
        items: ids.skip((page - 1) * 2).take(2).map(entry).toList(),
        currentPage: page,
        lastPage: (ids.length / 2).ceil(),
        total: ids.length,
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('hears the news over the shared WebSocket', () async {
    final client = MockClient((req) async {
      if (req.url.path.endsWith('chat/settings')) {
        return http.Response(
          jsonEncode({
            'data': {
              'realtime': {'key': 'k', 'host': 'ws.example.com', 'port': 443, 'scheme': 'https'},
            },
          }),
          200,
        );
      }
      expect((jsonDecode(req.body) as Map)['channel_name'], 'private-news');
      return http.Response(jsonEncode({'auth': 'k:sig'}), 200);
    });
    final ws = FakeWs();
    final api = WorshipApi(client);
    final repository = NewsLiveRepositoryImpl(
      ChatRealtimeRemoteDataSource(api, MemberChatRemoteDataSource(api), PusherSocket.test((_) => ws)),
    );
    final events = <NewsLiveEvent>[];
    final sub = repository.watch().listen(events.add);
    await settle();
    ws.say('pusher:connection_established', {'socket_id': '1.2'});
    await settle();
    ws.say('pusher_internal:subscription_succeeded', {}, channel: 'private-news');
    ws.say('news.changed', {
      'id': 7,
      'change': 'engagement',
      'likes_count': 2,
      'comments_count': 1,
      'shares_count': 0,
      'liked_by': [
        {'id': 'member-12', 'name': 'Marta Mina'},
        {'id': 'user-3', 'name': 'Pastor Lever'},
      ],
    }, channel: 'private-news');
    ws.say('news.changed', {'id': 7, 'change': 'something new'}, channel: 'private-news');
    await settle();

    expect(events.map((e) => e.change), [NewsLiveChange.connected, NewsLiveChange.engagement]);
    expect(events.last.newsId, 7);
    expect(events.last.likers!.map((l) => l.memberId), [12, null]);
    await sub.cancel();
  });

  group('live totals', () {
    const event = NewsLiveEvent(
      NewsLiveChange.engagement,
      newsId: 1,
      likesCount: 3,
      likers: [
        NewsLiker(memberId: 5, name: 'Yo'),
        NewsLiker(memberId: 6, name: 'Marta'),
        NewsLiker(name: 'Pastor'),
      ],
    );

    test('leave the member out of the names and keep what they did', () {
      final e = const NewsEngagement(likesCount: 1, isLiked: true, isSaved: true).withLive(event, memberId: 5);
      expect(e.likesCount, 3);
      expect(e.likedBy, ['Marta', 'Pastor']);
      expect(e.isLiked && e.isSaved, isTrue);
    });

    test('without names never show more than the likes there are', () {
      const none = NewsLiveEvent(NewsLiveChange.engagement, newsId: 1, likesCount: 0);
      expect(const NewsEngagement(likesCount: 2, likedBy: ['Marta', 'Juan']).withLive(none).likedBy, isEmpty);
    });
  });

  group('the feed on screen', () {
    test('takes a new entry without losing the older ones already loaded', () async {
      final feed = _Feed();
      final provider = NewsProvider(GetNewsPagedUseCase(feed));
      await provider.loadFirst();
      await provider.loadMore();
      feed.ids = [5, 4, 3, 2, 1];

      expect(await provider.refreshLive(), isTrue);
      expect(provider.items.map((n) => n.id), [5, 4, 3, 2, 1]);

      provider.remove(3);
      expect(provider.items.map((n) => n.id), [5, 4, 2, 1]);
    });

    test('stays as it was when the server does not answer', () async {
      final feed = _Feed();
      final provider = NewsProvider(GetNewsPagedUseCase(feed));
      await provider.loadFirst();
      feed.fails = true;

      expect(await provider.refreshLive(), isFalse);
      expect(provider.items.map((n) => n.id), [4, 3]);
      expect(provider.error, isNull);
    });
  });
}

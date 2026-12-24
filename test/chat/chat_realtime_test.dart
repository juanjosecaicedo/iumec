import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/core/utils/typing_signal.dart';
import 'package:iumec/data/repositories/chat_realtime_repository_impl.dart';
import 'package:iumec/data/sources/remote/chat_realtime_remote_data_source.dart';
import 'package:iumec/data/sources/remote/member_chat_remote_data_source.dart';
import 'package:iumec/data/sources/remote/pusher_socket.dart';
import 'package:iumec/data/sources/remote/worship_api.dart';
import 'package:iumec/domain/entities/chat_realtime.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../worship/chat/worship_chat_test.dart';

class FakeSink implements WebSocketSink {
  final sent = <Map<String, dynamic>>[];
  @override
  void add(Object? data) => sent.add(jsonDecode(data as String));
  @override
  Future close([int? closeCode, String? closeReason]) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakeWs implements WebSocketChannel {
  final server = StreamController<dynamic>();
  @override
  final FakeSink sink = FakeSink();
  @override
  Stream get stream => server.stream;
  @override
  Future<void> get ready => Future.value();
  @override
  dynamic noSuchMethod(Invocation invocation) => null;

  void say(String event, Object? data, {String? channel}) => server.add(
    jsonEncode({
      'event': event,
      'data': data is String ? data : jsonEncode(data),
      if (channel != null) 'channel': channel,
    }),
  );
}

Future<void> settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the socket answers pings and stops when the server refuses it', () async {
    final ws = FakeWs();
    final socket = PusherSocket.test((_) => ws);
    final got = <PusherMessage>[];
    socket.messages.listen(got.add);
    socket.open(Uri.parse('wss://ws.example.com/app/k'));
    ws.say('pusher:connection_established', {'socket_id': '1.2'});
    ws.say('pusher:ping', {});
    ws.say('message.sent', '{"id":4}', channel: 'private-chat.conversation.5');
    await settle();
    expect(socket.socketId, '1.2');
    expect(ws.sink.sent.single['event'], 'pusher:pong');
    expect(got.single.data, {'id': 4});
    ws.say('pusher:error', {'code': 4001, 'message': 'App key not found'});
    await settle();
    expect(socket.socketId, isNull);
  });

  test('a conversation subscribes with the API and hears messages and typing', () async {
    final asked = <String>[];
    final client = MockClient((req) async {
      asked.add(req.url.path);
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
      if (req.url.path.endsWith('chat/presence')) return http.Response('{}', 200);
      final body = jsonDecode(req.body) as Map;
      expect(body['socket_id'], '1.2');
      if ('${body['channel_name']}'.startsWith('presence-')) {
        return http.Response(jsonEncode({'auth': 'k:p', 'channel_data': '{"user_id":7}'}), 200);
      }
      expect(body['channel_name'], 'private-chat.conversation.5');
      return http.Response(jsonEncode({'auth': 'k:sig'}), 200);
    });
    final ws = FakeWs();
    Uri? dialed;
    final api = WorshipApi(client);
    final repo = ChatRealtimeRepositoryImpl(
      ChatRealtimeRemoteDataSource(
        api,
        MemberChatRemoteDataSource(api),
        PusherSocket.test((uri) {
          dialed = uri;
          return ws;
        }),
      ),
    );
    final events = <ChatLiveEvent>[];
    repo.watchConversation(5).listen(events.add);
    await settle();
    expect(dialed?.toString(), startsWith('wss://ws.example.com:443/app/k?protocol=7'));
    expect(
      asked.where((p) => p.endsWith('chat/presence')),
      hasLength(1),
      reason: 'opening the chat marks the member as seen now (últ. vez)',
    );

    ws.say('pusher:connection_established', {'socket_id': '1.2'});
    await settle();
    expect(asked.last, endsWith('broadcasting/auth'));
    final subscribes = ws.sink.sent.where((m) => m['event'] == 'pusher:subscribe');
    expect(subscribes.map((m) => m['data']), containsAll([
      {'auth': 'k:sig', 'channel': 'private-chat.conversation.5'},
      // Sitting among its viewers: no push for this chat while it is open.
      {'auth': 'k:p', 'channel': 'presence-chat.viewers.5', 'channel_data': '{"user_id":7}'},
    ]));
    expect(repo.isLive, isTrue);

    const channel = 'private-chat.conversation.5';
    ws.say('message.sent', '{"id":9}', channel: channel);
    ws.say('client-typing', {'memberId': 9, 'name': 'Ana Ruiz', 'isTyping': true}, channel: channel);
    ws.say('client-typing', {'userId': 3, 'isTyping': false}, channel: channel);
    ws.say('message.sent', '{"id":1}', channel: 'private-chat.conversation.6');
    await settle();
    expect(events[0], isA<ChatChanged>());
    final typing = events[1] as ChatTyping;
    expect([typing.who, typing.name, typing.typing], ['m9', 'Ana Ruiz', true]);
    expect((events[2] as ChatTyping).who, 'u3');
    expect(events, hasLength(3));
    ws.say('pusher_internal:subscription_succeeded', {}, channel: channel);
    await settle();
    expect(events.last, isA<ChatChanged>(), reason: 'catch up after reconnecting');

    repo.sendTyping(5, memberId: 1, name: 'Juan', typing: true);
    expect(ws.sink.sent.last, {
      'event': 'client-typing',
      'data': {'memberId': 1, 'name': 'Juan', 'isTyping': true},
      'channel': channel,
    });
  });

  test('the conversation shows who writes and refreshes on events', () async {
    final repo = FakeRepo()..newestFirst = [m(1)];
    final live = FakeRealtime();
    final p = build(repo, live);
    await p.open(3);
    live.conversation.add(const ChatTyping(memberId: 9, name: 'Ana Ruiz', typing: true));
    await settle();
    expect(p.typers, ['Ana Ruiz']);

    repo.newestFirst = [m(2), m(1)];
    expect(p.messages.map((e) => e.id), [1], reason: 'only events refresh');
    live.conversation.add(const ChatChanged());
    await settle();
    expect(p.messages.map((e) => e.id), [1, 2]);

    live.conversation.add(const ChatTyping(memberId: 9, typing: false));
    await settle();
    expect(p.typers, isEmpty);
    p.typing(true, memberId: 7, name: 'Yo');
    expect(live.sent, [true]);
    p.dispose();
  });

  test('typing is signalled once, then again only while it goes on', () async {
    final sent = <bool>[];
    final signal = TypingSignal(
      sent.add,
      every: const Duration(milliseconds: 80),
      idle: const Duration(milliseconds: 150),
    );
    signal.changed('h');
    signal.changed('ho');
    expect(sent, [true]);
    await Future<void>.delayed(const Duration(milliseconds: 90));
    signal.changed('hol');
    expect(sent, [true, true]);
    signal.changed('');
    expect(sent, [true, true, false]);
    signal.changed('a');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(sent, [true, true, false, true, false]);
  });

  test('someone is online while their app sits in their presence channel', () async {
    final client = MockClient((req) async {
      if (req.url.path.endsWith('chat/settings')) {
        return http.Response(jsonEncode({
          'data': {'realtime': {'key': 'k', 'host': 'ws.example.com', 'port': 443, 'scheme': 'https'}},
        }), 200);
      }
      return http.Response(jsonEncode({'auth': 'k:p', 'channel_data': '{"user_id":8}'}), 200);
    });
    final ws = FakeWs();
    final api = WorshipApi(client);
    final repo = ChatRealtimeRepositoryImpl(
      ChatRealtimeRemoteDataSource(api, MemberChatRemoteDataSource(api), PusherSocket.test((_) => ws)),
    );
    final seen = <bool>[];
    repo.watchOnline(4).listen(seen.add);
    await settle();
    ws.say('pusher:connection_established', {'socket_id': '1.2'});
    await settle();
    const channel = 'presence-member.online.4';
    ws.say('pusher_internal:subscription_succeeded', {'presence': {'ids': ['8'], 'count': 1}}, channel: channel);
    ws.say('pusher_internal:member_added', {'user_id': 4}, channel: channel);
    ws.say('pusher_internal:member_added', {'user_id': 9}, channel: channel);
    ws.say('pusher_internal:member_removed', {'user_id': '4'}, channel: channel);
    await settle();
    expect(seen, [false, true, false]);
  });
}

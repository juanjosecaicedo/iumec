import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/data/models/worship_chat_models.dart';
import 'package:iumec/domain/entities/chat_mention.dart';
import 'package:iumec/domain/entities/chat_reaction.dart';
import 'package:iumec/domain/entities/worship_chat_conversation.dart';
import 'package:iumec/domain/entities/worship_chat_message.dart';
import 'package:iumec/domain/entities/worship_upload.dart';
import 'package:iumec/domain/entities/chat_realtime.dart';
import 'package:iumec/domain/repositories/chat_realtime_repository.dart';
import 'package:iumec/domain/repositories/worship_chat_repository.dart';
import 'package:iumec/domain/usecases/delete_worship_chat_message_usecase.dart';
import 'package:iumec/domain/usecases/delete_worship_chat_usecase.dart';
import 'package:iumec/domain/usecases/edit_worship_chat_message_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_chat_messages_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_chats_usecase.dart';
import 'package:iumec/domain/usecases/mark_worship_chat_read_usecase.dart';
import 'package:iumec/domain/usecases/send_chat_typing_usecase.dart';
import 'package:iumec/domain/usecases/send_worship_chat_message_usecase.dart';
import 'package:iumec/domain/usecases/watch_chat_conversation_usecase.dart';
import 'package:iumec/domain/usecases/watch_chat_inbox_usecase.dart';
import 'package:iumec/domain/entities/member_profile.dart';
import 'package:iumec/presentation/providers/member_session_provider.dart';
import 'package:iumec/presentation/screens/worship/worship_chat_screen.dart';
import 'package:provider/provider.dart';
import 'package:iumec/presentation/providers/worship_chats_provider.dart';
import 'package:iumec/presentation/providers/worship_conversation_provider.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chat_day_separator.dart';
import 'package:iumec/presentation/widgets/worship/chat/plan_chat_tab.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chats_tab.dart';

Map<String, dynamic> msgJson(
  int id,
  String body, {
  String type = 'text',
  int senderId = 7,
  String who = 'member',
  String? senderLabel,
  List attachments = const [],
}) => {
  'id': id,
  'conversation_id': 3,
  'sender_id': who == 'user' ? senderId : null,
  'sender_member_id': who == 'member' ? senderId : null,
  'sender': type == 'system'
      ? null
      : {
          'type': who,
          'id': senderId,
          'name': 'Pablo Ríos',
          'avatar': null,
          'color': '#fff',
        },
  'sender_label': senderLabel,
  'body': body,
  'type': type,
  'metadata': null,
  'attachments': attachments,
  'is_read': false,
  'created_at': '2026-12-01T10:00:00+00:00',
};

class FakeRepo implements WorshipChatRepository {
  List<WorshipChatConversation> chats = [];
  List<WorshipChatMessage> newestFirst = [];
  bool failSend = false;
  Object? chatsError;
  int reads = 0;
  int sends = 0;

  @override
  Future<List<WorshipChatConversation>> getConversations() async {
    if (chatsError != null) throw chatsError!;
    return chats;
  }

  @override
  Future<WorshipChatConversation> openSubject(String t, int id) async =>
      chats.first;

  @override
  Future<WorshipChatMessagesPage> getMessages(
    int c, {
    int? beforeId,
    int perPage = 30,
    int? fromId,
  }) async {
    fromIds.add(fromId);
    final list = newestFirst
        .where((m) => beforeId == null || m.id < beforeId)
        .where((m) => fromId == null || m.id >= fromId)
        .take(fromId == null ? 2 : 300)
        .toList();
    return WorshipChatMessagesPage(list, hasMore: list.length == 2);
  }

  List<int> deleted = [];
  List<WorshipUpload> sentFiles = [];

  int? repliedTo;
  int? sentSticker;
  final fromIds = <int?>[];

  @override
  Future<WorshipChatMessage> sendMessage(
    int c,
    String body, {
    List<WorshipUpload> files = const [],
    int? replyToId,
    int? stickerId,
    List<ChatMention> mentions = const [],
  }) async {
    sends++;
    sentFiles = files;
    sentMentions = mentions;
    repliedTo = replyToId;
    sentSticker = stickerId;
    if (failSend) throw const NetworkFailure();
    return WorshipChatMessage(
      id: 100 + sends,
      senderType: 'member',
      senderId: 7,
      senderName: 'Yo',
      body: body,
      hasAttachment: false,
      createdAt: DateTime.now(),
      mentions: mentions,
    );
  }

  final edits = <String>[];

  @override
  Future<WorshipChatMessage> editMessage(int c, int messageId, String body, {List<ChatMention>? mentions}) async {
    if (failSend) throw const ForbiddenFailure('No se puede editar');
    edits.add(body);
    editedMentions = mentions;
    return WorshipChatMessageModel.tryFromJson({
      ...msgJson(messageId, body),
      'edited_at': '2026-12-22T21:00:00Z',
      'can_edit': true,
    })!;
  }

  @override
  Future<void> deleteMessage(
    int c,
    int messageId, {
    required bool forEveryone,
  }) async {
    if (failSend) throw const ForbiddenFailure('No');
    deleted.add(messageId);
  }

  @override
  Future<void> markRead(int c) async => reads++;

  List<ChatMention> sentMentions = const [];
  List<ChatMention>? editedMentions;
  List<ChatMention> people = const [];
  int mentionableAsks = 0;

  @override
  Future<List<ChatMention>> mentionable(int c) async {
    mentionableAsks++;
    return people;
  }

  final deletedChats = <int>[];
  bool failDelete = false;

  @override
  Future<void> deleteConversation(int c) async {
    if (failDelete) throw const NetworkFailure();
    deletedChats.add(c);
  }

  final reacted = <String?>[];

  @override
  Future<List<ChatReaction>> react(int c, int messageId, String? emoji) async {
    reacted.add(emoji);
    if (failSend) throw const NetworkFailure();
    return [
      if (emoji != null)
        ChatReaction(emoji: emoji, senderType: 'member', senderId: 7, name: 'Yo'),
    ];
  }
}

class FakeSession extends ChangeNotifier implements MemberSessionProvider {
  @override
  MemberProfile? get profile => const MemberProfile(
    id: 7,
    firstName: 'Yo',
    lastName: 'Mismo',
    fullName: 'Yo Mismo',
    documentNumber: '1',
  );

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

WorshipChatMessage m(int id) =>
    WorshipChatMessageModel.tryFromJson(msgJson(id, 'm$id'))!;

/// The chat's WebSocket, driven by the test.
class FakeRealtime implements ChatRealtimeRepository {
  final conversation = StreamController<ChatLiveEvent>.broadcast();
  final inbox = StreamController<void>.broadcast();
  final sent = <bool>[];
  @override
  bool isLive = false;

  @override
  Stream<ChatLiveEvent> watchConversation(int conversationId) =>
      conversation.stream;

  @override
  Stream<void> watchInbox(int memberId) => inbox.stream;

  final online = StreamController<bool>.broadcast();
  final stayed = <int>[];

  @override
  Stream<bool> watchOnline(int memberId) => online.stream;

  @override
  Stream<void> stayOnline(int memberId) {
    stayed.add(memberId);
    return const Stream.empty();
  }

  @override
  void sendTyping(
    int conversationId, {
    required int memberId,
    required String name,
    required bool typing,
  }) => sent.add(typing);
}

WorshipConversationProvider build(FakeRepo r, [FakeRealtime? live]) =>
    WorshipConversationProvider(
      GetWorshipChatMessagesUseCase(r),
      SendWorshipChatMessageUseCase(r),
      MarkWorshipChatReadUseCase(r),
      DeleteWorshipChatMessageUseCase(r),
      WatchChatConversationUseCase(live ?? FakeRealtime()),
      SendChatTypingUseCase(live ?? FakeRealtime()),
      EditWorshipChatMessageUseCase(r),
    );

WorshipChatsProvider chatsProvider(FakeRepo r, [FakeRealtime? live]) =>
    WorshipChatsProvider(
      GetWorshipChatsUseCase(r),
      WatchChatInboxUseCase(live ?? FakeRealtime()),
      DeleteWorshipChatUseCase(r),
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es', null);
    await initializeDateFormatting('en', null);
  });

  test('models parse plain chat resources, system notices, label and meta', () {
    final sys = WorshipChatMessageModel.tryFromJson(
      msgJson(1, 'Lucía Pardo rechazó Coros', type: 'system', senderLabel: 'X'),
    )!;
    expect(sys.isSystem, isTrue);
    expect(sys.senderId, isNull);
    expect(sys.senderLabel, isNull);
    expect(sys.isMine(7), isFalse);
    expect(sys.body, 'Lucía Pardo rechazó Coros');
    final labeled = WorshipChatMessageModel.tryFromJson(
      msgJson(4, 'Listo', senderId: 9, senderLabel: 'Programa'),
    )!;
    expect(labeled.senderLabel, 'Programa');
    final a = WorshipChatMessageModel.tryFromJson(
      msgJson(
        2,
        '',
        attachments: [
          {'id': 1},
        ],
      ),
    )!;
    expect(a.hasAttachment, isTrue);
    expect(a.isMine(7), isTrue);
    expect(
      WorshipChatMessageModel.tryFromJson(
        msgJson(3, 'x', who: 'user'),
      )!.isMine(7),
      isFalse,
    );
    final c = WorshipChatConversationModel.fromJson({
      'id': 3,
      'name': 'Culto dominical',
      'unread_count': 2,
      'last_message_at': '2026-12-01T10:00:00+00:00',
      'latest_message': msgJson(9, 'hola'),
      'subject': {
        'type': 'worship_plan',
        'id': 5,
        'meta': {'starts_at': '2026-12-06 10:00:00', 'people_count': 6},
      },
    });
    expect(c.unreadCount, 2);
    expect(c.latestMessage!.body, 'hola');
    expect(c.subject!.isPlan, isTrue);
    expect(c.subject!.meta!.peopleCount, 6);
    expect(c.subject!.meta!.startsAt, DateTime(2026, 12, 6, 10));
    final page = WorshipChatMessageModel.page({
      'data': [msgJson(2, 'a'), msgJson(1, 'b')],
    }, 2);
    expect(page.hasMore, isTrue);
  });

  test(
    'conversation provider loads, paginates backwards and marks read',
    () async {
      final repo = FakeRepo()..newestFirst = [m(5), m(4), m(3), m(2), m(1)];
      final p = build(repo);
      await p.open(3);
      expect(p.messages.map((e) => e.id), [4, 5]);
      expect(repo.reads, 1);
      await p.loadOlder();
      expect(p.messages.map((e) => e.id), [2, 3, 4, 5]);
    },
  );

  test('send is optimistic, fails and retries', () async {
    final repo = FakeRepo()..failSend = true;
    final p = build(repo);
    await p.open(3);
    await p.send('hola', memberId: 7, name: 'Yo');
    expect(p.messages.single.status, WorshipChatMessageStatus.failed);
    repo.failSend = false;
    await p.retry(p.messages.single);
    expect(p.messages.single.status, WorshipChatMessageStatus.sent);
    expect(p.messages.single.id, greaterThan(0));
  });

  test('poll appends new messages without duplicates', () async {
    final repo = FakeRepo()..newestFirst = [m(2), m(1)];
    final p = build(repo);
    await p.open(3);
    repo.newestFirst = [m(3), m(2), m(1)];
    await p.poll();
    await p.poll();
    expect(p.messages.map((e) => e.id), [1, 2, 3]);
  });

  test('chats provider exposes error', () async {
    final repo = FakeRepo()..chatsError = const NetworkFailure();
    final p = chatsProvider(repo);
    await p.load();
    expect(p.error, isNotNull);
  });

  testWidgets('chats tab lists conversations and shows empty state', (
    tester,
  ) async {
    final repo = FakeRepo()
      ..chats = [
        WorshipChatConversation(
          id: 3,
          name: null,
          unreadCount: 2,
          lastMessageAt: DateTime.now(),
          latestMessage: WorshipChatMessageModel.tryFromJson(
            msgJson(
              9,
              '',
              attachments: [
                {'id': 1},
              ],
            ),
          ),
        ),
      ];
    final p = chatsProvider(repo);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        home: WorshipChatsTab(provider: p),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Conversation'), findsOneWidget);
    expect(find.text('Pablo: Attachment'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    repo.chats = [];
    await p.load();
    await tester.pumpAndSettle();
    expect(find.text('You have no chats yet'), findsOneWidget);
  });

  testWidgets('plan chat shows no-access state on 404', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        home: Scaffold(
          body: PlanChatTab(
            planId: 1,
            title: 'Culto',
            opener: (_) async => throw const NotFoundFailure('x'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('You do not have access to this service\'s chat'),
      findsOneWidget,
    );
  });

  testWidgets('chat screen shows bubbles, separators and sends text', (
    tester,
  ) async {
    final repo = FakeRepo()..newestFirst = [m(2), m(1)];
    final p = build(repo);
    await tester.pumpWidget(
      ChangeNotifierProvider<MemberSessionProvider>.value(
        value: FakeSession() as MemberSessionProvider,
        child: MaterialApp(
          locale: const Locale('es'),
          home: WorshipChatScreen(conversationId: 3, provider: p),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Conversation'), findsOneWidget);
    expect(find.text('m1'), findsOneWidget);
    // One day separator: the fixtures' messages are from the same day.
    expect(find.byType(WorshipChatDaySeparator), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'hola');
    await tester.tap(find.byTooltip('Send'));
    await tester.pump();
    await tester.pump();
    expect(find.text('hola'), findsOneWidget);
    expect(repo.sends, 1);
    await tester.pumpWidget(const SizedBox());
    p.dispose();
  });

  testWidgets(
    'chat screen shows meta line, plan button, label and system pill',
    (tester) async {
      final repo = FakeRepo()
        ..newestFirst = [
          WorshipChatMessageModel.tryFromJson(
            msgJson(2, 'Lucía Pardo rechazó Coros', type: 'system'),
          )!,
          WorshipChatMessageModel.tryFromJson(
            msgJson(
              1,
              'Ensayo el sábado',
              senderId: 9,
              senderLabel: 'Programa',
            ),
          )!,
        ];
      final p = build(repo);
      final subject = WorshipChatSubject(
        type: 'worship_plan',
        id: 5,
        meta: WorshipChatSubjectMeta(
          startsAt: DateTime(2026, 12, 6, 10),
          peopleCount: 6,
        ),
      );
      await tester.pumpWidget(
        ChangeNotifierProvider<MemberSessionProvider>.value(
          value: FakeSession() as MemberSessionProvider,
          child: MaterialApp(
            locale: const Locale('es'),
            home: WorshipChatScreen(
              conversationId: 3,
              title: 'Culto dominical',
              subject: subject,
              provider: p,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Culto dominical'), findsOneWidget);
      expect(find.textContaining('6 people'), findsOneWidget);
      expect(find.byTooltip('View the schedule'), findsOneWidget);
      // The sender's tag "Programa", translated.
      expect(find.text('Scheduler'), findsOneWidget);
      expect(find.text('Lucía Pardo rechazó Coros'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      p.dispose();
    },
  );

  testWidgets('plan chat tab shows meta header and hides plan button', (
    tester,
  ) async {
    final repo = FakeRepo()..newestFirst = [m(1)];
    final p = build(repo);
    await tester.pumpWidget(
      ChangeNotifierProvider<MemberSessionProvider>.value(
        value: FakeSession() as MemberSessionProvider,
        child: MaterialApp(
          locale: const Locale('es'),
          home: Scaffold(
            body: PlanChatTab(
              planId: 5,
              title: 'Culto dominical',
              opener: (_) async => WorshipChatConversation(
                id: 3,
                name: 'Culto dominical',
                unreadCount: 0,
                lastMessageAt: null,
                latestMessage: null,
                subject: WorshipChatSubject(
                  type: 'worship_plan',
                  id: 5,
                  meta: WorshipChatSubjectMeta(
                    startsAt: DateTime(2026, 12, 6, 10),
                    peopleCount: 1,
                  ),
                ),
              ),
              providerBuilder: () => p,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('1 person'), findsOneWidget);
    expect(find.byTooltip('View the schedule'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    p.dispose();
  });
}

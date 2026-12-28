import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/core/utils/chat_format.dart';
import 'package:iumec/data/models/chat_poll_model.dart';
import 'package:iumec/data/models/worship_chat_models.dart';
import 'package:iumec/domain/entities/chat_poll.dart';
import 'package:iumec/domain/entities/chat_realtime.dart';
import 'package:iumec/domain/entities/worship_chat_message.dart';
import 'package:iumec/domain/repositories/chat_polls_repository.dart';
import 'package:iumec/domain/usecases/chat_polls_usecase.dart';
import 'package:iumec/domain/usecases/delete_worship_chat_message_usecase.dart';
import 'package:iumec/domain/usecases/edit_worship_chat_message_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_chat_messages_usecase.dart';
import 'package:iumec/domain/usecases/mark_worship_chat_read_usecase.dart';
import 'package:iumec/domain/usecases/react_to_worship_chat_message_usecase.dart';
import 'package:iumec/domain/usecases/send_chat_typing_usecase.dart';
import 'package:iumec/domain/usecases/send_worship_chat_message_usecase.dart';
import 'package:iumec/domain/usecases/watch_chat_conversation_usecase.dart';
import 'package:iumec/presentation/providers/worship_conversation_provider.dart';
import 'package:iumec/presentation/widgets/worship/chat/format/chat_formatted_text.dart';
import 'package:iumec/presentation/widgets/worship/chat/pins/chat_pinned_bar.dart';
import 'package:material_ui/material_ui.dart';
import '../worship/chat/worship_chat_test.dart';

const pollJson = {
  'id': 4,
  'question': '¿Qué día ensayamos?',
  'allows_multiple': false,
  'options': [
    {'id': 10, 'text': 'Martes', 'votes': [{'type': 'member', 'id': 9, 'name': 'Ana'}]},
    {'id': 11, 'text': 'Jueves', 'votes': []},
  ],
};

class FakePolls implements ChatPollsRepository {
  bool fail = false;
  final voted = <List<int>>[];
  ChatPins pinsNow = const ChatPins(canPin: true, pinned: [ChatPin(id: 1, type: 'text', body: 'Hola *todos*')]);

  @override
  Future<ChatPoll> vote(int c, int messageId, List<int> optionIds) async {
    voted.add(optionIds);
    if (fail) throw const NetworkFailure();
    return ChatPollModel.poll(pollJson)!.withVote(optionIds, memberId: 7, name: 'Yo');
  }

  @override
  Future<ChatPins> pins(int c) async => pinsNow;

  @override
  Future<ChatPins> pin(int c, int m, ChatPinDuration? d) async => pinsNow = const ChatPins(canPin: true);

  @override
  Future<WorshipChatMessage> createPoll(int c, String q, List<String> o, bool multiple) async =>
      WorshipChatMessageModel.tryFromJson({...msgJson(50, q, type: 'poll'), 'poll': pollJson})!;
}

WorshipConversationProvider polling(FakeRepo r, FakePolls polls, [FakeRealtime? live]) => WorshipConversationProvider(
  GetWorshipChatMessagesUseCase(r),
  SendWorshipChatMessageUseCase(r),
  MarkWorshipChatReadUseCase(r),
  DeleteWorshipChatMessageUseCase(r),
  WatchChatConversationUseCase(live ?? FakeRealtime()),
  SendChatTypingUseCase(live ?? FakeRealtime()),
  EditWorshipChatMessageUseCase(r),
  ReactToWorshipChatMessageUseCase(r),
  ChatPollsUseCase(polls),
);

WorshipChatMessage pollMessage() =>
    WorshipChatMessageModel.tryFromJson({...msgJson(1, '¿Qué día ensayamos?', type: 'poll'), 'poll': pollJson})!;

void main() {
  setUpAll(() => initializeDateFormatting('en', null));

  test('WhatsApp formatting, and markers touching letters do not count', () {
    final spans = parseChatSpans('El *domingo* _todos_ ~no~ `Re` ```X-1```');
    expect([for (final s in spans) s.style].where((s) => s != ChatSpanStyle.plain),
        [ChatSpanStyle.bold, ChatSpanStyle.italic, ChatSpanStyle.strike, ChatSpanStyle.code, ChatSpanStyle.mono]);
    expect(parseChatSpans('2*3*4 y snake_case_x').single.style, ChatSpanStyle.plain);
    final lines = parseChatLines('1. Uno\n- Dos\n> cita');
    expect([for (final l in lines) l.kind], [ChatLineKind.number, ChatLineKind.bullet, ChatLineKind.quote]);
    expect(chatPlainText('Hola *mundo*\n- a'), 'Hola mundo\n• a');
  });

  test('a poll comes with its options and who voted', () {
    final poll = pollMessage().poll!;
    expect(poll.voters, 1);
    expect(poll.options.first.votes.single.name, 'Ana');
    expect(poll.toggle([], 11), [11]);
    expect(poll.toggle([10], 11), [11], reason: 'one answer replaces the earlier one');
    expect(poll.toggle([11], 11), isEmpty, reason: 'tapping again takes the vote back');
  });

  test('a vote shows at once, and a refused one is put back', () async {
    final repo = FakeRepo()..newestFirst = [pollMessage()];
    final polls = FakePolls();
    final p = polling(repo, polls);
    await p.open(3);
    await p.vote(p.messages.single, 11, memberId: 7, name: 'Yo');
    expect(polls.voted.last, [11]);
    expect(p.messages.single.poll!.mine(7), [11]);
    polls.fail = true;
    expect(await p.vote(p.messages.single, 10, memberId: 7, name: 'Yo'), isNotNull);
    expect(p.messages.single.poll!.mine(7), [11]);
  });

  test('pins load with the chat, change live, and votes arrive live', () async {
    final live = FakeRealtime();
    final repo = FakeRepo()..newestFirst = [pollMessage()];
    final p = polling(repo, FakePolls(), live);
    await p.open(3);
    await Future<void>.delayed(Duration.zero);
    expect(p.pins.canPin, isTrue);
    expect(p.pins.has(1), isTrue);
    live.conversation.add(const ChatPinsChanged([]));
    live.conversation.add(ChatPollChanged(1, ChatPollModel.poll(pollJson)!.withVote([10], memberId: 8, name: 'Beto')));
    await Future<void>.delayed(Duration.zero);
    expect(p.pins.pinned, isEmpty);
    expect(p.messages.single.poll!.voters, 2);
  });

  testWidgets('formatted text and the pinned bar', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Column(children: [
          ChatPinnedBar(pinned: [ChatPin(id: 1, type: 'text', body: 'Ensayo *sábado*')]),
          ChatFormattedText('- Bienvenida\n> cita', style: TextStyle(fontSize: 15)),
        ]),
      ),
    ));
    expect(find.text('Pinned message'), findsOneWidget);
    expect(find.text('Ensayo sábado'), findsOneWidget);
    expect(find.text('•'), findsOneWidget);
  });
}

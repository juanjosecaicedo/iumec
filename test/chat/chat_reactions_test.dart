import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iumec/data/models/worship_chat_models.dart';
import 'package:iumec/domain/entities/chat_reaction.dart';
import 'package:iumec/domain/entities/chat_realtime.dart';
import 'package:iumec/domain/usecases/delete_worship_chat_message_usecase.dart';
import 'package:iumec/domain/usecases/edit_worship_chat_message_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_chat_messages_usecase.dart';
import 'package:iumec/domain/usecases/mark_worship_chat_read_usecase.dart';
import 'package:iumec/domain/usecases/react_to_worship_chat_message_usecase.dart';
import 'package:iumec/domain/usecases/send_chat_typing_usecase.dart';
import 'package:iumec/domain/usecases/send_worship_chat_message_usecase.dart';
import 'package:iumec/domain/usecases/watch_chat_conversation_usecase.dart';
import 'package:iumec/presentation/providers/worship_conversation_provider.dart';
import 'package:iumec/presentation/widgets/worship/chat/reactions/chat_message_overlay.dart';
import 'package:iumec/presentation/widgets/worship/chat/reactions/chat_reaction_chips.dart';
import 'package:material_ui/material_ui.dart';
import '../worship/chat/worship_chat_test.dart';

WorshipConversationProvider reacting(FakeRepo r, [FakeRealtime? live]) =>
    WorshipConversationProvider(
      GetWorshipChatMessagesUseCase(r),
      SendWorshipChatMessageUseCase(r),
      MarkWorshipChatReadUseCase(r),
      DeleteWorshipChatMessageUseCase(r),
      WatchChatConversationUseCase(live ?? FakeRealtime()),
      SendChatTypingUseCase(live ?? FakeRealtime()),
      EditWorshipChatMessageUseCase(r),
      ReactToWorshipChatMessageUseCase(r),
    );

const ana = ChatReaction(emoji: '❤️', senderType: 'member', senderId: 9, name: 'Ana');

void main() {
  setUpAll(() => initializeDateFormatting('en', null));
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('reactions come with the message and group by emoji', () {
    final message = WorshipChatMessageModel.tryFromJson({
      ...msgJson(1, 'Hola'),
      'reactions': [
        {'emoji': '🙏', 'type': 'member', 'id': 9, 'name': 'Ana'},
        {'emoji': '🙏', 'type': 'user', 'id': 2, 'name': 'Pastor'},
        {'emoji': '❤️', 'type': 'member', 'id': 7, 'name': 'Yo'},
      ],
    })!;
    final groups = groupChatReactions(message.reactions);
    expect(groups.first.emoji, '🙏');
    expect(groups.first.count, 2);
    expect(message.reactionOf(7), '❤️');
    expect(message.reactionOf(9), '🙏');
  });

  test('one emoji per person: picking it again takes it back', () async {
    final repo = FakeRepo()..newestFirst = [m(1)];
    final p = reacting(repo);
    await p.open(3);
    await p.react(p.messages.single, '🙏', memberId: 7, name: 'Yo');
    expect(p.messages.single.reactionOf(7), '🙏');
    await p.react(p.messages.single, '🙏', memberId: 7, name: 'Yo');
    expect(repo.reacted, ['🙏', null]);
    expect(p.messages.single.reactions, isEmpty);
  });

  test('a refused reaction is put back and live ones are shown', () async {
    final live = FakeRealtime();
    final repo = FakeRepo()..newestFirst = [m(1)];
    final p = reacting(repo, live);
    await p.open(3);
    repo.failSend = true;
    expect(await p.react(p.messages.single, '😂', memberId: 7, name: 'Yo'), isNotNull);
    expect(p.messages.single.reactions, isEmpty);
    live.conversation.add(const ChatReacted(1, [ana]));
    await Future<void>.delayed(Duration.zero);
    expect(p.messages.single.reactions.single.name, 'Ana');
  });

  testWidgets('the pill shows the emojis and the total', (tester) async {
    final message = m(1).withReactions(const [
      ana,
      ChatReaction(emoji: '🙏', senderType: 'member', senderId: 7, name: 'Yo'),
    ]);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Center(child: ChatReactionChips(message: message, memberId: 7))),
    ));
    expect(find.text('2'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Reactions: ')), findsOneWidget);
  });

  testWidgets('a long press shows the reactions over the options', (tester) async {
    ChatOverlayPick<String>? pick;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => pick = await showChatMessageOverlay<String>(
            context,
            message: m(1),
            mine: false,
            myEmoji: null,
            items: const [ChatOverlayItem('reply', Icons.reply, 'Responder')],
          ),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Reply'), findsOneWidget);
    await tester.tap(find.byTooltip('React with 🙏'));
    await tester.pumpAndSettle();
    expect(pick?.emoji, '🙏');
  });
}

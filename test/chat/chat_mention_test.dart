import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/utils/chat_mentions.dart';
import 'package:iumec/data/models/worship_chat_models.dart';
import 'package:iumec/domain/entities/chat_mention.dart';
import 'package:iumec/presentation/providers/worship_conversation_provider.dart';
import 'package:iumec/presentation/widgets/worship/chat/format/chat_formatted_text.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chat_composer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../worship/chat/worship_chat_test.dart';

const ana = ChatMention(type: 'member', id: 9, name: 'Ana Pérez');
const beto = ChatMention(type: 'member', id: 10, name: 'Beto Ruiz');

void main() {
  test('typing @ finds people by first or last name, without accents', () {
    expect(chatMentionQuery('Hola @pe', 8), (start: 5, query: 'pe'));
    expect(chatMentionQuery('correo@x', 8), isNull, reason: 'an @ inside a word is not a mention');
    expect(matchChatMentions([ana, beto], 'pe'), [ana]);
    expect(matchChatMentions([ana, beto], ''), [ana, beto]);
    expect(insertChatMention('Hola @pe', 5, 8, 'Ana Pérez'), (text: 'Hola @Ana Pérez ', caret: 16));
  });

  test('a mention counts while its @Name stays in the text', () {
    final pieces = splitChatMentions('Hola @Ana Pérez y @Beto', [ana, beto]);
    expect([for (final p in pieces) p.mention?.id], [null, 9, null]);
    expect(keptChatMentions('Hola @Ana Pérez', [ana, beto, ana]), [ana]);
  });

  test('messages and chats come with their mentions', () {
    final message = WorshipChatMessageModel.tryFromJson({
      ...msgJson(1, '@Ana Pérez hola'),
      'mentions': [{'type': 'member', 'id': 9, 'name': 'Ana Pérez'}],
    })!;
    expect(message.mentions.single.id, 9);
    final everyone = WorshipChatMessageModel.tryFromJson({
      ...msgJson(2, '@todos ensayo'),
      'mentions': [{'type': 'all', 'id': 0, 'name': 'todos'}],
    })!;
    expect(everyone.mentions.single.isEveryone, isTrue);
    expect(splitChatMentions(everyone.body, everyone.mentions).first.mention?.isEveryone, isTrue);
    final chat = WorshipChatConversationModel.fromJson({'id': 3, 'unread_count': 2, 'unread_mentions': 1});
    expect(chat.unreadMentions, 1);
  });

  test('sending keeps only the people still named, and the list is asked once', () async {
    final repo = FakeRepo()..people = [ana, beto];
    final p = build(repo);
    await p.open(3);
    expect(await p.mentionable(), [ana, beto]);
    await p.mentionable();
    expect(repo.mentionableAsks, 1);

    await p.send('Hola @Ana Pérez', memberId: 7, name: 'Yo', mentions: [ana, beto]);
    expect(repo.sentMentions, [ana]);
    expect(p.messages.last.mentions, [ana]);
  });

  testWidgets('typing @ opens the people of the group and picking one names them', (tester) async {
    final repo = FakeRepo()..people = [ana, beto];
    final p = build(repo);
    await p.open(3);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ChangeNotifierProvider<WorshipConversationProvider>.value(
          value: p,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: WorshipChatComposer(onSend: (t, files, mentions) => p.send(t, memberId: 7, name: 'Yo', mentions: mentions)),
          ),
        ),
      ),
    ));
    await tester.enterText(find.byType(TextField), 'Hola @an');
    await tester.pumpAndSettle();
    expect(find.text('Ana Pérez'), findsOneWidget);
    expect(find.text('Beto Ruiz'), findsNothing);

    await tester.tap(find.text('Ana Pérez'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Hola @Ana Pérez ');

    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(repo.sentMentions, [ana]);
  });

  testWidgets('a mention in a message opens the member', (tester) async {
    int? opened;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ChatFormattedText('Hola @Ana Pérez', style: const TextStyle(fontSize: 15), mentions: const [ana], onOpenMember: (id) => opened = id),
      ),
    ));
    await tester.tapOnText(find.textRange.ofSubstring('@Ana Pérez'));
    expect(opened, 9);
  });
}

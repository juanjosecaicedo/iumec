import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iumec/domain/entities/worship_chat_conversation.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chats_tab.dart';
import 'package:material_ui/material_ui.dart';
import '../worship/chat/worship_chat_test.dart';

WorshipChatConversation chat(int id, String name) =>
    WorshipChatConversation(id: id, name: name, unreadCount: 0, lastMessageAt: DateTime.now(), latestMessage: null);

Future<FakeRepo> openChats(WidgetTester tester, List<WorshipChatConversation> chats) async {
  final repo = FakeRepo()..chats = chats;
  await tester.pumpWidget(MaterialApp(locale: const Locale('es'), home: WorshipChatsTab(provider: chatsProvider(repo))));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  setUpAll(() => initializeDateFormatting('en', null));

  test('deleted chats leave the list at once, and refused ones come back', () async {
    final repo = FakeRepo()..chats = [chat(3, 'Ana'), chat(4, 'Beto'), chat(5, 'Carla')];
    final p = chatsProvider(repo);
    await p.load();

    expect(await p.deleteAll([3, 5]), isNull);
    expect(repo.deletedChats, [3, 5]);
    expect(p.items.map((c) => c.id), [4]);

    repo.failDelete = true;
    expect(await p.deleteAll([4]), isNotNull);
    expect(p.items.map((c) => c.id), [4]);
  });

  testWidgets('holding a chat picks it, as in WhatsApp, and the bin deletes it', (tester) async {
    final repo = await openChats(tester, [chat(3, 'Ana Perez'), chat(4, 'Beto Ruiz')]);

    await tester.longPress(find.text('Ana Perez'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);

    await tester.tap(find.byTooltip('Delete chat'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this chat?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Delete chat'));
    await tester.pumpAndSettle();

    expect(repo.deletedChats, [3]);
    expect(find.text('Ana Perez'), findsNothing);
    expect(find.text('Chat deleted'), findsOneWidget);
    expect(find.text('Chats'), findsOneWidget);
  });

  testWidgets('while picking, a tap adds a chat, and back drops them all', (tester) async {
    final repo = await openChats(tester, [chat(3, 'Ana Perez'), chat(4, 'Beto Ruiz')]);

    await tester.longPress(find.text('Ana Perez'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beto Ruiz'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(find.byTooltip('Delete chats'), findsOneWidget);

    await tester.tap(find.byTooltip('Cancel selection'));
    await tester.pumpAndSettle();
    expect(find.text('Chats'), findsOneWidget);
    expect(repo.deletedChats, isEmpty);
  });
}

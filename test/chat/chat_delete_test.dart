import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iumec/domain/entities/worship_chat_conversation.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chats_tab.dart';
import 'package:material_ui/material_ui.dart';
import '../worship/chat/worship_chat_test.dart';

WorshipChatConversation chat(int id, String name) =>
    WorshipChatConversation(id: id, name: name, unreadCount: 0, lastMessageAt: DateTime.now(), latestMessage: null);

void main() {
  setUpAll(() => initializeDateFormatting('en', null));

  test('a deleted chat leaves the list at once, and comes back if refused', () async {
    final repo = FakeRepo()..chats = [chat(3, 'Ana'), chat(4, 'Beto')];
    final p = chatsProvider(repo);
    await p.load();

    expect(await p.delete(p.items.first), isNull);
    expect(repo.deletedChats, [3]);
    expect(p.items.map((c) => c.id), [4]);

    repo.failDelete = true;
    expect(await p.delete(p.items.first), isNotNull);
    expect(p.items.map((c) => c.id), [4]);
  });

  testWidgets('holding a chat offers to delete it, and asks first', (tester) async {
    final repo = FakeRepo()..chats = [chat(3, 'Ana Perez')];
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      home: WorshipChatsTab(provider: chatsProvider(repo)),
    ));
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Ana Perez'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete chat'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this chat?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(repo.deletedChats, [3]);
    expect(find.text('Ana Perez'), findsNothing);
    expect(find.text('Chat deleted'), findsOneWidget);
  });
}

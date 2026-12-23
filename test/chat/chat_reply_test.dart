import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iumec/presentation/providers/member_session_provider.dart';
import 'package:iumec/presentation/screens/worship/worship_chat_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../worship/chat/worship_chat_test.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en', null));

  test('an answer quotes the message and is sent with reply_to_id', () async {
    final repo = FakeRepo()..newestFirst = [m(1)];
    final p = build(repo);
    await p.open(3);
    p.startReply(p.messages.single);
    expect(p.replyingTo?.id, 1);

    await p.send('De acuerdo', memberId: 7, name: 'Yo');
    expect(repo.repliedTo, 1);
    expect(p.replyingTo, isNull);
    await p.send('Otro', memberId: 7, name: 'Yo');
    expect(repo.repliedTo, isNull, reason: 'only the next message answers');
  });

  test('one answers or edits, never both', () async {
    final repo = FakeRepo()..newestFirst = [m(1)];
    final p = build(repo);
    await p.open(3);
    p.startReply(p.messages.single);
    p.cancelReply();
    expect(p.replyingTo, isNull);
    p.startReply(p.messages.single.asDeleted());
    expect(p.replyingTo, isNull, reason: 'a deleted message cannot be answered');
  });

  Future<WidgetTester> open(WidgetTester tester, FakeRepo repo) async {
    final p = build(repo);
    await tester.pumpWidget(
      ChangeNotifierProvider<MemberSessionProvider>.value(
        value: FakeSession() as MemberSessionProvider,
        child: MaterialApp(home: WorshipChatScreen(conversationId: 3, provider: p)),
      ),
    );
    await tester.pump();
    await tester.pump();
    return tester;
  }

  testWidgets('Reply in the menu shows who is answered and sends the answer',
      (tester) async {
    final repo = FakeRepo()..newestFirst = [m(1)];
    await open(tester, repo);
    await tester.longPress(find.text('m1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();
    expect(find.text('Replying to your message'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Listo');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(repo.repliedTo, 1);
    expect(find.text('Replying to your message'), findsNothing);
  });

  testWidgets('swiping a message to the right answers it', (tester) async {
    final repo = FakeRepo()..newestFirst = [m(1)];
    await open(tester, repo);
    await tester.drag(find.text('m1'), const Offset(120, 0));
    await tester.pumpAndSettle();
    expect(find.text('Replying to your message'), findsOneWidget);
    await tester.tap(find.byTooltip('Cancel reply'));
    await tester.pumpAndSettle();
    expect(find.text('Replying to your message'), findsNothing);
  });
}

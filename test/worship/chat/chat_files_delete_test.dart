import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iumec/data/models/worship_chat_models.dart';
import 'package:iumec/domain/entities/worship_upload.dart';
import 'package:iumec/presentation/providers/member_session_provider.dart';
import 'package:iumec/presentation/screens/worship/worship_chat_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'worship_chat_test.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es', null);
    await initializeDateFormatting('en', null);
  });

  test('models parse files, deleted messages and what can be deleted', () {
    final m = WorshipChatMessageModel.tryFromJson({
      ...msgJson(
        5,
        '',
        attachments: [
          {
            'id': 1,
            'file_name': 'foto.jpg',
            'file_size': 2048,
            'file_type': 'image',
            'url': 'https://x/foto.jpg',
          },
        ],
      ),
      'can_delete_for_everyone': true,
      'reply_to': {'id': 4, 'body': 'Hola', 'is_deleted': false},
    })!;
    expect(m.attachments.single.isImage, isTrue);
    expect(m.canDeleteForEveryone, isTrue);
    expect(m.quote!.id, 4);
    final gone = WorshipChatMessageModel.tryFromJson({
      ...msgJson(6, ''),
      'is_deleted': true,
    })!;
    expect(gone.isDeleted, isTrue);
  });

  test('deleting for everyone leaves the notice and marks quotes', () async {
    final quoting = WorshipChatMessageModel.tryFromJson({
      ...msgJson(2, 'Anotado'),
      'reply_to': {'id': 1, 'body': 'Hola', 'is_deleted': false},
    })!;
    final repo = FakeRepo()..newestFirst = [quoting, m(1)];
    final p = build(repo);
    await p.open(3);
    expect(await p.delete(p.messages.first, forEveryone: true), isNull);
    expect(repo.deleted, [1]);
    expect(p.messages.first.isDeleted, isTrue);
    expect(p.messages.first.body, '');
    expect(p.messages.last.quote!.isDeleted, isTrue);

    expect(await p.delete(p.messages.last, forEveryone: false), isNull);
    expect(p.messages.map((e) => e.id), [1]);

    repo.failSend = true;
    expect(await p.delete(p.messages.first, forEveryone: false), 'No');
    expect(p.messages, hasLength(1));
  });

  test('poll shows as deleted what someone else deleted', () async {
    final repo = FakeRepo()..newestFirst = [m(2), m(1)];
    final p = build(repo);
    await p.open(3);
    repo.newestFirst = [
      WorshipChatMessageModel.tryFromJson({...msgJson(2, ''), 'is_deleted': true})!,
      m(1),
    ];
    await p.poll();
    expect(p.messages.last.isDeleted, isTrue);
  });

  test('a message can carry only files, and they are sent', () async {
    final repo = FakeRepo();
    final p = build(repo);
    await p.open(3);
    final file = WorshipUpload(name: 'acta.pdf', bytes: Uint8List(3));
    await p.send('', memberId: 7, name: 'Yo', files: [file]);
    expect(repo.sends, 1);
    expect(repo.sentFiles.single.name, 'acta.pdf');
    await p.send('', memberId: 7, name: 'Yo');
    expect(repo.sends, 1);
  });

  testWidgets('long press asks how to delete and shows the notice', (
    tester,
  ) async {
    final repo = FakeRepo()
      ..newestFirst = [
        WorshipChatMessageModel.tryFromJson({
          ...msgJson(1, 'Me equivoqué'),
          'can_delete_for_everyone': true,
        })!,
      ];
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
    expect(find.byTooltip('Attach'), findsOneWidget);
    await tester.longPress(find.text('Me equivoqué'));
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Edit'), findsNothing, reason: 'sent more than 15 minutes ago');
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete for me'), findsOneWidget);
    await tester.tap(find.text('Delete for everyone'));
    await tester.pumpAndSettle();
    expect(repo.deleted, [1]);
    expect(find.text('You deleted this message'), findsOneWidget);
    expect(find.text('Me equivoqué'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    p.dispose();
  });
}

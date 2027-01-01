import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/data/models/worship_chat_models.dart';
import 'package:iumec/domain/entities/chat_realtime.dart';
import 'package:iumec/domain/entities/worship_chat_message.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chat_bar_banner.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chat_bubble_footer.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chat_composer.dart';
import 'package:material_ui/material_ui.dart';
import '../worship/chat/worship_chat_test.dart';

/// A message of the member (id 7) sent [ago], that the API lets them edit.
WorshipChatMessage mine(int id, String body, {Duration ago = Duration.zero, int? replyTo}) =>
    WorshipChatMessageModel.tryFromJson({
      ...msgJson(id, body),
      'created_at': DateTime.now().subtract(ago).toUtc().toIso8601String(),
      'can_edit': true,
      if (replyTo != null) 'reply_to': {'id': replyTo, 'body': 'Ensayo a las 4', 'sender': {'name': 'Yo'}},
    })!;

Future<void> settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test('editing is allowed only within 15 minutes', () {
    final now = DateTime.now();
    expect(mine(1, 'Hola').editableAt(now), isTrue);
    expect(mine(1, 'Hola', ago: const Duration(minutes: 16)).editableAt(now), isFalse);
    expect(mine(1, 'Hola').asDeleted().editableAt(now), isFalse);
  });

  test('an edit shows at once, in quotes too, and comes back if refused', () async {
    final repo = FakeRepo()..newestFirst = [mine(2, 'Listo', replyTo: 1), mine(1, 'Ensayo a las 4')];
    final p = build(repo);
    await p.open(3);
    p.startEdit(p.messages.first);
    expect(p.editing?.id, 1);

    expect(await p.saveEdit('  Ensayo a las 5 '), isNull);
    expect(repo.edits, ['Ensayo a las 5']);
    expect(p.editing, isNull);
    expect(p.messages.first.body, 'Ensayo a las 5');
    expect(p.messages.first.editedAt, isNotNull);
    expect(p.messages.last.quote?.body, 'Ensayo a las 5');

    repo.failSend = true;
    p.startEdit(p.messages.first);
    expect(await p.saveEdit('Otra cosa'), 'No se puede editar');
    expect(p.messages.first.body, 'Ensayo a las 5');
    expect(p.messages.last.quote?.body, 'Ensayo a las 5');
    expect(await p.saveEdit('x'), isNull, reason: 'nothing is being edited');
  });

  test("someone else's edit arrives through the WebSocket", () async {
    final repo = FakeRepo()..newestFirst = [m(1)];
    final live = FakeRealtime();
    final p = build(repo, live);
    await p.open(3);
    repo.newestFirst = [
      WorshipChatMessageModel.tryFromJson({
        ...msgJson(1, 'Corregido'),
        'edited_at': '2026-12-22T21:00:00Z',
      })!,
    ];
    live.conversation.add(const ChatChanged());
    await settle();
    expect(p.messages.single.body, 'Corregido');
    expect(p.messages.single.editedAt, isNotNull);
  });

  testWidgets('the message bar fills in the text and saves it', (tester) async {
    final saved = <String>[];
    var cancelled = false;
    Widget bar(WorshipChatMessage? editing) => MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: WorshipChatComposer(
            onSend: (text, files, mentions) {},
            editing: editing,
            onEdit: (text, _) => saved.add(text),
            banner: editing == null
                ? null
                : WorshipChatBarBanner(
                    icon: Icons.edit_outlined,
                    title: 'Edit message',
                    text: editing.body,
                    cancelTooltip: 'Cancelar edición',
                    onCancel: () => cancelled = true,
                  ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(bar(null));
    await tester.pumpWidget(bar(mine(1, 'Ensayo a las 4')));
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'Ensayo a las 4');
    expect(find.text('Edit message'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Ensayo a las 5');
    await tester.tap(find.byTooltip('Save'));
    expect(saved, ['Ensayo a las 5']);
    await tester.tap(find.byTooltip('Cancel editing'));
    expect(cancelled, isTrue);
    await tester.pumpWidget(bar(null));
    expect(field.controller!.text, isEmpty);
    expect(find.text('Edit message'), findsNothing);
  });

  testWidgets('an edited message says so beside the time', (tester) async {
    final message = mine(1, 'Hola').edited('Hola a todos', DateTime.now());
    await tester.pumpWidget(
      MaterialApp(home: WorshipChatBubbleFooter(message: message, failed: false)),
    );
    expect(find.textContaining('Edited · '), findsOneWidget);
  });
}

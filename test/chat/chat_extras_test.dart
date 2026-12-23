import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iumec/data/models/chat_extras_models.dart';
import 'package:iumec/data/models/worship_chat_models.dart';
import 'package:iumec/domain/entities/chat_member_profile.dart';
import 'package:iumec/domain/entities/chat_sticker.dart';
import 'package:iumec/presentation/providers/member_session_provider.dart';
import 'package:iumec/presentation/screens/chat/chat_member_profile_screen.dart';
import 'package:iumec/presentation/screens/worship/worship_chat_screen.dart';
import 'package:iumec/presentation/widgets/bottom_nav_item.dart';
import 'package:iumec/presentation/widgets/worship/chat/emoji/chat_sticker_tabs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../worship/chat/worship_chat_test.dart';

const amen = ChatSticker(id: 12, name: '¡Amén!', url: 'https://x.test/amen.png');

Map<String, dynamic> stickerJson(int id) => {
  ...msgJson(id, ''),
  'body': null,
  'type': 'sticker',
  'metadata': {
    'sticker': {'id': 12, 'name': '¡Amén!', 'url': 'https://x.test/amen.png'},
  },
};

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es', null);
    await initializeDateFormatting('en', null);
  });

  test('stickers, quotes of them and group photos come from the API', () {
    final sticker = WorshipChatMessageModel.tryFromJson(stickerJson(5))!;
    expect(sticker.sticker?.name, '¡Amén!');
    final answer = WorshipChatMessageModel.tryFromJson({
      ...msgJson(6, 'Amén'),
      'reply_to': {
        'id': 5,
        'sender': {'name': 'Pablo'},
        'type': 'sticker',
        'sticker': {'id': 12, 'name': '¡Amén!', 'url': 'https://x.test/amen.png'},
      },
    })!;
    expect(answer.quote?.stickerUrl, 'https://x.test/amen.png');
    final group = WorshipChatConversationModel.fromJson({
      'id': 3,
      'type': 'channel',
      'photo_url': 'https://x.test/g.jpg',
      'can_change_photo': true,
    });
    expect(group.photoUrl, 'https://x.test/g.jpg');
    expect(group.avatarUrl, 'https://x.test/g.jpg');
    expect(group.canChangePhoto, isTrue);
    final packs = ChatExtrasModels.packs({
      'data': [
        {
          'id': 1,
          'name': 'IUMEC',
          'stickers': [
            {'id': 12, 'name': '¡Amén!', 'url': 'https://x.test/amen.png'},
          ],
        },
      ],
    });
    expect(packs.single.stickers.single.id, 12);
    final profile = ChatExtrasModels.profile({
      'data': {'id': 4, 'name': 'Beto', 'teams': ['Alabanza'], 'can_message': true},
    });
    expect(profile.teams, ['Alabanza']);
    expect(profile.canMessage, isTrue);
  });

  test('a sticker goes alone and answers what is quoted', () async {
    final repo = FakeRepo()..newestFirst = [m(2), m(1)];
    final p = build(repo);
    await p.open(3);
    p.startReply(p.messages.first);
    await p.sendSticker(amen, memberId: 7, name: 'Yo');
    expect(repo.sentSticker, 12);
    expect(repo.repliedTo, 1);
    expect(p.replyingTo, isNull);
  });

  test('a quote not loaded yet is brought with every message since it', () async {
    final repo = FakeRepo()..newestFirst = [m(6), m(5), m(4), m(3), m(2), m(1)];
    final p = build(repo);
    await p.open(3);
    expect(p.messages.map((e) => e.id), [5, 6]);
    expect(await p.loadUntil(2), isTrue);
    expect(repo.fromIds.last, 2);
    expect(p.messages.map((e) => e.id), [2, 3, 4, 5, 6]);
  });

  testWidgets('a tap on a quote goes to the quoted message', (tester) async {
    final quoting = WorshipChatMessageModel.tryFromJson({
      ...msgJson(9, 'Yo lo llevo'),
      'reply_to': {'id': 1, 'sender': {'name': 'Pablo Ríos'}, 'body': 'm1'},
    })!;
    final repo = FakeRepo()
      ..newestFirst = [quoting, for (var i = 8; i >= 1; i--) m(i)];
    final p = build(repo);
    await tester.pumpWidget(
      ChangeNotifierProvider<MemberSessionProvider>.value(
        value: FakeSession() as MemberSessionProvider,
        child: MaterialApp(home: WorshipChatScreen(conversationId: 3, provider: p)),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('m1'), findsOneWidget); // only inside the quote
    await tester.tap(find.bySemanticsLabel(RegExp('^Go to the original message from Pablo Ríos')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(repo.fromIds.last, 1);
    expect(find.text('m1'), findsNWidgets(2)); // the quote and the message
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox());
    p.dispose();
  });

  testWidgets('the picker has a stickers tab that sends one', (tester) async {
    ChatSticker? sent;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ChatStickerTabs(
          emojis: const Text('emoji panel'),
          onSticker: (s) => sent = s,
          load: () async => [const ChatStickerPack(id: 1, name: 'IUMEC', stickers: [amen])],
        ),
      ),
    ));
    expect(find.text('emoji panel'), findsOneWidget);
    await tester.tap(find.text('Stickers'));
    await tester.pump();
    await tester.pump();
    expect(find.text('IUMEC'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('Send sticker')));
    expect(sent?.id, 12);
  });

  testWidgets('the profile shows the church and the teams in common', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: ChatMemberProfileScreen(
        conversationId: 3,
        memberId: 4,
        load: () async => const ChatMemberProfile(
          id: 4,
          name: 'Beto Pérez',
          churchName: 'Central',
          teams: ['Alabanza'],
        ),
      ),
    ));
    await tester.pump();
    await tester.pump();
    expect(find.text('Member info'), findsOneWidget);
    expect(find.text('Beto Pérez'), findsOneWidget);
    expect(find.text('Central'), findsOneWidget);
    expect(find.text('Alabanza'), findsOneWidget);
    expect(find.text('Message'), findsNothing);
  });

  testWidgets('the chat tab shows the messages not read', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Row(children: [
          BottomNavItem(
            index: 22,
            currentIndex: 0,
            icon: Icons.chat_bubble_outline,
            activeIcon: Icons.chat_bubble,
            label: 'Chat',
            badge: 3,
            onTap: (_) {},
          ),
        ]),
      ),
    ));
    expect(find.text('3'), findsOneWidget);
    expect(find.bySemanticsLabel('Chat, 3'), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/core/services/chat_push.dart';
import 'package:iumec/data/models/channel_people_models.dart';
import 'package:iumec/data/models/worship_chat_models.dart';
import 'package:iumec/domain/entities/chat_people_target.dart';
import 'package:iumec/domain/entities/member_chat_settings.dart';
import 'package:iumec/domain/entities/worship_chat_conversation.dart';
import 'package:iumec/domain/repositories/member_chat_repository.dart';
import 'package:iumec/domain/usecases/start_member_direct_usecase.dart';
import 'package:iumec/presentation/screens/chat/new_direct_chat_screen.dart';
import 'package:iumec/presentation/screens/chat/team_info_screen.dart';
import 'package:iumec/presentation/widgets/chat/new_chat_button.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chat_sections.dart';
import 'package:material_ui/material_ui.dart';
import 'team_channel_test.dart';

class FakeMemberChats implements MemberChatRepository {
  int? startedWith;

  @override
  Future<MemberChatSettings> getSettings() async =>
      const MemberChatSettings(directMessages: true, channels: true);

  @override
  Future<WorshipChatConversation> startDirect(int memberId) async {
    startedWith = memberId;
    return const WorshipChatConversation(
      id: 40,
      name: 'Elena Vargas',
      unreadCount: 0,
      lastMessageAt: null,
      latestMessage: null,
      type: 'member_direct',
    );
  }

  @override
  Future<WorshipChatConversation> createChannel(
    String name, {
    int? teamId,
    List<int> memberIds = const [],
  }) => throw UnimplementedError();

  @override
  Future<void> renameChannel(int conversationId, String name) async {}

  @override
  Future<void> deleteChannel(int conversationId) async {}
}

WorshipChatConversation conv(int id, String name, String type) =>
    WorshipChatConversation(
      id: id,
      name: name,
      unreadCount: 0,
      lastMessageAt: null,
      latestMessage: null,
      type: type,
    );

void main() {
  tearDown(() async => sl.reset());

  test('models read channels, direct chats and congregations', () {
    final c = WorshipChatConversationModel.fromJson({
      'id': 4,
      'type': 'channel',
      'name': 'Ensayos',
      'team_id': 3,
      'can_manage': true,
    });
    expect(c.isChannel, isTrue);
    expect(c.teamId, 3);
    expect(c.canManage, isTrue);
    expect(WorshipChatConversationModel.fromJson({'id': 1}).type, 'subject');
    final p = ChannelPeopleModel.list([
      {'type': 'member', 'id': 9, 'name': 'Carla', 'church_name': 'Norte'},
    ]);
    expect(p.single.churchName, 'Norte');
    expect(const MemberChatSettings().canStartChats, isFalse);
    expect(const MemberChatSettings(channels: true).canStartChats, isTrue);
  });

  test('a chat push is not shown while that chat is open', () {
    OpenChat.current = 4;
    expect(OpenChat.isShowing({'type': 'chat_message', 'conversation_id': '4'}), isTrue);
    expect(OpenChat.isShowing({'type': 'chat_message', 'conversation_id': 5}), isFalse);
    expect(OpenChat.isShowing({'type': 'event', 'conversation_id': 4}), isFalse);
    OpenChat.current = null;
  });

  test('people chosen for a new channel are handed over without saving', () async {
    final repo = FakeTeamRepo();
    final p = candidates(repo);
    await p.search(const ChatPeopleTarget.newChannel());
    p.toggle(p.items.last);
    expect((await p.save())!.single.name, 'Elena Vargas');
    expect(repo.added, isEmpty);
  });

  testWidgets('chats are grouped by kind', (tester) async {
    await tester.pumpWidget(
      app(
        Scaffold(
          body: WorshipChatSections(
            chats: [
              conv(1, 'Culto', 'subject'),
              conv(2, 'Amigos', 'channel'),
              conv(3, 'Beto Perez', 'member_direct'),
            ],
            onOpen: (_) {},
          ),
        ),
      ),
    );
    for (final title in ['Channels', 'Direct messages', 'Schedules']) {
      expect(find.text(title), findsOneWidget);
    }
  });

  testWidgets('the New button offers only what the system allows', (tester) async {
    await tester.pumpWidget(
      app(
        Scaffold(
          floatingActionButton: NewChatButton(
            settings: const MemberChatSettings(channels: true),
            ledTeams: const [],
            onCreated: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();
    expect(find.text('New channel'), findsOneWidget);
    expect(find.text('Direct message'), findsNothing);
  });

  testWidgets('picking a person opens the one to one chat', (tester) async {
    final chats = FakeMemberChats();
    sl.registerLazySingleton(() => StartMemberDirectUseCase(chats));
    WorshipChatConversation? opened;
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              opened = await Navigator.of(context).push<WorshipChatConversation>(
                MaterialPageRoute(
                  builder: (_) => NewDirectChatScreen(provider: candidates(FakeTeamRepo())),
                ),
              );
            },
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Elena Vargas'));
    await tester.pumpAndSettle();
    expect(chats.startedWith, 9);
    expect(opened?.name, 'Elena Vargas');
  });

  testWidgets('a channel member who does not manage it can only leave', (tester) async {
    await tester.pumpWidget(
      app(
        TeamInfoScreen(
          conversationId: 4,
          target: const ChatPeopleTarget.channel(4),
          name: 'Amigos',
          onCountChanged: (_) {},
          provider: people(FakeTeamRepo()..canManage = false),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Channel'), findsOneWidget);
    await tester.tap(find.byTooltip('Channel options'));
    await tester.pumpAndSettle();
    expect(find.text('Leave the channel'), findsOneWidget);
    expect(find.text('Delete channel'), findsNothing);
  });
}

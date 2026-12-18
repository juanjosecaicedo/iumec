import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/data/models/channel_people_models.dart';
import 'package:iumec/data/models/worship_chat_models.dart';
import 'package:iumec/domain/entities/channel_people.dart';
import 'package:iumec/domain/entities/chat_people_target.dart';
import 'package:iumec/domain/entities/member_profile.dart';
import 'package:iumec/domain/entities/worship_chat_conversation.dart';
import 'package:iumec/domain/repositories/team_channel_repository.dart';
import 'package:iumec/domain/usecases/add_team_members_usecase.dart';
import 'package:iumec/domain/usecases/get_channel_people_usecase.dart';
import 'package:iumec/domain/usecases/get_team_candidates_usecase.dart';
import 'package:iumec/domain/usecases/remove_team_member_usecase.dart';
import 'package:iumec/presentation/providers/member_session_provider.dart';
import 'package:iumec/presentation/providers/team_candidates_provider.dart';
import 'package:iumec/presentation/providers/team_people_provider.dart';
import 'package:iumec/presentation/screens/chat/add_team_people_screen.dart';
import 'package:iumec/presentation/screens/chat/team_info_screen.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chat_sections.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

ChannelPerson person(int id, String name, {bool inTeam = false}) =>
    ChannelPerson(type: 'member', id: id, name: name, inTeam: inTeam);

class FakeTeamRepo implements TeamChannelRepository {
  bool canManage = true;
  Object? error;
  List<int> added = [];
  List<int> removed = [];
  List<String> searches = [];

  @override
  Future<ChannelPeople> getPeople(int conversationId) async => ChannelPeople(
    leaders: [person(7, 'Laura Gómez')],
    members: [person(8, 'Camila Ruiz')],
    readers: const [ChannelPerson(type: 'user', id: 1, name: 'Ricardo Salas')],
    canManage: canManage,
  );

  @override
  Future<TeamCandidatesPage> getCandidates(
    ChatPeopleTarget target, {
    String search = '',
    int page = 1,
  }) async {
    searches.add(search);
    return TeamCandidatesPage([
      person(8, 'Camila Ruiz', inTeam: true),
      person(9, 'Elena Vargas'),
    ], hasMore: false);
  }

  @override
  Future<List<ChannelPerson>> addMembers(
    ChatPeopleTarget target,
    List<int> ids,
  ) async {
    if (error != null) throw error!;
    added = ids;
    return [person(9, 'Elena Vargas')];
  }

  @override
  Future<void> removeMember(ChatPeopleTarget target, int memberId) async {
    if (error != null) throw error!;
    removed.add(memberId);
  }
}

class FakeSession extends ChangeNotifier implements MemberSessionProvider {
  @override
  MemberProfile? get profile => const MemberProfile(
    id: 7,
    firstName: 'Laura',
    lastName: 'Gómez',
    fullName: 'Laura Gómez',
    documentNumber: '1',
  );

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

TeamPeopleProvider people(FakeTeamRepo r) =>
    TeamPeopleProvider(GetChannelPeopleUseCase(r), RemoveTeamMemberUseCase(r));

TeamCandidatesProvider candidates(FakeTeamRepo r) => TeamCandidatesProvider(
  GetTeamCandidatesUseCase(r),
  AddTeamMembersUseCase(r),
);

Widget app(Widget home) => ChangeNotifierProvider<MemberSessionProvider>.value(
  value: FakeSession() as MemberSessionProvider,
  child: MaterialApp(locale: const Locale('es'), home: home),
);

WorshipChatConversation chat(int id, String name, String type) =>
    WorshipChatConversation(
      id: id,
      name: name,
      unreadCount: 0,
      lastMessageAt: null,
      latestMessage: null,
      subject: WorshipChatSubject(type: type, id: id),
      viewerLabel: type == 'team' ? 'Líder' : null,
    );

void main() {
  test('models parse a team channel, its people and an answered message', () {
    final c = WorshipChatConversationModel.fromJson({
      'id': 3,
      'name': 'Alabanza',
      'viewer_label': 'Líder',
      'subject': {
        'type': 'team',
        'id': 5,
        'meta': {
          'people_count': 6,
          'color': '#8B5CF6',
          'church_name': 'Central',
        },
      },
    });
    expect(c.isTeam, isTrue);
    expect(c.viewerLabel, 'Líder');
    expect(c.subject!.meta!.startsAt, isNull);
    expect(c.subject!.meta!.peopleCount, 6);
    expect(c.subject!.meta!.churchName, 'Central');

    final p = ChannelPeopleModel.fromJson({
      'data': {
        'leaders': [
          {'type': 'member', 'id': 7, 'name': 'Laura'},
        ],
        'members': [],
        'readers': [
          {'type': 'user', 'id': 7, 'name': 'Ricardo'},
        ],
        'can_manage': true,
      },
    });
    expect(p.count, 1);
    expect(p.canManage, isTrue);
    expect(p.leaders.single.isMember(7), isTrue);
    expect(p.readers.single.isMember(7), isFalse);

    final m = WorshipChatMessageModel.tryFromJson({
      'id': 1,
      'type': 'text',
      'body': 'Listo',
      'reply_to': {
        'sender': {'name': 'Daniel'},
        'body': 'Ensayo a las 4',
        'is_deleted': false,
      },
    })!;
    expect(m.quote!.senderName, 'Daniel');
    expect(m.quote!.body, 'Ensayo a las 4');
  });

  test('candidates: whoever is in the team cannot be picked', () async {
    final repo = FakeTeamRepo();
    final p = candidates(repo);
    await p.search(const ChatPeopleTarget.team(5), ' elena ');
    expect(repo.searches, ['elena']);
    p.toggle(p.items.first);
    expect(p.selectedCount, 0);
    p.toggle(p.items.last);
    expect(p.selectedCount, 1);

    repo.error = const ForbiddenFailure('No');
    expect(await p.save(), isNull);
    expect(p.error, 'No');
    repo.error = null;
    expect((await p.save())!.single.name, 'Elena Vargas');
    expect(repo.added, [9]);
  });

  testWidgets('teams go first, with their own title', (tester) async {
    await tester.pumpWidget(
      app(
        Scaffold(
          body: WorshipChatSections(
            chats: [chat(1, 'Culto', 'worship_plan'), chat(2, 'Coro', 'team')],
            onOpen: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('My teams'), findsOneWidget);
    expect(find.text('Leader'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Coro')).dy,
      lessThan(tester.getTopLeft(find.text('Culto')).dy),
    );
  });

  Widget info(FakeTeamRepo repo, ValueChanged<int> onCount) => app(
    TeamInfoScreen(
      conversationId: 3,
      target: const ChatPeopleTarget.team(5),
      name: 'Alabanza',
      churchName: 'Central',
      onCountChanged: onCount,
      provider: people(repo),
    ),
  );

  testWidgets('a leader removes someone after confirming', (tester) async {
    final repo = FakeTeamRepo();
    var count = 0;
    await tester.pumpWidget(info(repo, (n) => count = n));
    await tester.pumpAndSettle();
    expect(count, 2);
    expect(find.text('Add people'), findsOneWidget);
    expect(find.text('Laura Gómez (you)'), findsOneWidget);
    expect(find.text('Ricardo Salas'), findsOneWidget);

    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(repo.removed, isEmpty);
    await tester.tap(find.text('Remove from the team'));
    await tester.pumpAndSettle();
    expect(repo.removed, [8]);
    expect(count, 1);
    expect(find.text('Camila Ruiz'), findsNothing);
    expect(find.text('Camila Ruiz is no longer in the team.'), findsOneWidget);
  });

  testWidgets('a member who does not lead only looks', (tester) async {
    await tester.pumpWidget(info(FakeTeamRepo()..canManage = false, (_) {}));
    await tester.pumpAndSettle();
    expect(find.text('Camila Ruiz'), findsOneWidget);
    expect(find.text('Add people'), findsNothing);
    expect(find.text('Remove'), findsNothing);
  });

  for (final size in const [Size(390, 844), Size(820, 1180), Size(1440, 900)]) {
    testWidgets('adding people works at ${size.width}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repo = FakeTeamRepo();
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AddTeamPeopleScreen(
                    target: const ChatPeopleTarget.team(5),
                    subtitle: 'To the team Alabanza',
                    provider: candidates(repo),
                  ),
                ),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.text('Already in the team'), findsOneWidget);
      expect(find.text('Choose who to add'), findsOneWidget);
      await tester.tap(find.text('Elena Vargas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add 1 person'));
      await tester.pumpAndSettle();
      expect(repo.added, [9]);
      expect(find.text('abrir'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

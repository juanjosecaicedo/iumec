import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/domain/entities/member_profile.dart';
import 'package:iumec/domain/entities/worship_chat_conversation.dart';
import 'package:iumec/presentation/providers/member_session_provider.dart';
import 'package:iumec/presentation/widgets/chat_unread_builder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../worship/chat/worship_chat_test.dart';

/// A session not restored yet, as on the home screen right after opening the
/// app: only [init] reads the saved member.
class ColdSession extends ChangeNotifier implements MemberSessionProvider {
  MemberProfile? _profile;
  int inits = 0;

  @override
  MemberProfile? get profile => _profile;

  @override
  Future<void> init() async {
    inits++;
    _profile = const MemberProfile(
      id: 7,
      firstName: 'Laura',
      lastName: 'Gómez',
      fullName: 'Laura Gómez',
      documentNumber: '1',
    );
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  testWidgets('the unread count shows without opening the chats first',
      (tester) async {
    final repo = FakeRepo()
      ..chats = [
        WorshipChatConversation(
          id: 3,
          name: 'Alabanza',
          unreadCount: 4,
          lastMessageAt: DateTime.now(),
          latestMessage: null,
        ),
      ];
    final session = ColdSession();
    await tester.pumpWidget(ChangeNotifierProvider<MemberSessionProvider>.value(
      value: session,
      child: MaterialApp(
        home: ChatUnreadBuilder(
          provider: chatsProvider(repo),
          builder: (_, unread) => Text('$unread'),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(session.inits, greaterThan(0));
    expect(find.text('4'), findsOneWidget);
  });
}

import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iumec/core/services/chat_push.dart';
import 'package:iumec/data/models/worship_chat_models.dart';
import 'package:iumec/domain/usecases/watch_member_online_usecase.dart';
import 'package:iumec/presentation/providers/member_online_presence.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chat_presence_line.dart';
import 'package:material_ui/material_ui.dart';
import '../worship/chat/worship_chat_test.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en', null));

  test('a one to one chat knows the other member and their last seen', () {
    final chat = WorshipChatConversationModel.fromJson({
      'id': 9,
      'type': 'member_direct',
      'name': 'Karol Mina',
      'other_member': {'id': 4, 'name': 'Karol Mina', 'last_seen_at': '2026-12-22T15:30:00Z'},
    });
    expect(chat.otherMemberId, 4);
    expect(chat.otherLastSeenAt, DateTime.utc(2026, 12, 22, 15, 30).toLocal());
  });

  test('chat pushes share one notification per chat', () {
    expect(chatNotificationTag({'type': 'chat_message', 'conversation_id': '5'}), 'chat-5');
    expect(chatNotificationTag({'type': 'birthday'}), isNull);
  });

  test('the signed-in member stays online and stops on sign out', () {
    final live = FakeRealtime();
    final presence = MemberOnlinePresence(WatchMemberOnlineUseCase(live));
    presence.sync(7);
    presence.sync(7);
    expect(live.stayed, [7]);
    presence.sync(null);
    presence.sync(8);
    expect(live.stayed, [7, 8]);
  });

  testWidgets('the line says online, then when they were last seen',
      (tester) async {
    final online = StreamController<bool>();
    final seen = DateTime.now().subtract(const Duration(minutes: 5));
    await tester.pumpWidget(
      MaterialApp(
        home: WorshipChatPresenceLine(
          memberId: 4,
          lastSeenAt: seen,
          watch: (_) => online.stream,
        ),
      ),
    );
    expect(find.textContaining('last seen today at'), findsOneWidget);
    online.add(true);
    await tester.pump();
    expect(find.text('online'), findsOneWidget);
    online.add(false);
    await tester.pump();
    await tester.pump();
    final texts = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data);
    expect(texts.any((t) => t != null && t.startsWith('last seen today at')), isTrue, reason: '$texts');
    await online.close();
  });
}

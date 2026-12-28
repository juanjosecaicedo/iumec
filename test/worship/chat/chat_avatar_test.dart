import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/utils/color_utils.dart';
import 'package:iumec/data/models/worship_chat_models.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chat_bubble.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chat_bubble_box.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chat_leading.dart';
import 'package:iumec/presentation/widgets/worship/common/worship_avatar.dart';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> json(String? color) => {
  'id': 1,
  'type': 'text',
  'body': 'Amor',
  'sender': {'type': 'member', 'id': 4, 'name': 'Karol Mina', 'color': color},
  'attachments': [],
  'created_at': '2026-12-19T17:29:00+00:00',
};

void main() {
  test('reads the sender color, short hex codes too', () {
    expect(WorshipChatMessageModel.tryFromJson(json('#3b82f6'))!.senderColor, '#3b82f6');
    expect(WorshipChatMessageModel.tryFromJson(json(null))!.senderColor, isNull);
    expect(parseHexColor('#fff'), const Color(0xFFFFFFFF));
  });

  testWidgets('the avatar has the sender color and sits level with the bubble',
      (tester) async {
    final message = WorshipChatMessageModel.tryFromJson(json('#3b82f6'))!;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: WorshipChatBubble(message: message, mine: false)),
      ),
    );
    // The outer avatar draws the ring; the inner one, the initials circle.
    final avatar = find.byType(WorshipAvatar).first;
    final box = tester.widget<Container>(
      find.descendant(of: find.byType(WorshipAvatar).last, matching: find.byType(Container)),
    );
    expect((box.decoration! as BoxDecoration).color, const Color(0xFF3B82F6));
    expect(
      tester.widget<Text>(find.text('KM')).style!.color,
      Colors.white,
      reason: 'white initials read on a dark blue',
    );
    expect(
      tester.getBottomLeft(avatar).dy,
      tester.getBottomLeft(find.byType(WorshipChatBubbleBox)).dy,
    );
    expect(
      tester.getTopLeft(find.text('Karol Mina')).dx,
      tester.getTopLeft(find.byType(WorshipChatBubbleBox)).dx + 4,
      reason: 'the name lines up with the bubble, not the avatar',
    );
  });

  testWidgets('a one-to-one chat shows the other person in their color',
      (tester) async {
    final chat = WorshipChatConversationModel.fromJson({
      'id': 9,
      'type': 'member_direct',
      'name': 'Karol Mina',
      'other_member': {'id': 4, 'name': 'Karol Mina', 'color': '#F59E0B'},
    });
    expect(chat.avatarColor, '#F59E0B');
    await tester.pumpWidget(
      MaterialApp(home: WorshipChatLeading(chat, name: chat.name!)),
    );
    final box = tester.widget<Container>(
      find.descendant(
        of: find.byType(WorshipAvatar).last,
        matching: find.byType(Container),
      ),
    );
    expect((box.decoration! as BoxDecoration).color, const Color(0xFFF59E0B));
    expect(tester.widget<Text>(find.text('KM')).style!.color, Colors.black);
  });
}

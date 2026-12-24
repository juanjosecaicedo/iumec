import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iumec/domain/entities/chat_reaction.dart';
import 'package:iumec/presentation/widgets/worship/chat/reactions/chat_bubble_reactions.dart';
import 'package:iumec/presentation/widgets/worship/chat/reactions/chat_reaction_chips.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chat_title.dart';
import 'package:iumec/presentation/widgets/worship/chat/worship_chat_bar_avatar.dart';
import 'package:material_ui/material_ui.dart';
import '../worship/chat/worship_chat_test.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('the reactions overlap the bottom of the bubble', (tester) async {
    final message = m(1).withReactions(const [
      ChatReaction(emoji: '👍', senderType: 'member', senderId: 9, name: 'Ana'),
    ]);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: ChatBubbleReactions(
            message: message,
            mine: false,
            child: const SizedBox(key: Key('bubble'), width: 40, height: 40),
          ),
        ),
      ),
    ));
    final bubble = tester.getRect(find.byKey(const Key('bubble')));
    final pill = tester.getRect(find.byType(ChatReactionChips));
    expect(pill.top, lessThan(bubble.bottom));
    expect(pill.bottom, greaterThan(bubble.bottom));
    expect(pill.left, bubble.left + 10);
    await tester.tap(find.byType(ChatReactionChips));
  });

  testWidgets('the chat bar shows the initials before the name', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: WorshipChatTitle(
          title: 'Andrés Solis',
          leading: WorshipChatBarAvatar(name: 'Andrés Solis'),
        ),
      ),
    ));
    expect(find.text('AS'), findsOneWidget);
    final name = tester.widget<Text>(find.text('Andrés Solis'));
    final green = Theme.of(tester.element(find.text('AS'))).colorScheme.primary;
    expect(name.style?.color, green, reason: 'the chat name is green, as in the design');
  });
}

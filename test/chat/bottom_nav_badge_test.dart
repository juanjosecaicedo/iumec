import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/presentation/widgets/bottom_nav_item.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the unread count sits on the icon, not on the pill corner',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Row(children: [
          BottomNavItem(
            index: 4,
            currentIndex: 0,
            icon: Icons.chat_bubble_outline,
            activeIcon: Icons.chat_bubble,
            label: 'Chat',
            badge: 1,
            onTap: (_) {},
          ),
        ]),
      ),
    ));
    expect(find.text('1'), findsOneWidget);
    final badge = tester.getRect(find.byType(Badge));
    final icon = tester.getRect(find.byIcon(Icons.chat_bubble_outline));
    expect(badge.size, icon.size);
  });
}

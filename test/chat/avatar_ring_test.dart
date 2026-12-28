import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/presentation/widgets/member_avatar/avatar_ring.dart';
import 'package:iumec/presentation/widgets/member_avatar/member_avatar_view.dart';
import 'package:iumec/presentation/widgets/worship/common/worship_avatar.dart';
import 'package:material_ui/material_ui.dart';

Widget host(Widget child) => MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('chat avatars get a ring in the person color and keep their size', (tester) async {
    const blue = Color(0xFF2563EB);
    await tester.pumpWidget(host(const WorshipAvatar('Samuel Paz', size: 44, color: blue, ring: true)));
    final ring = tester.widget<AvatarRing>(find.byType(AvatarRing));
    expect(ring.color, blue);
    expect(tester.getSize(find.byType(AvatarRing)), const Size(44, 44));
    expect(find.text('SP'), findsOneWidget);
    // The picture sits inside, apart from the ring by a gap.
    final inner = tester.getSize(find.byType(WorshipAvatar).last);
    expect(inner.width, AvatarRing.innerSize(44));
    expect(inner.width, greaterThan(44 - 8), reason: 'a thin ring and gap');
  });

  testWidgets('without ring the avatar is as before', (tester) async {
    await tester.pumpWidget(host(const WorshipAvatar('Ana', size: 40)));
    expect(find.byType(AvatarRing), findsNothing);
  });

  testWidgets('ranking avatars take the ring in their tone', (tester) async {
    const tone = Color(0xFF0F766E);
    await tester.pumpWidget(host(const MemberAvatarView(name: 'Laura Gómez', size: 40, background: tone, ringColor: tone)));
    expect(tester.widget<AvatarRing>(find.byType(AvatarRing)).color, tone);
    expect(find.text('LG'), findsOneWidget);
  });
}

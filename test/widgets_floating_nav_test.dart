import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/presentation/widgets/bottom_nav_item.dart';
import 'package:iumec/presentation/widgets/floating_nav_surface.dart';
import 'package:material_ui/material_ui.dart';

Widget bar() => MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: FloatingNavSurface(
            child: Row(children: [
              BottomNavItem(
                index: 0,
                currentIndex: 0,
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Inicio',
                onTap: (_) {},
              ),
            ]),
          ),
        ),
      ),
    );

void main() {
  activePillIsConcentric();
  testWidgets('on iPhone the floating bar is glass', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await tester.pumpWidget(bar());
    expect(find.byType(BackdropFilter), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('on Android it is solid; tabs show icons only', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await tester.pumpWidget(bar());
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.text('Inicio'), findsNothing, reason: 'no label under the icon');
    expect(find.bySemanticsLabel('Inicio'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });
}

void activePillIsConcentric() {
  testWidgets('the active pill is a capsule 6 px inside the bar', (tester) async {
    await tester.pumpWidget(bar());
    final pill = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
    expect((pill.decoration as ShapeDecoration).shape, isA<StadiumBorder>());
    final box = tester.getRect(find.byType(AnimatedContainer));
    final surface = tester.getRect(find.byType(FloatingNavSurface));
    expect(box.top - surface.top, 6);
    expect(box.height, FloatingNavSurface.height - 12);
  });
}

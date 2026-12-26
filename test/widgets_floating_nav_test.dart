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

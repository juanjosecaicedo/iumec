import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/presentation/widgets/podium/podium_laurel_avatar.dart';
import 'package:iumec/presentation/widgets/podium/podium_laurel_painter.dart';
import 'package:iumec/presentation/widgets/podium/podium_laurel_shapes.dart';
import 'package:material_ui/material_ui.dart';

Widget _host({double width = 114, bool still = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: Center(
          child: SizedBox(
            width: width,
            child: const Column(mainAxisSize: MainAxisSize.min, children: [
              PodiumLaurelAvatar(rank: 1, name: 'Ana C.', initials: 'AC', size: 56),
            ]),
          ),
        ),
      ),
    );

PodiumLaurelPainter _painter(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.descendant(of: find.byType(PodiumLaurelAvatar), matching: find.byType(CustomPaint)))
    .map((p) => p.painter)
    .whereType<PodiumLaurelPainter>()
    .single;

void main() {
  test('each place has its number of stars', () {
    expect([for (final rank in [1, 2, 3]) PodiumLaurelShapes.starAngles(rank).length], [3, 2, 1]);
  });

  testWidgets('the laurel grows once and stays complete', (tester) async {
    await tester.pumpWidget(_host());
    expect(_painter(tester).progress.value, 0);
    await tester.pumpAndSettle();
    expect(_painter(tester).progress.value, 1);
    expect(find.text('AC'), findsOneWidget);
  });

  testWidgets('with reduced motion it shows complete from the start', (tester) async {
    await tester.pumpWidget(_host(still: true));
    expect(_painter(tester).progress.value, 1);
  });

  testWidgets('it shrinks on narrow columns without overflowing', (tester) async {
    await tester.pumpWidget(_host(width: 70, still: true));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(PodiumLaurelAvatar)).width, lessThanOrEqualTo(70));
  });
}

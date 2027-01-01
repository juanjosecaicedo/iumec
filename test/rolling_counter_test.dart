import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:iumec/presentation/widgets/rolling_counter/rolling_counter.dart';
import 'package:iumec/presentation/widgets/rolling_counter/rolling_motion.dart';

Widget _host(int value, {bool reduced = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: Center(child: RollingCounter(value: value, hideZero: true, gap: 6)),
  ),
);

void main() {
  test('only the digits that change go through the numbers in between', () {
    List<List<String>> paths(String a, String b, bool up) =>
        RollingColumn.between(a, b, up: up).map((column) => column.path).toList();

    expect(paths('127', '128', true), [['1'], ['2'], ['7', '8']]);
    expect(paths('9', '10', true), [['', '1'], ['9', '0']]);
    expect(paths('10', '9', false), [['1', ''], ['0', '9']]);
    expect(paths('7', '2', true).single, ['7', '8', '9', '0', '1', '2']);
  });

  testWidgets('is still at first, rolls to the new total and says it', (tester) async {
    await tester.pumpWidget(_host(9));
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('9'), findsOneWidget);

    await tester.pumpWidget(_host(10));
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.hasRunningAnimations, isTrue);
    expect(find.bySemanticsLabel('10'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('10'), findsOneWidget);
  });

  testWidgets('joins what arrives while it rolls and ends in the latest', (tester) async {
    await tester.pumpWidget(_host(7));
    for (final value in [8, 9, 14]) {
      await tester.pumpWidget(_host(value));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    expect(find.text('14'), findsOneWidget);
  });

  testWidgets('leaves no number at zero and does not move with reduced motion', (tester) async {
    await tester.pumpWidget(_host(0, reduced: true));
    expect(find.byType(Text), findsNothing);
    await tester.pumpWidget(_host(1, reduced: true));
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('1'), findsOneWidget);
  });
}

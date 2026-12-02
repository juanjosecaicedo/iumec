import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/presentation/widgets/worship/worship_silent_refresh.dart';

void main() {
  testWidgets('refreshes periodically and immediately when resumed', (
    tester,
  ) async {
    var calls = 0;
    final refresh = WorshipSilentRefresh(() async {
      calls++;
    }, interval: const Duration(seconds: 30));
    refresh.start();

    await tester.pump(const Duration(seconds: 30));
    expect(calls, 1);

    refresh.didChangeAppLifecycleState(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 60));
    expect(calls, 1);

    refresh.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();
    expect(calls, 2);

    refresh.dispose();
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/presentation/widgets/metronome/metronome_layout.dart';
import 'package:iumec/presentation/widgets/worship/common/worship_master_detail.dart';
import 'package:iumec/presentation/widgets/worship/common/worship_responsive.dart';
import 'package:iumec/presentation/widgets/worship/worship_bottom_nav.dart';
import 'package:iumec/presentation/widgets/worship/worship_home_layout.dart';
import 'package:iumec/presentation/widgets/worship/worship_tabs.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _sized(WidgetTester tester, Size size, Widget child) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: child));
}

final _tabs = [
  WorshipTabSpec('Agenda', Icons.event_outlined, Icons.event, (_) => const Text('agenda')),
  WorshipTabSpec('Canciones', Icons.music_note_outlined, Icons.music_note, (_) => const Text('songs')),
];

Widget _home() => WorshipHomeLayout(tabs: _tabs, index: 0, visited: const {0}, onTap: (_) {});

void main() {
  testWidgets('phones keep the bottom bar; tablets and desktop get a side rail', (tester) async {
    await _sized(tester, const Size(400, 800), _home());
    expect(find.byType(WorshipBottomNav), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    await _sized(tester, const Size(900, 800), _home());
    expect(find.byType(WorshipBottomNav), findsNothing);
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isFalse);

    await _sized(tester, const Size(1400, 900), _home());
    expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).extended, isTrue);
  });

  testWidgets('content is centered and stops growing at its width, like the home', (tester) async {
    const key = Key('content');
    const page = WorshipScaffold(body: SizedBox.expand(key: key));

    await _sized(tester, const Size(500, 800), page);
    expect(tester.getSize(find.byKey(key)).width, 500);

    await _sized(tester, const Size(1600, 900), page);
    expect(tester.getSize(find.byKey(key)).width, WorshipWidths.list);
    expect(tester.getCenter(find.byKey(key)).dx, 800);
  });

  testWidgets('list and detail side by side, the detail without a back arrow', (tester) async {
    await _sized(
      tester,
      const Size(1300, 900),
      Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(),
          body: WorshipMasterDetail(
            master: const Text('list'),
            detail: Scaffold(appBar: AppBar(title: const Text('detail'))),
            detailKey: const ValueKey(1),
            emptyIcon: Icons.chat,
            emptyText: 'Elige',
          ),
        ),
      ),
    );
    expect(find.text('list'), findsOneWidget);
    expect(find.text('detail'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    expect(WorshipMasterDetail.fits(800), isFalse);
    expect(WorshipMasterDetail.fits(1000), isTrue);
  });

  testWidgets('the metronome puts beats and tempo side by side when wider than tall', (tester) async {
    const layout = MetronomeLayout(
      beats: SizedBox.expand(key: Key('beats')),
      tempo: SizedBox(height: 80, child: Text('tempo')),
      controls: SizedBox(height: 60, child: Text('controls')),
    );
    await _sized(tester, const Size(400, 800), const Scaffold(body: layout));
    expect(tester.getSize(find.byKey(const Key('beats'))).width, 400);

    await _sized(tester, const Size(800, 400), const Scaffold(body: layout));
    expect(tester.getSize(find.byKey(const Key('beats'))).width, lessThan(800 - 380 + 1));
    expect(tester.getTopLeft(find.text('tempo')).dx, greaterThan(400));
  });
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/domain/entities/worship_ability.dart';
import 'package:iumec/domain/entities/worship_song.dart';
import 'package:iumec/domain/entities/worship_song_facets.dart';
import 'package:iumec/presentation/providers/worship_access_provider.dart';
import 'package:iumec/presentation/screens/worship/worship_song_chart_screen.dart';
import 'package:iumec/presentation/widgets/worship/songs/worship_songs_tab.dart';
import 'package:provider/provider.dart';
import 'package:iumec/core/l10n/translations_en.dart';
import '../../metronome/fakes.dart';
import 'fakes.dart';

/// The test locale is English, so texts are looked up in the English map.
String en(String es) => enTranslations[es] ?? es;

Widget _app(Widget child, {WorshipAccessProvider? access}) => MaterialApp(
  home: access == null
      ? child
      : ChangeNotifierProvider.value(value: access, child: child),
);

void main() {
  filterWidgetTests();
  testWidgets('library shows songs and the add button only with manageSongs', (
    tester,
  ) async {
    final repo = FakeSongsRepository();
    final access = await accessProvider({WorshipAbility.manageSongs});
    await tester.pumpWidget(
      _app(WorshipSongsTab(provider: songsProvider(repo)), access: access),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sublime gracia'), findsOneWidget);
    expect(find.text('G'), findsOneWidget);
    expect(find.byTooltip(en('Añadir a la biblioteca')), findsOneWidget);

    final noAccess = await accessProvider({});
    await tester.pumpWidget(
      _app(WorshipSongsTab(provider: songsProvider(repo)), access: noAccess),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip(en('Añadir a la biblioteca')), findsNothing);
  });

  testWidgets('shared tab shows the church and a copy button', (tester) async {
    final repo = FakeSongsRepository();
    final access = await accessProvider({WorshipAbility.manageSongs});
    await tester.pumpWidget(
      _app(WorshipSongsTab(provider: songsProvider(repo)), access: access),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(en('Otras iglesias')));
    await tester.pumpAndSettle();
    expect(repo.lastScope, 'shared');
    expect(find.text(en('Copiar')), findsOneWidget);
    await tester.tap(find.text(en('Copiar')));
    await tester.pumpAndSettle();
    expect(find.text(en('En tu biblioteca')), findsOneWidget);
  });

  testWidgets('chart draws chords over the lyrics and opens the settings', (
    tester,
  ) async {
    final repo = FakeSongsRepository();
    await tester.pumpWidget(
      _app(
        WorshipSongChartScreen(
          songId: 1,
          provider: chartProvider(repo),
          metronome: fakeMetronome(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sublime gracia'), findsOneWidget);
    // The song has a tempo, so its metronome sits above the bottom bar.
    expect(find.text('72 BPM · 4/4'), findsOneWidget);
    // Each section sits in a card, its name in a pill on the border; the
    // structure bar repeats its abbreviation.
    expect(find.text('Verso 1'), findsOneWidget);
    expect(find.text('V1'), findsNWidgets(2));
    expect(find.text('Sublime '), findsOneWidget);
    expect(find.text('G'), findsWidgets);
    expect(find.text(en('Tono')), findsOneWidget);

    await tester.tap(find.text(en('Tono')));
    await tester.pumpAndSettle();
    expect(find.text(en('Tono y capo')), findsOneWidget);
    expect(find.textContaining('Sounds in G'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20)); // close the sheet
    await tester.pumpAndSettle();

    await tester.tap(find.text(en('Cifrado')));
    await tester.pumpAndSettle();
    expect(find.text(en('Mi partitura')), findsOneWidget);
  });
}

void filterWidgetTests() {
  Future<void> openShared(WidgetTester tester, FakeSongsRepository repo) async {
    final access = await accessProvider({WorshipAbility.manageSongs});
    await tester.pumpWidget(
      _app(WorshipSongsTab(provider: songsProvider(repo)), access: access),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(en('Otras iglesias')));
    await tester.pumpAndSettle();
  }

  testWidgets('own library shows key, theme and tempo chips, no church', (
    tester,
  ) async {
    final repo = FakeSongsRepository();
    final access = await accessProvider({});
    await tester.pumpWidget(
      _app(WorshipSongsTab(provider: songsProvider(repo)), access: access),
    );
    await tester.pumpAndSettle();
    expect(find.text(en('Todos los tonos')), findsOneWidget);
    expect(find.text(en('Tema')), findsOneWidget);
    expect(find.text(en('Tempo')), findsOneWidget);
    expect(find.text(en('Iglesia')), findsNothing);
    expect(find.text('John Newton · 72 bpm'), findsOneWidget);
  });

  testWidgets('shared tab: church chip, help text, dot and key filter', (
    tester,
  ) async {
    final repo = FakeSongsRepository();
    repo.songs = const [
      WorshipSong(
        id: 5,
        churchId: 7,
        churchName: 'Iglesia Norte',
        visibility: 'shared',
        title: 'Castillo fuerte',
        defaultKey: 'G',
        tempo: 84,
      ),
    ];
    await openShared(tester, repo);
    expect(find.text(en('Iglesia')), findsOneWidget);
    expect(find.textContaining('Songs other churches shared'), findsOneWidget);
    expect(find.text('Iglesia Norte · 84 bpm'), findsOneWidget);
    final dot = tester.getSize(find.byKey(const Key('songRowDot')));
    expect(dot, const Size(8, 8));

    await tester.tap(find.text(en('Todos los tonos')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('G').last);
    await tester.pumpAndSettle();
    expect(repo.lastFilters.key, 'G');
    expect(find.text('${en('Tono')}: G'), findsOneWidget);

    await tester.tap(find.text('${en('Tono')}: G'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en('Quitar filtro')));
    await tester.pumpAndSettle();
    expect(repo.lastFilters.key, isNull);
  });

  testWidgets('church sheet filters by source church and shows its name', (
    tester,
  ) async {
    final repo = FakeSongsRepository();
    await openShared(tester, repo);
    await tester.tap(find.text(en('Iglesia')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Norte'));
    await tester.pumpAndSettle();
    expect(repo.lastFilters.churchId, 7);
    expect(find.text('${en('Iglesia')}: Norte'), findsOneWidget);
  });

  testWidgets('tempo chip opens a range sheet and shows the range', (
    tester,
  ) async {
    final repo = FakeSongsRepository();
    await openShared(tester, repo);
    await tester.tap(find.text(en('Tempo')));
    await tester.pumpAndSettle();
    expect(find.byType(RangeSlider), findsOneWidget);
    final slider = tester.widget<RangeSlider>(find.byType(RangeSlider));
    expect(slider.min, 60);
    expect(slider.max, 120);
    slider.onChanged!(const RangeValues(80, 100));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en('Aplicar')));
    await tester.pumpAndSettle();
    expect(repo.lastFilters.tempoMin, 80);
    expect(repo.lastFilters.tempoMax, 100);
    expect(find.text('80–100 bpm'), findsOneWidget);
  });

  testWidgets('tempo chip is disabled when there is no range', (tester) async {
    final repo = FakeSongsRepository()
      ..facets = const WorshipSongFacets(tempoMin: 72, tempoMax: 72);
    await openShared(tester, repo);
    await tester.tap(find.text(en('Tempo')));
    await tester.pumpAndSettle();
    expect(find.byType(RangeSlider), findsNothing);
  });

  testWidgets('filters with no results offer to remove them', (tester) async {
    final repo = FakeSongsRepository();
    await openShared(tester, repo);
    await tester.tap(find.text(en('Todos los tonos')));
    await tester.pumpAndSettle();
    repo.songs = const [];
    await tester.tap(find.text('C').last);
    await tester.pumpAndSettle();
    expect(
      find.text(en('Ninguna canción coincide con los filtros')),
      findsOneWidget,
    );
    repo.songs = [sampleSong];
    await tester.tap(find.text(en('Quitar filtros')));
    await tester.pumpAndSettle();
    expect(repo.lastFilters.isActive, isFalse);
    expect(find.text('Sublime gracia'), findsOneWidget);
  });
}

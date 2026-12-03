import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/l10n/translations_en.dart';
import 'package:iumec/domain/entities/metronome_settings.dart';
import 'package:iumec/presentation/screens/worship/metronome_screen.dart';
import 'package:iumec/presentation/widgets/metronome/metronome_beat_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'fakes.dart';

String en(String es) => enTranslations[es] ?? es;

void main() {
  testWidgets('plays, follows the beat, changes tempo and saves', (tester) async {
    final repo = FakeMetronomeRepository();
    final audio = FakeMetronomeAudio();
    final p = fakeMetronome(repo: repo, audio: audio);
    await p.loadSaved();
    await tester.pumpWidget(MaterialApp(home: MetronomeScreen(provider: p)));
    expect(find.text('120'), findsOneWidget);
    expect(find.text('Allegro'), findsOneWidget);

    await tester.tap(find.byTooltip(en('Iniciar')));
    await tester.pump();
    expect(audio.plays, 1);
    expect(p.playing.value, isTrue);

    audio.fakePosition = 0.75; // 120 BPM: the second beat
    await tester.pump(const Duration(milliseconds: 20));
    expect(p.tick.value?.beat, 1);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('121'), findsOneWidget);
    expect(audio.plays, 2); // restarted with the new tempo
    await tester.pump(const Duration(seconds: 1));
    expect(repo.saved.bpm, 121);

    await tester.tap(find.byTooltip(en('Detener')));
    await tester.pump();
    expect(p.playing.value, isFalse);
    expect(audio.playing, isNull);
    await tester.pumpWidget(const SizedBox());
    p.dispose();
  });

  testWidgets('tapping a beat changes its emphasis', (tester) async {
    final p = fakeMetronome();
    await tester.pumpWidget(MaterialApp(home: MetronomeScreen(provider: p)));
    await tester.tap(find.byType(MetronomeBeatBar).at(1));
    await tester.pump();
    expect(p.settings.accents[1], BeatAccent.soft);
    await tester.pumpWidget(const SizedBox());
    p.dispose();
  });

  testWidgets('a practice session stops the metronome when it ends', (tester) async {
    final p = fakeMetronome();
    p.setPractice(const Duration(minutes: 1));
    await p.toggle();
    expect(p.remaining, const Duration(minutes: 1));
    await tester.pump(const Duration(seconds: 61));
    expect(p.playing.value, isFalse);
    p.dispose();
  });
}

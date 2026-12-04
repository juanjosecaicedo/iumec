import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/metronome/metronome_synth.dart';
import 'package:iumec/core/metronome/metronome_tempo.dart';
import 'package:iumec/domain/entities/metronome_settings.dart';

void main() {
  const rate = 8000;

  bool soundsAt(MetronomeLoop loop, int at) =>
      loop.samples.sublist(at, at + 40).any((v) => v.abs() > 0.01);

  test('the loop holds whole bars, at least four seconds, with a click on each beat', () {
    final loop = MetronomeSynth.render(MetronomeSettings.defaults(), sampleRate: rate);
    expect(loop.samplesPerBeat, 4000); // 120 BPM
    expect(loop.samples.length % (4000 * 4), 0);
    expect(loop.seconds, greaterThanOrEqualTo(4));
    for (var beat = 0; beat < 4; beat++) {
      expect(soundsAt(loop, beat * 4000), isTrue);
      expect(soundsAt(loop, beat * 4000 + 2000), isFalse); // nothing between beats
    }
  });

  test('a silent beat makes no sound and subdivisions fall between beats', () {
    // Beat 2 starts normal: one tap makes it soft, the next silent.
    final s = MetronomeSettings.defaults().copyWith(subdivision: 2).toggleAccent(1).toggleAccent(1);
    expect(s.accents[1], BeatAccent.mute);
    final loop = MetronomeSynth.render(s, sampleRate: rate);
    expect(soundsAt(loop, 4000), isFalse);
    expect(soundsAt(loop, 6000), isFalse); // the silent beat's half is silent too
    expect(soundsAt(loop, 2000), isTrue);
    expect(soundsAt(loop, 10000), isTrue);
  });

  test('the strong beat is louder than a soft one', () {
    final s = MetronomeSettings.defaults().toggleAccent(1).toggleAccent(1); // beat 2 soft
    final loop = MetronomeSynth.render(s, sampleRate: rate);
    double peak(int at) => loop.samples.sublist(at, at + 200).map((v) => v.abs()).reduce((a, b) => a > b ? a : b);
    expect(peak(0), greaterThan(peak(4000) * 1.5));
  });

  test('the WAV file has a RIFF header and two bytes per sample', () {
    final loop = MetronomeSynth.render(MetronomeSettings.defaults(), sampleRate: rate);
    final wav = MetronomeSynth.toWav(loop);
    expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
    expect(wav.length, 44 + loop.samples.length * 2);
  });

  test('tempo names and tap tempo', () {
    expect(tempoName(50), 'Largo');
    expect(tempoName(120), 'Allegro');
    expect(tempoName(188), 'Presto');

    var now = DateTime(2026);
    final tap = TapTempo(() => now);
    expect(tap.tap(), isNull);
    for (var i = 0; i < 4; i++) {
      now = now.add(const Duration(milliseconds: 500));
      expect(tap.tap(), 120);
    }
    now = now.add(const Duration(seconds: 3)); // a long pause starts over
    expect(tap.tap(), isNull);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/data/models/metronome_settings_model.dart';
import 'package:iumec/domain/entities/metronome_settings.dart';

void main() {
  test('a song in 6/8 has two beats of three eighths; 3/4 has three beats', () {
    final six = MetronomeSettings.forSong(tempo: 70, timeSignature: '6/8');
    expect(six.bpm, 70);
    expect(six.beats, 2);
    expect(six.subdivision, 3);
    expect(six.accents.first, BeatAccent.strong);

    final three = MetronomeSettings.forSong(tempo: 90, timeSignature: '3/4');
    expect(three.beats, 3);
    expect(three.subdivision, 1);
  });

  test('no tempo keeps 120 BPM and an unknown time signature keeps 4/4', () {
    final s = MetronomeSettings.forSong(timeSignature: 'Libre');
    expect(s.bpm, 120);
    expect(s.meter, '4/4');
    expect(s.beats, 4);
  });

  test('tempo is kept between 20 and 300 BPM', () {
    final s = MetronomeSettings.defaults();
    expect(s.copyWith(bpm: 5).bpm, 20);
    expect(s.copyWith(bpm: 999).bpm, 300);
  });

  test('beats change the time signature and keep the emphasis of earlier beats', () {
    final s = MetronomeSettings.defaults().toggleAccent(1).withBeats(5);
    expect(s.meter, '5/4');
    expect(s.accents, [
      BeatAccent.strong,
      BeatAccent.soft,
      BeatAccent.normal,
      BeatAccent.normal,
      BeatAccent.normal,
    ]);
    expect(MetronomeSettings.forSong(timeSignature: '6/8').withBeats(3).meter, '3/4');
  });

  test('tapping a beat goes strong, normal, soft, silent and back', () {
    var s = MetronomeSettings.defaults();
    final seen = <BeatAccent>[];
    for (var i = 0; i < 4; i++) {
      s = s.toggleAccent(0);
      seen.add(s.accents.first);
    }
    expect(seen, [BeatAccent.normal, BeatAccent.soft, BeatAccent.mute, BeatAccent.strong]);
  });

  test('saved settings round-trip and bad data falls back to defaults', () {
    final s = MetronomeSettings.defaults()
        .withMeter('7/8')
        .toggleAccent(2)
        .copyWith(bpm: 95, sound: MetronomeSound.wood);
    final back = MetronomeSettingsModel.fromJson(MetronomeSettingsModel.toJson(s));
    expect(back.bpm, 95);
    expect(back.meter, '7/8');
    expect(back.accents, s.accents);
    expect(back.sound, MetronomeSound.wood);

    final bad = MetronomeSettingsModel.fromJson({'bpm': 1000, 'meter': 'x', 'sound': 'drum'});
    expect(bad.bpm, 300);
    expect(bad.meter, '4/4');
    expect(bad.sound, MetronomeSound.beep);
  });
}

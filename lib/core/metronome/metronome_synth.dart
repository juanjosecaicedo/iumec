import 'dart:math' as math;
import 'dart:typed_data';
import '../../domain/entities/metronome_settings.dart';

/// Audio for a metronome: some bars of clicks, played in a loop.
class MetronomeLoop {
  final Float32List samples;
  final int sampleRate;

  /// Samples from one beat to the next, so beat N starts at N * [samplesPerBeat].
  final int samplesPerBeat;
  final int beats;

  const MetronomeLoop(this.samples, this.sampleRate, this.samplesPerBeat, this.beats);

  double get beatSeconds => samplesPerBeat / sampleRate;
  double get seconds => samples.length / sampleRate;
}

/// Draws the clicks of a metronome sample by sample, so each one falls exactly on
/// its beat. The loop holds whole bars and lasts at least [minSeconds], which keeps
/// the joins of the loop few even at fast tempos.
class MetronomeSynth {
  static const _clickSeconds = 0.05;

  static MetronomeLoop render(
    MetronomeSettings s, {
    int sampleRate = 44100,
    double minSeconds = 4,
  }) {
    final perBeat = (sampleRate * 60 / s.bpm).round();
    final perBar = perBeat * s.beats;
    final bars = math.max(1, math.min(64, (minSeconds * sampleRate / perBar).ceil()));
    final out = Float32List(perBar * bars);
    final clicks = _Clicks(s.sound, sampleRate);

    for (var bar = 0; bar < bars; bar++) {
      for (var beat = 0; beat < s.beats; beat++) {
        final accent = s.accents[beat];
        if (accent == BeatAccent.mute) continue;
        final start = bar * perBar + beat * perBeat;
        _mix(out, clicks.forAccent(accent), start);
        for (var sub = 1; sub < s.subdivision; sub++) {
          _mix(out, clicks.subdivision, start + (perBeat * sub / s.subdivision).round());
        }
      }
    }
    return MetronomeLoop(out, sampleRate, perBeat, s.beats);
  }

  static void _mix(Float32List out, Float32List click, int at) {
    for (var i = 0; i < click.length && at + i < out.length; i++) {
      out[at + i] = (out[at + i] + click[i]).clamp(-1.0, 1.0);
    }
  }

  /// 16-bit mono WAV, for players that need a file.
  static Uint8List toWav(MetronomeLoop loop) {
    final data = loop.samples.length * 2;
    final bytes = ByteData(44 + data);
    void ascii(int at, String text) {
      for (var i = 0; i < text.length; i++) {
        bytes.setUint8(at + i, text.codeUnitAt(i));
      }
    }

    ascii(0, 'RIFF');
    bytes.setUint32(4, 36 + data, Endian.little);
    ascii(8, 'WAVEfmt ');
    bytes.setUint32(16, 16, Endian.little);
    bytes.setUint16(20, 1, Endian.little); // PCM
    bytes.setUint16(22, 1, Endian.little); // mono
    bytes.setUint32(24, loop.sampleRate, Endian.little);
    bytes.setUint32(28, loop.sampleRate * 2, Endian.little);
    bytes.setUint16(32, 2, Endian.little);
    bytes.setUint16(34, 16, Endian.little);
    ascii(36, 'data');
    bytes.setUint32(40, data, Endian.little);
    for (var i = 0; i < loop.samples.length; i++) {
      bytes.setInt16(44 + i * 2, (loop.samples[i] * 32767).round(), Endian.little);
    }
    return bytes.buffer.asUint8List();
  }
}

/// The four clicks of a sound: strong, normal and soft beats, and subdivisions.
class _Clicks {
  final MetronomeSound sound;
  final int rate;
  late final strong = _make(1.0, 1.5);
  late final normal = _make(0.75, 1.0);
  late final soft = _make(0.4, 1.0);
  late final subdivision = _make(0.3, 0.8);

  _Clicks(this.sound, this.rate);

  Float32List forAccent(BeatAccent a) => switch (a) {
    BeatAccent.strong => strong,
    BeatAccent.soft => soft,
    _ => normal,
  };

  /// [pitch] scales the sound's base frequency: strong beats sound higher.
  Float32List _make(double gain, double pitch) {
    final n = (rate * MetronomeSynth._clickSeconds).round();
    final out = Float32List(n);
    final noise = math.Random(7);
    for (var i = 0; i < n; i++) {
      final t = i / rate;
      final attack = math.min(1.0, t / 0.001);
      final wave = switch (sound) {
        // A clear electronic beep.
        MetronomeSound.beep =>
          math.sin(2 * math.pi * 1000 * pitch * t) * math.exp(-t / 0.012),
        // A wood block: two inharmonic partials that die fast.
        MetronomeSound.wood =>
          (0.7 * math.sin(2 * math.pi * 800 * pitch * t) +
                  0.3 * math.sin(2 * math.pi * 2160 * pitch * t)) *
              math.exp(-t / 0.006),
        // A dry click: a burst of noise with a high tick.
        MetronomeSound.click =>
          ((noise.nextDouble() * 2 - 1) * 0.6 +
                  0.4 * math.sin(2 * math.pi * 3000 * pitch * t)) *
              math.exp(-t / 0.0025),
      };
      out[i] = gain * attack * wave;
    }
    return out;
  }
}

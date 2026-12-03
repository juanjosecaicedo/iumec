import 'metronome_audio.dart';
import 'metronome_synth.dart';

MetronomeAudio createMetronomeAudio() => SilentMetronomeAudio();

/// No sound on platforms without a player; the beats still move on screen.
class SilentMetronomeAudio implements MetronomeAudio {
  final _clock = Stopwatch();

  @override
  int get sampleRate => 44100;

  @override
  Future<void> play(MetronomeLoop loop) async {
    _clock
      ..reset()
      ..start();
  }

  @override
  Future<void> stop() async {
    _clock
      ..stop()
      ..reset();
  }

  @override
  double? get position =>
      _clock.isRunning ? _clock.elapsedMicroseconds / 1e6 : null;

  @override
  Future<void> dispose() => stop();
}

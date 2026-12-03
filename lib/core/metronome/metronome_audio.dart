import 'metronome_synth.dart';
import 'metronome_audio_stub.dart'
    if (dart.library.js_interop) 'metronome_audio_web.dart'
    if (dart.library.io) 'metronome_audio_io.dart';

/// Plays a metronome loop over and over. The web uses the Web Audio API; Android,
/// iOS and desktop play it as a looping WAV file through the app's media player.
abstract class MetronomeAudio {
  factory MetronomeAudio() => createMetronomeAudio();

  /// The sample rate to render loops at for this player.
  int get sampleRate;

  /// Starts [loop] from its beginning, replacing what was playing.
  Future<void> play(MetronomeLoop loop);

  Future<void> stop();

  /// Seconds since the loop's first sample was heard; null when stopped.
  double? get position;

  Future<void> dispose();
}

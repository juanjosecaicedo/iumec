import 'dart:async';
import 'dart:io';
import 'package:video_player/video_player.dart';
import 'metronome_audio.dart';
import 'metronome_synth.dart';

MetronomeAudio createMetronomeAudio() => FileMetronomeAudio();

/// Android, iOS and desktop: the loop is written as a WAV file and played in a
/// loop by the app's media player (media_kit). The beat on screen follows a
/// clock that is set again from the player's position every second.
class FileMetronomeAudio implements MetronomeAudio {
  VideoPlayerController? _player;
  File? _file;
  final _clock = Stopwatch();
  Duration _offset = Duration.zero;
  Timer? _sync;
  int _generation = 0;

  @override
  int get sampleRate => 44100;

  @override
  Future<void> play(MetronomeLoop loop) async {
    final generation = ++_generation;
    await _release();
    final dir = await Directory.systemTemp.createTemp('metronome');
    final file = File('${dir.path}/loop.wav');
    await file.writeAsBytes(MetronomeSynth.toWav(loop), flush: true);
    final player = VideoPlayerController.file(
      file,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    await player.initialize();
    if (generation != _generation) {
      await player.dispose();
      await _delete(file);
      return;
    }
    await player.setLooping(true);
    await player.setVolume(1);
    _player = player;
    _file = file;
    await player.play();
    _offset = Duration.zero;
    _clock
      ..reset()
      ..start();
    _sync = Timer.periodic(const Duration(seconds: 1), (_) => _resync(loop));
  }

  /// Lines the clock up with what the player says it is playing.
  Future<void> _resync(MetronomeLoop loop) async {
    final heard = await _player?.position;
    if (heard == null || heard == Duration.zero) return;
    final loopMicros = (loop.seconds * 1e6).round();
    final clockMicros = _clock.elapsedMicroseconds - _offset.inMicroseconds;
    final drift = (clockMicros - heard.inMicroseconds) % loopMicros;
    // Only small, real drifts: a big one is the loop wrapping between reads.
    final signed = drift > loopMicros / 2 ? drift - loopMicros : drift;
    if (signed.abs() < 200000) _offset += Duration(microseconds: signed);
  }

  @override
  Future<void> stop() async {
    _generation++;
    await _release();
  }

  Future<void> _release() async {
    _sync?.cancel();
    _sync = null;
    _clock
      ..stop()
      ..reset();
    final player = _player;
    final file = _file;
    _player = null;
    _file = null;
    if (player != null) {
      await player.pause().catchError((_) {});
      await player.dispose().catchError((_) {});
    }
    if (file != null) await _delete(file);
  }

  Future<void> _delete(File file) async {
    try {
      await file.parent.delete(recursive: true);
    } catch (_) {}
  }

  @override
  double? get position => _clock.isRunning
      ? (_clock.elapsedMicroseconds - _offset.inMicroseconds) / 1e6
      : null;

  @override
  Future<void> dispose() => stop();
}

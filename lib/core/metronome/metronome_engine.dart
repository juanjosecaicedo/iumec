import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/metronome_settings.dart';
import 'metronome_audio.dart';
import 'metronome_synth.dart';

/// The beat that is sounding: [beat] in the bar and [sub] within the beat.
@immutable
class MetronomeTick {
  final int beat;
  final int sub;
  const MetronomeTick(this.beat, this.sub);

  @override
  bool operator ==(Object other) =>
      other is MetronomeTick && other.beat == beat && other.sub == sub;

  @override
  int get hashCode => Object.hash(beat, sub);
}

/// Plays a metronome and reports the beat that is sounding, read from the audio
/// clock so the screen moves with the sound. Changes while playing restart the
/// loop after a short pause, so dragging the tempo slider does not stutter.
@injectable
class MetronomeEngine {
  final MetronomeAudio _audio;
  final playing = ValueNotifier<bool>(false);
  final tick = ValueNotifier<MetronomeTick?>(null);

  MetronomeSettings? _settings;
  MetronomeLoop? _loop;
  Timer? _clock;
  Timer? _restart;

  MetronomeEngine() : _audio = MetronomeAudio();

  @visibleForTesting
  MetronomeEngine.withAudio(this._audio);

  Future<void> start(MetronomeSettings settings) async {
    _settings = settings;
    playing.value = true;
    await _play();
  }

  Future<void> stop() async {
    _restart?.cancel();
    _clock?.cancel();
    playing.value = false;
    tick.value = null;
    await _audio.stop();
  }

  Future<void> toggle(MetronomeSettings settings) =>
      playing.value ? stop() : start(settings);

  /// New settings: heard at once when stopped, after [delay] while playing.
  void update(MetronomeSettings settings, {Duration delay = const Duration(milliseconds: 150)}) {
    _settings = settings;
    if (!playing.value) return;
    _restart?.cancel();
    _restart = Timer(delay, _play);
  }

  Future<void> _play() async {
    final settings = _settings;
    if (settings == null || !playing.value) return;
    final loop = MetronomeSynth.render(settings, sampleRate: _audio.sampleRate);
    _loop = loop;
    await _audio.play(loop);
    _clock?.cancel();
    _clock = Timer.periodic(const Duration(milliseconds: 10), (_) => _onClock(settings));
  }

  void _onClock(MetronomeSettings settings) {
    final position = _audio.position;
    final loop = _loop;
    if (position == null || loop == null) return;
    final beats = position / loop.beatSeconds;
    final beat = beats.floor() % loop.beats;
    final sub = ((beats - beats.floor()) * settings.subdivision).floor();
    tick.value = MetronomeTick(beat, sub);
  }

  Future<void> dispose() async {
    await stop();
    await _audio.dispose();
    playing.dispose();
    tick.dispose();
  }
}

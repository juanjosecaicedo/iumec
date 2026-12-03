import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/metronome/metronome_engine.dart';
import '../../core/metronome/metronome_tempo.dart';
import '../../domain/entities/metronome_settings.dart';
import '../../domain/usecases/get_metronome_settings_usecase.dart';
import '../../domain/usecases/save_metronome_settings_usecase.dart';
import 'safe_notifier_mixin.dart';

/// One metronome: the metronome screen (its settings are kept on the device) or
/// a song's chart (it takes the song's tempo and time signature and keeps nothing).
@injectable
class MetronomeProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetMetronomeSettingsUseCase _get;
  final SaveMetronomeSettingsUseCase _save;
  final MetronomeEngine engine;

  MetronomeProvider(this._get, this._save, this.engine) {
    engine.playing.addListener(_onPlaying);
  }

  MetronomeSettings _settings = MetronomeSettings.defaults();
  bool _persist = false;
  Timer? _saveDelay;
  final _tap = TapTempo();

  Duration? _practice;
  Duration? _remaining;
  Timer? _countdown;

  MetronomeSettings get settings => _settings;
  ValueListenable<bool> get playing => engine.playing;
  ValueListenable<MetronomeTick?> get tick => engine.tick;

  /// Length of a practice session; the metronome stops when it ends. Null: no limit.
  Duration? get practice => _practice;

  /// Time left of the practice session while playing.
  Duration? get remaining => _remaining;

  Future<void> loadSaved() async {
    _persist = true;
    try {
      _settings = await _get();
    } catch (_) {}
    notifyListeners();
  }

  /// Tempo and time signature of a song; nothing is saved.
  void useSong({int? tempo, String? timeSignature}) {
    _persist = false;
    _change(MetronomeSettings.forSong(tempo: tempo, timeSignature: timeSignature));
  }

  void setBpm(int bpm) => _change(_settings.copyWith(bpm: bpm));
  void nudge(int delta) => setBpm(_settings.bpm + delta);
  void setMeter(String meter) => _change(_settings.withMeter(meter));
  void setBeats(int beats) => _change(_settings.withBeats(beats));
  void toggleAccent(int beat) => _change(_settings.toggleAccent(beat));
  void setSubdivision(int value) => _change(_settings.copyWith(subdivision: value));
  void setSound(MetronomeSound sound) => _change(_settings.copyWith(sound: sound));

  /// Tap tempo; returns how many taps are counted so far.
  int tap() {
    final bpm = _tap.tap();
    if (bpm != null) setBpm(bpm);
    return _tap.count;
  }

  Future<void> toggle() => engine.toggle(_settings);

  void setPractice(Duration? value) {
    _practice = value;
    _restartCountdown();
    notifyListeners();
  }

  void _change(MetronomeSettings next) {
    _settings = next;
    engine.update(next);
    notifyListeners();
    if (!_persist) return;
    _saveDelay?.cancel();
    _saveDelay = Timer(const Duration(milliseconds: 600), () => _save(_settings).catchError((_) {}));
  }

  void _onPlaying() {
    _restartCountdown();
    notifyListeners();
  }

  void _restartCountdown() {
    _countdown?.cancel();
    _remaining = engine.playing.value ? _practice : null;
    if (_remaining == null) return;
    _countdown = Timer.periodic(const Duration(seconds: 1), (_) {
      final left = _remaining! - const Duration(seconds: 1);
      _remaining = left;
      if (left <= Duration.zero) engine.stop();
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _saveDelay?.cancel();
    if (_persist) _save(_settings).catchError((_) {});
    _countdown?.cancel();
    engine.playing.removeListener(_onPlaying);
    engine.dispose();
    super.dispose();
  }
}

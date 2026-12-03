import 'package:iumec/core/metronome/metronome_audio.dart';
import 'package:iumec/core/metronome/metronome_engine.dart';
import 'package:iumec/core/metronome/metronome_synth.dart';
import 'package:iumec/domain/entities/metronome_settings.dart';
import 'package:iumec/domain/repositories/metronome_repository.dart';
import 'package:iumec/domain/usecases/get_metronome_settings_usecase.dart';
import 'package:iumec/domain/usecases/save_metronome_settings_usecase.dart';
import 'package:iumec/presentation/providers/metronome_provider.dart';

class FakeMetronomeRepository implements MetronomeRepository {
  MetronomeSettings saved;
  int saves = 0;

  FakeMetronomeRepository([MetronomeSettings? initial])
    : saved = initial ?? MetronomeSettings.defaults();

  @override
  Future<MetronomeSettings> getSettings() async => saved;

  @override
  Future<void> saveSettings(MetronomeSettings settings) async {
    saved = settings;
    saves++;
  }
}

/// Records what it was asked to play; the test sets the position.
class FakeMetronomeAudio implements MetronomeAudio {
  MetronomeLoop? playing;
  double? fakePosition;
  int plays = 0;

  @override
  int get sampleRate => 8000;

  @override
  Future<void> play(MetronomeLoop loop) async {
    playing = loop;
    plays++;
    fakePosition = 0;
  }

  @override
  Future<void> stop() async {
    playing = null;
    fakePosition = null;
  }

  @override
  double? get position => fakePosition;

  @override
  Future<void> dispose() async {}
}

MetronomeProvider fakeMetronome({
  FakeMetronomeRepository? repo,
  FakeMetronomeAudio? audio,
}) {
  final r = repo ?? FakeMetronomeRepository();
  return MetronomeProvider(
    GetMetronomeSettingsUseCase(r),
    SaveMetronomeSettingsUseCase(r),
    MetronomeEngine.withAudio(audio ?? FakeMetronomeAudio()),
  );
}

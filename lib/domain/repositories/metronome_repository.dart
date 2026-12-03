import '../entities/metronome_settings.dart';

abstract class MetronomeRepository {
  Future<MetronomeSettings> getSettings();
  Future<void> saveSettings(MetronomeSettings settings);
}

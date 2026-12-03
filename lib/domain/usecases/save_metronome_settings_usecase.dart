import 'package:injectable/injectable.dart';
import '../entities/metronome_settings.dart';
import '../repositories/metronome_repository.dart';

@lazySingleton
class SaveMetronomeSettingsUseCase {
  final MetronomeRepository _repository;
  const SaveMetronomeSettingsUseCase(this._repository);

  Future<void> call(MetronomeSettings settings) => _repository.saveSettings(settings);
}

import 'package:injectable/injectable.dart';
import '../entities/game_sound_settings.dart';
import '../repositories/game_sound_repository.dart';

@lazySingleton
class SaveGameSoundSettingsUseCase {
  final GameSoundRepository _repository;
  const SaveGameSoundSettingsUseCase(this._repository);

  Future<void> call(GameSoundSettings settings) => _repository.saveSettings(settings);
}

import 'package:injectable/injectable.dart';
import '../entities/game_sound_settings.dart';
import '../repositories/game_sound_repository.dart';

@lazySingleton
class GetGameSoundSettingsUseCase {
  final GameSoundRepository _repository;
  const GetGameSoundSettingsUseCase(this._repository);

  Future<GameSoundSettings> call() => _repository.getSettings();
}

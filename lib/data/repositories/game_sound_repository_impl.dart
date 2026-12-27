import 'package:injectable/injectable.dart';
import '../../domain/entities/game_sound_settings.dart';
import '../../domain/repositories/game_sound_repository.dart';
import '../sources/local/game_sound_local_data_source.dart';

@LazySingleton(as: GameSoundRepository)
class GameSoundRepositoryImpl implements GameSoundRepository {
  final GameSoundLocalDataSource _local;
  const GameSoundRepositoryImpl(this._local);

  @override
  Future<GameSoundSettings> getSettings() => _local.read();

  @override
  Future<void> saveSettings(GameSoundSettings settings) => _local.save(settings);
}

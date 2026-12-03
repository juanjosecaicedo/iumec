import 'package:injectable/injectable.dart';
import '../entities/metronome_settings.dart';
import '../repositories/metronome_repository.dart';

@lazySingleton
class GetMetronomeSettingsUseCase {
  final MetronomeRepository _repository;
  const GetMetronomeSettingsUseCase(this._repository);

  Future<MetronomeSettings> call() => _repository.getSettings();
}

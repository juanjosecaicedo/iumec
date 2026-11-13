import 'package:injectable/injectable.dart';
import '../entities/app_settings.dart';
import '../repositories/app_settings_repository.dart';

@lazySingleton
class SaveThemeModeUseCase {
  final AppSettingsRepository _repository;
  const SaveThemeModeUseCase(this._repository);

  Future<void> call(AppThemeMode mode) => _repository.saveThemeMode(mode);
}

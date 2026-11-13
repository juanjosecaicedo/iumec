import 'package:injectable/injectable.dart';
import '../entities/app_settings.dart';
import '../repositories/app_settings_repository.dart';

@lazySingleton
class GetAppSettingsUseCase {
  final AppSettingsRepository _repository;
  const GetAppSettingsUseCase(this._repository);

  Future<AppSettings> call() => _repository.getSettings();
}

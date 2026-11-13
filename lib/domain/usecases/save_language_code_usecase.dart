import 'package:injectable/injectable.dart';
import '../repositories/app_settings_repository.dart';

@lazySingleton
class SaveLanguageCodeUseCase {
  final AppSettingsRepository _repository;
  const SaveLanguageCodeUseCase(this._repository);

  Future<void> call(String? languageCode) =>
      _repository.saveLanguageCode(languageCode);
}

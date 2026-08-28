import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/app_config.dart';
import '../../domain/usecases/get_app_config_usecase.dart';

@lazySingleton
class AppConfigProvider extends ChangeNotifier {
  final GetAppConfigUseCase _getAppConfig;
  AppConfigProvider(this._getAppConfig);

  AppConfig? _config;
  bool _loading = false;
  String? _error;

  AppConfig? get config => _config;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _config = await _getAppConfig();
    } on ServerFailure catch (f) {
      _error = f.message;
    } on NetworkFailure catch (f) {
      _error = f.message;
    } catch (_) {
      _error = 'Error inesperado al cargar la configuración';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
